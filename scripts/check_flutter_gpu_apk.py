#!/usr/bin/env python3
"""Check the Flutter GPU opt-in in a packaged APK (MI-INT-02E, D-1).

Reads the compiled AndroidManifest.xml with `aapt2 dump xmltree` and reports
whether the application carries
`io.flutter.embedding.android.EnableFlutterGPU=true`.

    python scripts/check_flutter_gpu_apk.py --expect present|absent APK [APK ...]

Only the 3D prototype debug/profile builds (FLIGHT_PATH_3D_PROTOTYPE=true)
may carry the key. Every flag-off build and every release build must not.

aapt2 is taken from --aapt2, then $AAPT2, then the newest Android SDK
build-tools under $ANDROID_HOME / $ANDROID_SDK_ROOT / the default Windows SDK.

Exit codes: 0 every APK as expected; 1 an APK not as expected; 2 usage or
tool error.
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

GPU_KEY = "io.flutter.embedding.android.EnableFlutterGPU"
# aapt2 prints a compiled boolean as "true", or as its raw TYPE_INT_BOOLEAN.
_TRUE_VALUES = {"true", "(type 0x12)0xffffffff", "0xffffffff", "-1"}

_ELEMENT = re.compile(r"^(?P<indent>\s*)E: (?P<tag>[\w.:-]+)")
_ATTR = re.compile(
    r"^(?P<indent>\s*)A: (?:[^:]+:)?(?:http://schemas\.android\.com/apk/res/android:)?"
    r"(?P<name>[\w.-]+)(?:\(0x[0-9a-f]+\))?=(?P<value>.*)$"
)


def _clean(value: str) -> str:
    value = value.strip()
    raw = re.search(r'\(Raw: "(.*)"\)$', value)
    if raw:
        return raw.group(1)
    if value.startswith('"') and value.endswith('"'):
        return value[1:-1]
    return value


def parse_application_meta_data(xmltree: str) -> dict[str, str]:
    """Returns {name: value} for <meta-data> elements directly under <application>."""
    stack: list[tuple[int, str]] = []
    current: dict[str, str] | None = None
    found: dict[str, str] = {}

    def close_current() -> None:
        nonlocal current
        if current is not None and "name" in current:
            found[current["name"]] = current.get("value", current.get("resource", ""))
        current = None

    for line in xmltree.splitlines():
        element = _ELEMENT.match(line)
        if element:
            close_current()
            depth = len(element.group("indent"))
            while stack and stack[-1][0] >= depth:
                stack.pop()
            tag = element.group("tag")
            parent = stack[-1][1] if stack else None
            stack.append((depth, tag))
            if tag == "meta-data" and parent == "application":
                current = {}
            continue
        attr = _ATTR.match(line)
        if attr and current is not None:
            current[attr.group("name")] = _clean(attr.group("value"))
    close_current()
    return found


def gpu_enabled(xmltree: str) -> bool:
    value = parse_application_meta_data(xmltree).get(GPU_KEY)
    return value is not None and value.lower() in _TRUE_VALUES


def find_aapt2(explicit: str | None) -> str:
    if explicit:
        return explicit
    if os.environ.get("AAPT2"):
        return os.environ["AAPT2"]
    roots = [os.environ.get("ANDROID_HOME"), os.environ.get("ANDROID_SDK_ROOT")]
    local = os.environ.get("LOCALAPPDATA")
    if local:
        roots.append(str(Path(local) / "Android" / "Sdk"))
    for root in filter(None, roots):
        tools = Path(root) / "build-tools"
        if not tools.is_dir():
            continue
        for version in sorted(tools.iterdir(), reverse=True):
            for name in ("aapt2.exe", "aapt2"):
                candidate = version / name
                if candidate.is_file():
                    return str(candidate)
    raise FileNotFoundError("aapt2 not found; pass --aapt2 or set AAPT2")


def dump_manifest(aapt2: str, apk: str) -> str:
    return subprocess.run(
        [aapt2, "dump", "xmltree", "--file", "AndroidManifest.xml", apk],
        check=True,
        capture_output=True,
        text=True,
        encoding="utf-8",
    ).stdout


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--expect", choices=("present", "absent"), required=True)
    parser.add_argument("--aapt2")
    parser.add_argument("apks", nargs="+")
    args = parser.parse_args(argv)
    try:
        aapt2 = find_aapt2(args.aapt2)
    except FileNotFoundError as error:
        print(error, file=sys.stderr)
        return 2
    ok = True
    for apk in args.apks:
        try:
            enabled = gpu_enabled(dump_manifest(aapt2, apk))
        except (OSError, subprocess.CalledProcessError) as error:
            print(f"ERROR {apk}: {error}", file=sys.stderr)
            return 2
        state = "present" if enabled else "absent"
        verdict = "OK" if state == args.expect else "UNEXPECTED"
        ok &= state == args.expect
        print(f"{verdict} {Path(apk).name}: {GPU_KEY} {state}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
