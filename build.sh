#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
work=$(mktemp -d "$PWD/dist/.build.XXXXXXXX")
trap 'rm -rf "$work"' EXIT

# Stage a fresh bundle so removed resources cannot survive a rebuild.
app="$work/MacSpace.app"
binary="$app/Contents/MacOS/MacSpace"
resources="$app/Contents/Resources"
mkdir -p "$app/Contents/MacOS" "$resources"
plutil -lint Resources/Info.plist Resources/*.lproj/*.strings
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$resources/"
for dir in Resources/*.lproj; do
    mkdir "$resources/${dir##*/}"
    cp "$dir"/*.strings "$resources/${dir##*/}/"
done

sdk=$(xcrun --sdk macosx --show-sdk-path)
for arch in arm64 x86_64; do
    echo "Building MacSpace ($arch)"
    xcrun swiftc -swift-version 5 -target "$arch-apple-macosx13.0" -sdk "$sdk" \
        -O -whole-module-optimization -module-cache-path "$work/modules" \
        Sources/*.swift -o "$work/MacSpace-$arch"
done
xcrun lipo -create "$work/MacSpace-arm64" "$work/MacSpace-x86_64" -output "$binary"
xcrun lipo "$binary" -verify_arch arm64 x86_64
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --all-architectures "$app"
ditto -c -k --keepParent "$app" "$work/MacSpace-universal.zip"

if [[ -e dist/MacSpace.app ]]; then
    mv dist/MacSpace.app "$work/previous.app"
fi
mv "$app" dist/
mv "$work/MacSpace-universal.zip" dist/
echo "Built dist/MacSpace.app and dist/MacSpace-universal.zip"
