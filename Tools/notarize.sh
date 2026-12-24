#!/bin/bash
# Each invocation is a separate Actions step. Only sign and submit see credentials.
set +x
set -euo pipefail
umask 077

fail() {
    echo "::error::$*" >&2
    exit 1
}

require() {
    local name
    for name in "$@"; do
        [[ -n "${!name:-}" ]] || fail "Missing $name. See docs/NOTARIZATION.md."
    done
}

require RUNNER_TEMP GITHUB_REF_NAME
[[ "$GITHUB_REF_NAME" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Expected a stable version tag.'
work="$RUNNER_TEMP/tidymeter-signing"
bundle='TidyMeter Mac Cleaner.app'
app="$work/app/$bundle"

case "${1:-}" in
    prepare)
        require BUILD_SHA256
        mkdir -p "$work/app"
        cd "$work"
        cp "$RUNNER_TEMP/download/"* unsigned.zip
        printf '%s  unsigned.zip\n' "$BUILD_SHA256" | shasum -a 256 -c -
        ditto -x -k unsigned.zip app
        plist="$app/Contents/Info.plist"
        [[ ! -L "$app" && -d "$app" ]] || fail 'Unexpected app bundle.'
        [[ "$(plutil -extract CFBundleIdentifier raw "$plist")" == io.github.yernsun.mac-cleaner ]] || fail 'Unexpected bundle identifier.'
        [[ "v$(plutil -extract CFBundleShortVersionString raw "$plist")" == "$GITHUB_REF_NAME" ]] || fail 'Tag does not match app version.'
        codesign --verify --strict --all-architectures "$app"
        ;;
    sign)
        require APPLE_CERTIFICATE_P12_BASE64 APPLE_CERTIFICATE_PASSWORD APPLE_TEAM_ID
        [[ "$APPLE_TEAM_ID" =~ ^[A-Z0-9]{10}$ ]] || fail 'Invalid Team ID.'
        previous=()
        while IFS= read -r path; do
            [[ -z "$path" ]] || previous+=("$path")
        done < <(security list-keychains -d user | sed -E 's/^[[:space:]]*"//; s/"[[:space:]]*$//')
        private=$(mktemp -d "$RUNNER_TEMP/signing.XXXXXXXX")
        keychain="$private/build.keychain-db"
        cleanup() {
            if (( ${#previous[@]} )); then
                security list-keychains -d user -s "${previous[@]}" || true
            fi
            security delete-keychain "$keychain" >/dev/null 2>&1 || true
            rm -rf "$private"
        }
        trap cleanup EXIT
        password=$(openssl rand -hex 32)
        printf '%s' "$APPLE_CERTIFICATE_P12_BASE64" | /usr/bin/base64 -D > "$private/identity.p12"
        unset APPLE_CERTIFICATE_P12_BASE64
        security create-keychain -p "$password" "$keychain"
        if (( ${#previous[@]} )); then
            security list-keychains -d user -s "$keychain" "${previous[@]}"
        else
            security list-keychains -d user -s "$keychain"
        fi
        security unlock-keychain -p "$password" "$keychain"
        security import "$private/identity.p12" -k "$keychain" -f pkcs12 -x \
            -P "$APPLE_CERTIFICATE_PASSWORD" -T /usr/bin/codesign
        unset APPLE_CERTIFICATE_PASSWORD
        security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$password" "$keychain" >/dev/null
        unset password
        identity=$(security find-identity -v -p codesigning "$keychain" |
            awk -v team="($APPLE_TEAM_ID)" '/"Developer ID Application: / && index($0, team) { print $2 }')
        [[ "$identity" =~ ^[A-Fa-f0-9]{40}$ ]] || fail 'Expected exactly one valid Developer ID Application identity for the configured team.'
        codesign --force --sign "$identity" --keychain "$keychain" --options runtime --timestamp "$app"
        codesign --verify --strict --all-architectures "$app"
        details=$(codesign --display --verbose=4 "$app" 2>&1)
        grep -Fxq "TeamIdentifier=$APPLE_TEAM_ID" <<< "$details" || fail 'Wrong signing team.'
        grep -q '^Authority=Developer ID Application:' <<< "$details" || fail 'Wrong signing certificate.'
        grep -q '^Timestamp=' <<< "$details" || fail 'Missing secure timestamp.'
        grep -q 'flags=.*(runtime)' <<< "$details" || fail 'Missing Hardened Runtime.'
        ;;
    submit)
        require APPLE_API_KEY_P8_BASE64 APPLE_API_KEY_ID APPLE_API_ISSUER_ID
        private=$(mktemp -d "$RUNNER_TEMP/notary.XXXXXXXX")
        trap 'rm -rf "$private"' EXIT
        printf '%s' "$APPLE_API_KEY_P8_BASE64" | /usr/bin/base64 -D > "$private/key.p8"
        unset APPLE_API_KEY_P8_BASE64
        ditto -c -k --keepParent "$app" "$private/submission.zip"
        result="$private/result.json"
        status_code=0
        xcrun notarytool submit "$private/submission.zip" --key "$private/key.p8" \
            --key-id "$APPLE_API_KEY_ID" --issuer "$APPLE_API_ISSUER_ID" \
            --wait --timeout 60m --output-format json > "$result" || status_code=$?
        submission=$(plutil -extract id raw -expect string "$result") || submission=""
        status=$(plutil -extract status raw -expect string "$result") || status=""
        echo "Apple submission ${submission:-unknown} (${status:-no status})"
        [[ "$status_code" == 0 && -n "$submission" && "$status" == Accepted ]] ||
            fail 'Apple did not accept the submission. See docs/NOTARIZATION.md to retrieve the log.'
        ;;
    package)
        require GITHUB_OUTPUT GITHUB_STEP_SUMMARY
        xcrun stapler staple "$app"
        cd "$work"
        archive=TidyMeter-Mac-Cleaner-notarized.zip
        ditto -c -k --keepParent "$app" "$archive"
        # Verify the actual bytes destined for the release, including the stapled ticket.
        ditto -x -k "$archive" verified
        final="$work/verified/$bundle"
        xcrun lipo "$final/Contents/MacOS/TidyMeter" -verify_arch arm64 x86_64
        codesign --verify --strict --all-architectures "$final"
        xcrun stapler validate "$final"
        spctl --assess --type execute --verbose=4 "$final"
        digest=$(shasum -a 256 "$archive" | cut -d ' ' -f 1)
        echo "sha256=$digest" >> "$GITHUB_OUTPUT"
        echo "### Developer ID signed and notarized · SHA-256" >> "$GITHUB_STEP_SUMMARY"
        echo "$digest  TidyMeter-Mac-Cleaner-universal.zip" >> "$GITHUB_STEP_SUMMARY"
        ;;
    *) fail 'Usage: notarize.sh prepare|sign|submit|package' ;;
esac
