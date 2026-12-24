#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
work=$(mktemp -d "$PWD/dist/.build.XXXXXXXX")
trap 'rm -rf "$work"' EXIT

# Stage a fresh bundle so removed resources cannot survive a rebuild.
app="$work/TidyMeter Mac Cleaner.app"
binary="$app/Contents/MacOS/TidyMeter"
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
    echo "Building TidyMeter ($arch)"
    xcrun swiftc -swift-version 5 -target "$arch-apple-macosx13.0" -sdk "$sdk" \
        -O -whole-module-optimization -module-cache-path "$work/modules" \
        Sources/*.swift -o "$work/TidyMeter-$arch"
done
xcrun lipo -create "$work/TidyMeter-arm64" "$work/TidyMeter-x86_64" -output "$binary"
xcrun lipo "$binary" -verify_arch arm64 x86_64
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --all-architectures "$app"
ditto -c -k --keepParent "$app" "$work/TidyMeter-Mac-Cleaner-universal.zip"

if [[ -e "dist/TidyMeter Mac Cleaner.app" ]]; then
    mv "dist/TidyMeter Mac Cleaner.app" "$work/previous.app"
fi
mv "$app" dist/
mv "$work/TidyMeter-Mac-Cleaner-universal.zip" dist/
echo "Built dist/TidyMeter Mac Cleaner.app and dist/TidyMeter-Mac-Cleaner-universal.zip"
