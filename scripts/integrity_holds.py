"""MI-CURR-20B question-integrity holds: derive, verify and render.

The MI-CURR-20A hold manifest (research lab, private) is the only input.
`build` copies its exact identities into a reduced, self-checksummed app
hold list (tool/integrity_holds/mi_curr20b_hold_list.json) and renders the
Dart constant the app enforces
(lib/core/integrity_holds/mi_curr20_hold_selectors.g.dart). `check` proves,
against the bundled packs, that every selector still names exactly one row
(asset path, pack SHA-256, source line, question id, full-row SHA-256) and
that the Dart constant is in sync. Any unknown, duplicated or drifted
identity is an error: nothing is fuzzy-matched and no answer key is touched.

Usage:
  python3 -I -B scripts/integrity_holds.py build --manifest M --eligibility E \
      --package-sha256 SHA --manifest-file-sha256 SHA
  python3 -I -B scripts/integrity_holds.py check
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOLD_LIST = Path("tool/integrity_holds/mi_curr20b_hold_list.json")
DART_OUT = Path("lib/core/integrity_holds/mi_curr20_hold_selectors.g.dart")
SCHEMA = "mi_curr20b.app_hold_list.v1"
SOURCE_SCHEMA = "mi_curr20.hold_manifest.v1"
ROLES = {"scored_stage_pool": True, "unscored_corpus_reference": False}


class HoldError(ValueError):
    pass


def encode(value) -> bytes:
    """MI-CURR-20A canonical encoding (sorted UTF-8 JSON, indent 2, LF)."""
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2,
                       allow_nan=False) + "\n").encode("utf-8")


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def digest_without(doc: dict, key: str) -> str:
    return sha(encode({k: v for k, v in doc.items() if k != key}))


def _fail(code: str, detail: str = "") -> None:
    raise HoldError(code + (": " + detail if detail else ""))


def derive(manifest: dict, eligibility: dict, package_sha256: str,
           manifest_file_sha256: str) -> dict:
    if manifest.get("schema") != SOURCE_SCHEMA:
        _fail("source_schema")
    if digest_without(manifest, "manifest_sha256") != manifest["manifest_sha256"]:
        _fail("source_manifest_checksum")
    holds = []
    seen_selectors: set[tuple[str, str]] = set()
    seen_holds: set[str] = set()
    for entry in manifest["entries"]:
        if digest_without(entry, "entry_sha256") != entry["entry_sha256"]:
            _fail("source_entry_checksum", entry.get("hold_id", "?"))
        if entry["hold_id"] in seen_holds:
            _fail("duplicate_hold", entry["hold_id"])
        seen_holds.add(entry["hold_id"])
        selectors = []
        for s in entry["selectors"]:
            key = (s["asset_path"], s["question_id"])
            if key in seen_selectors:
                _fail("duplicate_exact_selector", "%s %s" % key)
            if s["question_id"] != entry["question_id"]:
                _fail("selector_identity_mismatch", entry["hold_id"])
            if s["role"] not in ROLES:
                _fail("unknown_selector_role", s["role"])
            seen_selectors.add(key)
            selectors.append({k: s[k] for k in (
                "asset_path", "asset_locale", "role", "feature_gate",
                "pack_sha256", "row_sha256", "source_line",
                "declared_row_pack_id", "curriculum_version")})
        selectors.sort(key=lambda s: s["asset_path"])
        holds.append({k: entry[k] for k in (
            "hold_id", "question_id", "stage", "finding_id",
            "finding_record_sha256", "finding_classification", "hold_reason",
            "review_state", "primary_asset_path", "primary_source_row_sha256",
            "entry_sha256")} | {"selectors": selectors})
    holds.sort(key=lambda h: h["hold_id"])
    total = sum(len(h["selectors"]) for h in holds)
    if len(holds) != manifest["logical_hold_count"]:
        _fail("logical_hold_count")
    if total != manifest["exact_selector_count"]:
        _fail("selector_count_mismatch")
    doc = {
        "schema": SCHEMA,
        "milestone": "MI-CURR-20B",
        "activation": "EXCLUDED_FROM_SERVING_PENDING_REVIEW",
        "answer_keys_modified": False,
        "learner_history_modified": False,
        "educator_approvals": 0,
        "educational_acceptance": "NO-GO",
        "public_release": "NO-GO",
        "matching": manifest["matching"],
        "source": {
            "package_sha256": package_sha256,
            "manifest_file_sha256": manifest_file_sha256,
            "manifest_sha256": manifest["manifest_sha256"],
            "schema": manifest["schema"],
            "application_source_commit": manifest["application_source_commit"],
            "research_baseline": manifest["research_baseline"],
            "source_registry_sha256": manifest["source_registry_sha256"],
            "finding_archive_sha256": manifest["finding_archive_sha256"],
            "finding_csv_sha256": manifest["finding_csv_sha256"],
            "finding_member": manifest["finding_member"],
            "checksum_format": manifest["checksum_format"],
        },
        "logical_hold_count": len(holds),
        "exact_selector_count": total,
        "expected_default_en": {
            "stage_pools": {
                stage: {k: v[k] for k in ("asset_path", "raw",
                                          "existing_quarantine", "before",
                                          "removed", "after")}
                for stage, v in sorted(eligibility["default_EN_stage_pools"].items())
            },
            "topic_pools": sorted(eligibility["default_EN_topic_pools"],
                                  key=lambda t: (t["stage"], t["topic"])),
            "newly_unfillable_context_count_variants":
                eligibility["newly_unfillable_context_count_variants"],
        },
        "holds": holds,
    }
    doc["hold_list_sha256"] = digest_without(doc, "hold_list_sha256")
    return doc


def validate_list(doc: dict) -> None:
    if doc.get("schema") != SCHEMA:
        _fail("schema")
    if digest_without(doc, "hold_list_sha256") != doc["hold_list_sha256"]:
        _fail("hold_list_checksum")
    for flag, value in (("answer_keys_modified", False),
                        ("learner_history_modified", False),
                        ("educator_approvals", 0),
                        ("educational_acceptance", "NO-GO"),
                        ("public_release", "NO-GO")):
        if doc.get(flag) != value:
            _fail("governance_flag", flag)
    selectors: set[tuple[str, str]] = set()
    ids: set[str] = set()
    for h in doc["holds"]:
        if h["question_id"] in ids:
            _fail("duplicate_hold_question", h["question_id"])
        ids.add(h["question_id"])
        if h["review_state"] != "PENDING":
            _fail("review_state", h["hold_id"])
        for s in h["selectors"]:
            key = (s["asset_path"], h["question_id"])
            if key in selectors:
                _fail("duplicate_exact_selector", "%s %s" % key)
            selectors.add(key)
    if len(doc["holds"]) != doc["logical_hold_count"]:
        _fail("logical_hold_count")
    if len(selectors) != doc["exact_selector_count"]:
        _fail("selector_count_mismatch")


def verify_against_assets(doc: dict, root: Path = ROOT) -> dict:
    """Every selector must resolve to exactly one bundled row, byte-exact."""
    packs: dict[str, tuple[str, dict]] = {}
    resolved = 0
    for h in doc["holds"]:
        for s in h["selectors"]:
            path = s["asset_path"]
            if path not in packs:
                file = root / path
                if not file.is_file():
                    _fail("unknown_source_asset", path)
                raw = file.read_bytes()
                index: dict[str, list] = defaultdict(list)
                for number, line in enumerate(raw.decode("utf-8").splitlines(), 1):
                    if line.strip():
                        row = json.loads(line)
                        index[row.get("id")].append((number, row))
                packs[path] = (sha(raw), index)
            pack_sha, index = packs[path]
            if pack_sha != s["pack_sha256"]:
                _fail("pack_version_mismatch", path)
            matches = index.get(h["question_id"], [])
            if not matches:
                _fail("missing_exact_question", "%s %s" % (path, h["question_id"]))
            if len(matches) != 1:
                _fail("duplicated_identity", "%s %s" % (path, h["question_id"]))
            number, row = matches[0]
            if number != s["source_line"]:
                _fail("row_line_mismatch", "%s %s" % (path, h["question_id"]))
            if sha(encode(row)) != s["row_sha256"]:
                _fail("row_version_mismatch", "%s %s" % (path, h["question_id"]))
            if (row.get("packId") != s["declared_row_pack_id"]
                    or row.get("curriculumVersion") != s["curriculum_version"]):
                _fail("row_pack_or_curriculum_version", h["question_id"])
            resolved += 1
    return {"resolved_selectors": resolved, "assets": len(packs),
            "ambiguous_identities": 0}


def _dart_str(value: str) -> str:
    if "'" in value or "\\" in value or "$" in value or "\n" in value:
        _fail("unsafe_dart_literal", value)
    return "'" + value + "'"


def render_dart(doc: dict) -> str:
    out = [
        "// GENERATED by scripts/integrity_holds.py from",
        "// tool/integrity_holds/mi_curr20b_hold_list.json. Do not edit by hand;",
        "// scripts/test_integrity_holds.py fails if this file drifts.",
        "//",
        "// MI-CURR-20B: exact MI-CURR-20A question-integrity holds. Each entry",
        "// names one (asset path, question id) row that must not be served to a",
        "// learner while its review is PENDING. Answer keys are unchanged.",
        "",
        "// ignore_for_file: lines_longer_than_80_chars",
        "",
        "import 'question_integrity_holds.dart';",
        "",
        "const String miCurr20HoldListSha256 =",
        "    %s;" % _dart_str(doc["hold_list_sha256"]),
        "const String miCurr20SourceManifestSha256 =",
        "    %s;" % _dart_str(doc["source"]["manifest_sha256"]),
        "const int miCurr20LogicalHoldCount = %d;" % doc["logical_hold_count"],
        "const int miCurr20ExactSelectorCount = %d;" % doc["exact_selector_count"],
        "",
        "const List<IntegrityHoldSelector> miCurr20HoldSelectors = [",
    ]
    for h in doc["holds"]:
        for s in h["selectors"]:
            out.append(
                "  IntegrityHoldSelector(%s, %s, %s, %s, %s, %d, scored: %s),"
                % (_dart_str(h["hold_id"]), _dart_str(h["question_id"]),
                   _dart_str(h["stage"]), _dart_str(s["asset_path"]),
                   _dart_str(s["row_sha256"]), s["source_line"],
                   "true" if ROLES[s["role"]] else "false"))
    out.append("];")
    return "\n".join(out) + "\n"


def load_list(root: Path = ROOT) -> dict:
    return json.loads((root / HOLD_LIST).read_text(encoding="utf-8"))


def check(root: Path = ROOT) -> dict:
    doc = load_list(root)
    validate_list(doc)
    report = verify_against_assets(doc, root)
    dart = (root / DART_OUT).read_bytes().decode("utf-8")
    if dart != render_dart(doc):
        _fail("dart_constant_out_of_sync", str(DART_OUT))
    return report


def main(argv: list[str]) -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build")
    b.add_argument("--manifest", required=True)
    b.add_argument("--eligibility", required=True)
    b.add_argument("--package-sha256", required=True)
    b.add_argument("--manifest-file-sha256", required=True)
    sub.add_parser("check")
    args = parser.parse_args(argv)
    try:
        if args.cmd == "build":
            raw = Path(args.manifest).read_bytes()
            if sha(raw) != args.manifest_file_sha256:
                _fail("manifest_file_sha256_mismatch")
            doc = derive(json.loads(raw), json.loads(
                Path(args.eligibility).read_bytes()), args.package_sha256,
                args.manifest_file_sha256)
            validate_list(doc)
            verify_against_assets(doc)
            (ROOT / HOLD_LIST).parent.mkdir(parents=True, exist_ok=True)
            (ROOT / HOLD_LIST).write_bytes(encode(doc))
            (ROOT / DART_OUT).parent.mkdir(parents=True, exist_ok=True)
            (ROOT / DART_OUT).write_bytes(render_dart(doc).encode("utf-8"))
        report = check()
    except HoldError as error:
        print("BLOCKED:", error)
        return 1
    print(json.dumps(report, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
