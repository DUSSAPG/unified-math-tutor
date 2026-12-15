#!/usr/bin/env bash
# MI-PRODUCT-04: deliver the hash-verified MI-CURR-03 candidate archive into
# the isolated product01 app's PRIVATE storage, and nowhere else.
#
#   tool/mi_product04/deliver_candidate_archive.sh --check
#       Host only: verify the repository archive against the pinned hash.
#   tool/mi_product04/deliver_candidate_archive.sh <adb-serial>
#       Copy it into the installed debug product01 app (needs separate
#       owner authorisation for device access).
#
# Rules:
# - Target identity is fixed: com.quantumlab.mathtutor.gb.product01. The
#   production app (com.quantumlab.mathtutor.gb) is never addressed.
# - The bytes are streamed through `adb exec-in run-as <app>` straight into
#   the app's files/ directory. Shared, external or temporary device storage
#   is never used, not even as a staging step.
# - The archive is hashed before sending, on the device after writing, and
#   moved into place only if both match the pin. A mismatch deletes the copy.
# - run-as works only for a debuggable build, so a release build cannot be
#   targeted.
set -euo pipefail
export MSYS_NO_PATHCONV=1

APP_ID="com.quantumlab.mathtutor.gb.product01"
PIN="e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe"
REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ARCHIVE="$REPO_ROOT/dev_content/mi_curr_03/candidate-package.zip"
DEST_DIR="files/mi_curr"
DEST="$DEST_DIR/candidate-package.zip"
PARTIAL="$DEST.partial"

fail() { echo "deliver_candidate_archive: $*" >&2; exit 1; }

[ -f "$ARCHIVE" ] || fail "missing $ARCHIVE"
local_sha="$(sha256sum "$ARCHIVE" | cut -c1-64)"
[ "$local_sha" = "$PIN" ] || fail "repository archive does not match the pinned hash"

if [ "${1:-}" = "--check" ]; then
  echo "archive OK: $local_sha"
  exit 0
fi

SERIAL="${1:-}"
[ -n "$SERIAL" ] || fail "usage: $0 --check | <adb-serial>"
ADB=(adb -s "$SERIAL")

# The isolated identity must be installed and debuggable.
"${ADB[@]}" shell pm path "$APP_ID" >/dev/null || fail "$APP_ID is not installed"
"${ADB[@]}" shell run-as "$APP_ID" true || fail "$APP_ID is not debuggable (run-as refused)"

"${ADB[@]}" shell run-as "$APP_ID" mkdir -p "$DEST_DIR"
"${ADB[@]}" exec-in run-as "$APP_ID" sh -c "cat > $PARTIAL" < "$ARCHIVE"
device_sha="$("${ADB[@]}" exec-out run-as "$APP_ID" sha256sum "$PARTIAL" | cut -c1-64)"
if [ "$device_sha" != "$PIN" ]; then
  "${ADB[@]}" shell run-as "$APP_ID" rm -f "$PARTIAL"
  fail "device copy hash $device_sha does not match the pin; removed"
fi
"${ADB[@]}" shell run-as "$APP_ID" mv -f "$PARTIAL" "$DEST"
"${ADB[@]}" shell run-as "$APP_ID" chmod 600 "$DEST"
final_sha="$("${ADB[@]}" exec-out run-as "$APP_ID" sha256sum "$DEST" | cut -c1-64)"
[ "$final_sha" = "$PIN" ] || fail "final hash mismatch"
echo "delivered to $APP_ID private storage: $DEST ($final_sha)"
