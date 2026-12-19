#!/usr/bin/env python3
"""Release-build isolation check for developer-only features (MI-PRODUCT-11A).

    python scripts/check_release_isolation.py [--expect-package ID] APK

Checks one packaged Android **release** APK:

1. It is a release AOT build: it has ``lib/arm64-v8a/libapp.so`` and no
   debug ``kernel_blob.bin``.
2. No entry carries curriculum-candidate, private-evidence or research
   material (the candidate archive is delivered app-private to the
   developer-only product01 build, never bundled).
3. The compiled Dart snapshot (``libapp.so``) contains none of the marker
   strings that exist only in the developer-only curriculum candidate
   viewer, the developer-only 3D flight lab and its challenges, or the
   unconnected verified-tutor boundary. These features are guarded by
   ``flag && !kReleaseMode`` (or are imported by nothing), so the release
   compiler must tree-shake them away.
4. Control strings that the shipped product does use are present, which
   proves the search itself works on this snapshot.
5. Optionally, ``output-metadata.json`` next to the APK names the expected
   application ID (the production ID, never the product01 identity).

Exit codes: 0 isolated as expected; 1 an isolation failure; 2 usage error.
"""
from __future__ import annotations

import argparse
import json
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import production_asset_policy  # noqa: E402

LIBAPP = "lib/arm64-v8a/libapp.so"
DEBUG_KERNEL = "assets/flutter_assets/kernel_blob.bin"

# Entry-name fragments that must never be packaged.
FORBIDDEN_ENTRY_FRAGMENTS = (
    "candidate-package",
    "dev_content/",
    "mi_curr",
    "research_private",
    "qa_evidence_private",
    "parent_intelligence/",
    "parent_guides/",
    "mi_parent",
)

# Strings defined only in developer-only or unconnected code.
ABSENT_MARKERS = {
    "curriculum candidate viewer": (
        "Development candidates only",
        "Curriculum binding coverage, topics and levels.",
        "Awaiting curriculum mapping. This worked example ",
    ),
    "3D flight lab": (
        "Developer preview: Flight Path Lab 3D",
    ),
    "flight maths challenges": (
        "Enter a bearing as a number of degrees, for example 045.",
        "Enter a distance in kilometres, for example 6.",
    ),
    "Parent Intelligence pilot": (
        "/dev/parent-intelligence",
        "Open Parent Maths Guide",
        "MI.PARENT05.FRACTIONS.V1",
        "MI.PARENT01.COACH.01",
        "mi_parent03_synthetic_fixture_state",
        "synthetic-p09b_dee",
    ),
    "verified-tutor boundary": (
        "InMemoryAttemptRecorder",
        "PracticeItemResult",
    ),
}

# Strings the shipped product uses (search controls).
PRESENT_CONTROLS = (
    "Tailor content to your learning level",
    "Curriculum Settings",
    "ContinueLearningProgress",
)


def _contains(blob: bytes, text: str) -> bool:
    # Dart AOT stores one-byte strings as Latin-1 and others as UTF-16LE.
    return text.encode("latin-1", "ignore") in blob or (
        text.encode("utf-16-le") in blob
    )


def check(apk: Path, expect_package: str | None = None, *, root: Path | None = None) -> list[str]:
    """Returns the list of failures (empty when isolated)."""
    failures: list[str] = []
    with zipfile.ZipFile(apk) as z:
        names = z.namelist()
        if LIBAPP not in names:
            failures.append(f"not a release AOT build: {LIBAPP} missing")
        if DEBUG_KERNEL in names:
            failures.append(f"debug kernel present: {DEBUG_KERNEL}")
        for name in names:
            low = name.lower()
            for frag in FORBIDDEN_ENTRY_FRAGMENTS:
                if frag in low:
                    failures.append(f"forbidden entry packaged: {name}")
        blob = z.read(LIBAPP) if LIBAPP in names else b""
        # Parent resources must not move from tree-shaken Dart into bundled
        # JSON/text/package assets as a way around the compiled-code check.
        for name in names:
            if name.startswith("assets/") and not name.endswith("/"):
                data = z.read(name)
                for feature, markers in ABSENT_MARKERS.items():
                    for marker in markers:
                        if _contains(data, marker):
                            failures.append(f"{feature} marker in release asset {name}: {marker!r}")
    if blob:
        for feature, markers in ABSENT_MARKERS.items():
            for marker in markers:
                if _contains(blob, marker):
                    failures.append(f"{feature} marker in release snapshot: {marker!r}")
        for control in PRESENT_CONTROLS:
            if not _contains(blob, control):
                failures.append(f"control string missing (search invalid): {control!r}")
    if expect_package:
        meta = apk.with_name("output-metadata.json")
        if not meta.exists():
            failures.append(f"{meta.name} not found next to the APK")
        else:
            app_id = json.loads(meta.read_text(encoding="utf-8")).get("applicationId")
            if app_id != expect_package:
                failures.append(f"applicationId {app_id!r} != {expect_package!r}")
    # Every entrypoint enforces the policy, including programmatic callers.
    failures.extend(production_asset_policy.check_apk(
        apk, root or Path(__file__).resolve().parents[1]))
    return failures


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--expect-package")
    parser.add_argument("apk", type=Path)
    args = parser.parse_args(argv)
    if not args.apk.is_file():
        print(f"usage error: {args.apk} is not a file", file=sys.stderr)
        return 2
    failures = check(args.apk, args.expect_package, root=Path(__file__).resolve().parents[1])
    for f in failures:
        print(f"FAIL  {f}")
    markers = sum(len(m) for m in ABSENT_MARKERS.values())
    if failures:
        print(f"RESULT: FAIL ({len(failures)} problem(s))")
        return 1
    print(
        f"RESULT: PASS - release AOT, no forbidden entries, {markers} developer-only "
        f"markers absent, {len(PRESENT_CONTROLS)} controls present; trusted curriculum asset policy PASS"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
