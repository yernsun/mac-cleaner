#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ $# -eq 0 ]]; then
    ./build.sh
fi
app="${1:-dist/TidyMeter Mac Cleaner.app}"
cli="$app/Contents/MacOS/TidyMeter"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Give test executables their own main bundle with the exact shipped resources.
sdk=$(xcrun --sdk macosx --show-sdk-path)
for test in TreeTest AuditTest LocalizationTest; do
    contents="$work/$test.app/Contents"
    mkdir -p "$contents/MacOS"
    cp "$app/Contents/Info.plist" "$contents/"
    cp -R "$app/Contents/Resources" "$contents/"
    xcrun swiftc -swift-version 5 -target "$(uname -m)-apple-macosx13.0" -sdk "$sdk" \
        -module-cache-path "$work/modules" Sources/{Audit,Downloads,Localization,TreeWalk}.swift \
        "Tests/$test.swift" -o "$contents/MacOS/TidyMeter"
    "$contents/MacOS/TidyMeter"
done

# Never scan a developer's real home directory in tests.
fixture="$work/sample folder"
mkdir "$fixture"
echo "TidyMeter" > "$fixture/test.txt"
for language in en zh-Hans zh-Hant ja; do
    case "$language" in
        en) usage=Usage ;;
        zh-*) usage=用法 ;;
        ja) usage=使い方 ;;
    esac
    "$cli" --lang "$language" --help | grep -F "$usage"
    "$cli" --lang "$language" --scan "$fixture" --json > "$work/$language.json"
    plutil -extract total raw -expect integer "$work/$language.json" >/dev/null
    cmp "$work/en.json" "$work/$language.json"
done
echo "CLI tests passed"
