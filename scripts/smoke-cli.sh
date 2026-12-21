#!/usr/bin/env bash
# Test the shipped archive outside the source tree. No test payload is sent to USB.
set -euo pipefail
cd "$(dirname "$0")/.."
archive=${1:?usage: smoke-cli.sh archive}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cli="$tmp/RockchipDDRTestUtilityCLI"
case "$archive" in
    *-macos.tar.gz)
        shasum -a 256 -c "$archive.sha256"
        tar -xzf "$archive" -C "$tmp"
        lipo "$cli" -verify_arch arm64 x86_64
        codesign --verify "$cli"
        arch -x86_64 "$cli" --help | grep -- '--usb-address'
        ;;
    *-linux-*.tar.xz)
        sha256sum -c "$archive.sha256"
        tar -xJf "$archive" -C "$tmp"
        test "$(tar -tJf "$archive")" = "RockchipDDRTestUtilityCLI"
        # EmbeddedCfgsTests verify the decoded tree. Also verify that the
        # actual release ELF contains the same blob tested by SwiftPM.
        python3 - "$cli" <<'PYTHON'
from pathlib import Path
import sys
blob = Path("Sources/CDDRBlob/ddr_cfgs.blob").read_bytes()
assert len(blob) > 8 and blob in Path(sys.argv[1]).read_bytes()
PYTHON
        ldd "$cli" > "$tmp/dependencies"
        cat "$tmp/dependencies"
        if grep -Eq 'not found|libswift' "$tmp/dependencies"; then exit 1; fi
        ;;
    *) echo "Unknown CLI archive: $archive" >&2; exit 1 ;;
esac
mkdir "$tmp/empty"
cd "$tmp/empty"
"$cli" --help | grep -- '--usb-address'
status=0
"$cli" --detect --usb-address 0 --json > bad.json || status=$?
test "$status" = 1
python3 -c 'import json; r = json.load(open("bad.json")); assert not r["pass"] and r["errorCode"] == "badArgument"'
status=0
"$cli" --list --json > list.json || status=$?
python3 - "$status" <<'PY'
import json, sys
r = json.load(open("list.json"))
assert r["mode"] == "list", r
if r["pass"]:
    assert sys.argv[1] == "0" and r["devices"]
    assert all(d["deviceID"] and 1 <= d["usbAddress"] <= 127 for d in r["devices"])
else:
    assert sys.argv[1] == "1" and r["errorCode"] == "noDevice" and r["devices"] == [], r
PY
