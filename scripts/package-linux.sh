#!/usr/bin/env bash
# Build natively. Keep libusb dynamic and ship the Swift runtime inside the CLI.
set -euo pipefail
cd "$(dirname "$0")/.."
case "$(uname -s)-$(uname -m)" in
    Linux-aarch64) arch=arm64 ;;
    Linux-x86_64) arch=x86_64 ;;
    *) echo "Build on Linux arm64 or x86_64." >&2; exit 1 ;;
esac

cli=RockchipDDRTestUtilityCLI
swift build -c release --product "$cli" --static-swift-stdlib
bin=$(swift build -c release --show-bin-path)
archive="$cli-linux-$arch.tar.xz"
tar -cJf "$archive" DDRTestFiles -C "$bin" "$cli"
sha256sum "$archive" > "$archive.sha256"
echo "Created $archive and $archive.sha256"
