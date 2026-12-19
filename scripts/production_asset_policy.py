"""Pre-sign Android release asset boundary; source assets are never edited.

Flutter has no build-mode filter for a directory in pubspec.yaml. The pinned
Flutter copyFlutterAssetsRelease task invokes this on its generated output,
before compression/signing. Production approval, not an ENV define supplied
by the builder, determines the retained structured-lesson dependency closure.
Python 3 (stdlib only) is required; missing tooling or invalid policy blocks.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
import zipfile
from pathlib import Path, PurePosixPath
from urllib.parse import quote

SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPTS))
import flutter_asset_manifest as codec  # noqa: E402
import lesson_release_gate as gate  # noqa: E402

LESSONS = "assets/lessons/"
INDEX = gate.INDEX.as_posix()
APPROVALS = gate.APPROVALS.as_posix()
CONFIG = gate.CONFIG.as_posix()
MANIFEST = "AssetManifest.bin"
PREFIX = "assets/flutter_assets/"


def json_bytes(value: object) -> bytes:
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode()


def load(data: bytes) -> object:
    return json.loads(data.decode("utf-8-sig"))


def fingerprint(data: bytes) -> str:
    try:
        data = gate.canonical(load(data)).encode()
    except (ValueError, UnicodeError):
        pass
    return hashlib.sha256(data).hexdigest()


def plan(root: Path) -> tuple[dict[str, bytes], dict[str, bytes]]:
    """(required release files, all original structured curriculum files).

    Unindexed files are denied by default. Future enabled lessons must pass the
    existing exact-content educator gate. Only its explicit, hash-bound content
    dependencies are retained; self-declared reviewStatus never authorises one.
    """
    result = gate.evaluate(root, "prod")
    if result.blocking or set(result.enabled) != set(result.approved):
        raise ValueError("production lesson policy blocked: " + "; ".join(result.problems))
    original = {p.relative_to(root).as_posix(): p.read_bytes()
                for p in sorted((root / LESSONS).rglob("*")) if p.is_file()}
    for name in original:
        if (root / name).is_symlink():
            raise ValueError("symlink curriculum source")
    index = load(original[INDEX])
    approvals = load(original[APPROVALS])
    config = load((root / CONFIG).read_bytes())
    if (not isinstance(index, dict) or index.get("schemaVersion") != 1
            or not isinstance(index.get("lessons"), list)
            or not isinstance(approvals, dict) or approvals.get("schema") != gate.APPROVALS_SCHEMA
            or not isinstance(approvals.get("records"), list)
            or any(not isinstance(r, dict) for r in approvals["records"])
            or any(not isinstance(e, dict) or not isinstance(e.get("lessonId"), str)
                   for e in index["lessons"])):
        raise ValueError("invalid curriculum metadata")
    selected = [e for e in index["lessons"] if e["lessonId"] in result.approved]
    retained: dict[str, bytes] = {}

    def asset(name: str) -> dict:
        if (not isinstance(name, str) or "\\" in name
                or PurePosixPath(name).as_posix() != name or ".." in PurePosixPath(name).parts
                or not name.startswith(LESSONS) or name not in original):
            raise ValueError(f"unsupported/missing lesson dependency: {name}")
        retained[name] = original[name]
        return load(original[name])

    for row in selected:
        asset(row["structureAsset"])
        for name in row["textAssets"].values():
            asset(name)
        if row.get("assessment"):
            assessment = row["assessment"]
            pack = asset(assessment["structureAsset"])
            for name in assessment["textAssets"].values():
                asset(name)
            if pack.get("structureRegistry"):
                asset(pack["structureRegistry"])
    index["lessons"] = selected
    approvals["records"] = [r for r in approvals["records"]
                            if r.get("lessonId") in result.approved]
    # Do not leak unavailable lesson references via release metadata. This does
    # not rewrite source config or turn pending reviews into approvals.
    for env in config["environments"].values():
        env["enabledLessons"] = list(result.approved)
        env["allowPendingReview"] = False
    retained.update({INDEX: json_bytes(index), APPROVALS: json_bytes(approvals),
                     CONFIG: json_bytes(config)})
    return retained, original


def content_failures(entries: dict[str, bytes], retained: dict[str, bytes],
                     original: dict[str, bytes]) -> list[str]:
    """Check all ZIP members, not only expected lesson paths or extensions.

    Canonical JSON and raw fingerprints catch renamed/reformatted copies;
    structured payload signatures catch unregistered lesson/pack/registry data.
    Nested ZIPs are refused, not silently left uninspected.
    """
    failures = []
    known = {fingerprint(data) for data in original.values()}
    for name, data in entries.items():
        asset = name.removeprefix(PREFIX)
        if name.startswith(PREFIX) and asset in retained:
            if data != retained[asset]:
                failures.append(f"authorised asset bytes differ: {name}")
            continue
        if "/assets/lessons/" in "/" + name or name.startswith(LESSONS):
            failures.append(f"unauthorised curriculum asset: {name}")
            continue
        if data[:4] == b"PK\x03\x04":
            failures.append(f"uninspected nested archive: {name}")
            continue
        try:
            obj = load(data)
        except (ValueError, UnicodeError):
            obj = None
        signature = isinstance(obj, dict) and (
            "lessonId" in obj or "packId" in obj
            or ("registryVersion" in obj and "structures" in obj))
        if fingerprint(data) in known or signature:
            failures.append(f"curriculum copy/unknown payload: {name}")
    for asset, data in retained.items():
        if entries.get(PREFIX + asset) != data:
            failures.append(f"required authorised asset missing/different: {asset}")
    return failures


def manifest_failures(entries: dict[str, bytes]) -> list[str]:
    data = entries.get(PREFIX + MANIFEST)
    if data is None:
        return ["AssetManifest.bin missing"]
    try:
        manifest = codec.decode(data)
        if not isinstance(manifest, dict):
            raise ValueError("manifest must be a map")

        def exists(asset: str) -> bool:
            # Flutter's Android asset copy URI-encodes spaces/non-ASCII file
            # names; the binary manifest correctly retains logical keys.
            encoded = quote(asset, safe="/():@&=+$,;'-_.!~*")
            return PREFIX + asset in entries or PREFIX + encoded in entries

        for key, variants in manifest.items():
            if not isinstance(variants, list) or not exists(key):
                raise ValueError(f"dangling/invalid manifest key: {key}")
            for variant in variants:
                if (not isinstance(variant, dict) or not isinstance(variant.get("asset"), str)
                        or not exists(variant["asset"])):
                    raise ValueError(f"dangling/invalid variant: {key}")
        for key in entries:
            asset = key.removeprefix(PREFIX)
            if asset.startswith(LESSONS) and asset not in manifest:
                raise ValueError(f"curriculum file missing from manifest: {asset}")
        # Android 3.47 uses the binary manifest. Refuse stale legacy/web forms
        # instead of editing or trusting an unknown extra manifest format.
        for legacy in ("AssetManifest.json", "AssetManifest.bin.json"):
            if PREFIX + legacy in entries:
                raise ValueError(f"unsupported extra asset manifest: {legacy}")
    except (ValueError, TypeError, UnicodeError, RecursionError) as exc:
        return [f"invalid asset manifest: {exc}"]
    return []


def check_apk(apk: Path, root: Path) -> list[str]:
    try:
        retained, original = plan(root)
        with zipfile.ZipFile(apk) as z:
            if len(z.namelist()) != len(set(z.namelist())):
                return ["duplicate APK entries"]
            entries = {n: z.read(n) for n in z.namelist() if not n.endswith("/")}
        return content_failures(entries, retained, original) + manifest_failures(entries)
    except (OSError, ValueError, KeyError, TypeError, zipfile.BadZipFile) as exc:
        return [f"asset authorisation check failed closed: {type(exc).__name__}: {exc}"]


def stage(root: Path, bundle: Path) -> dict:
    root, bundle = root.resolve(), bundle.resolve()
    bundle.relative_to((root / "build").resolve())
    if bundle == root / "build" or bundle.name != "flutter_assets":
        raise ValueError("only a generated build/**/flutter_assets directory may be staged")
    retained, original = plan(root)
    files = {p.relative_to(bundle).as_posix(): p for p in bundle.rglob("*") if p.is_file()}
    if any(p.is_symlink() or bundle not in p.resolve().parents for p in files.values()):
        raise ValueError("symlink in generated bundle")
    manifest = codec.decode(files[MANIFEST].read_bytes())
    if not isinstance(manifest, dict):
        raise ValueError("invalid source asset manifest")
    removed = sorted(name for name in files if name.startswith(LESSONS) and name not in retained)
    blocked = set(removed)
    # Validate all original curriculum/config bytes before touching output.
    # A fresh copy task must run each time; stale/foreign output is rejected.
    for name, data in {**original, CONFIG: (root / CONFIG).read_bytes()}.items():
        if name not in files or files[name].read_bytes() != data:
            raise ValueError(f"bundle/source mismatch: {name}")
    for name in removed:
        files[name].unlink()
    for name, data in retained.items():
        (bundle / name).write_bytes(data)
    manifest = {key: variants for key, variants in manifest.items()
                if key not in blocked and not any(v.get("asset") in blocked for v in variants)}
    # The pinned Flutter generator lists these tooling files, but Gradle Copy's
    # Ant defaults omit .gitignore. Remove the stale tooling reference only;
    # missing learner assets still fail manifest validation below.
    manifest = {key: variants for key, variants in manifest.items()
                if not (PurePosixPath(key).name == ".gitignore" and key not in files)}
    (bundle / MANIFEST).write_bytes(codec.encode(manifest))
    entries = {PREFIX + p.relative_to(bundle).as_posix(): p.read_bytes()
               for p in bundle.rglob("*") if p.is_file()}
    problems = content_failures(entries, retained, original) + manifest_failures(entries)
    if problems:
        raise ValueError("; ".join(problems))
    return {"schema": "production-asset-boundary/v1", "removed": removed,
            "retained_curriculum": sorted(n for n in retained if n.startswith(LESSONS)),
            "manifest_entries": len(manifest)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--bundle", type=Path, required=True)
    args = parser.parse_args()
    try:
        result = stage(args.root, args.bundle)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"PRODUCTION ASSETS BLOCKED: {exc}", file=sys.stderr)
        return 1
    print(json.dumps(result, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
