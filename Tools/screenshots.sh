#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
contents="$work/Preview.app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources" docs/images
cp Resources/Info.plist "$contents/"
cp -R Resources/*.lproj Resources/AppIcon.icns "$contents/Resources/"
xcrun swiftc -swift-version 5 -target "$(uname -m)-apple-macosx13.0" -sdk "$(xcrun --show-sdk-path)" \
    -module-cache-path "${TMPDIR:-/tmp}/MacSpace-modules-$UID" \
    Sources/{App,Audit,CLI,Downloads,LanguagePicker,Localization,SpaceView,TreeWalk}.swift \
    Tools/Preview.swift -o "$contents/MacOS/MacSpace"
"$contents/MacOS/MacSpace"
