#!/bin/bash
# Exercise the release gates offline. No Apple account or signing identity required.
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
archive=$1
tag="v$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
digest=$(shasum -a 256 "$archive" | cut -d ' ' -f 1)
mkdir "$temp/bin" "$temp/download"
cp "$archive" "$temp/download/input.zip"

# Isolate the process from any developer credentials and never contact Apple.
run_step() {
    env -i PATH="$temp/bin:/usr/bin:/bin:/usr/sbin:/sbin" RUNNER_TEMP="$temp" \
        GITHUB_REF_NAME="$tag" BUILD_SHA256="$digest" "$@"
}
expect_failure() {
    local expected=$1
    shift
    if run_step "$@" >"$temp/error" 2>&1; then
        echo "Expected failure: $expected" >&2
        exit 1
    fi
    grep -Fq "$expected" "$temp/error" || { cat "$temp/error" >&2; exit 1; }
}
script=./Tools/notarize.sh
run_step "$script" prepare
expect_failure 'Missing APPLE_CERTIFICATE_P12_BASE64' "$script" sign
expect_failure 'Missing APPLE_API_KEY_P8_BASE64' "$script" submit
expect_failure 'Expected a stable version tag' GITHUB_REF_NAME=v1.2.3-beta "$script" prepare
expect_failure 'Tag does not match' GITHUB_REF_NAME="v9${tag#v}" "$script" prepare

cat > "$temp/bin/xcrun" <<'MOCK'
#!/bin/bash
[[ "$1" == notarytool && "$2" == submit && -s "$3" ]] || exit 42
printf '{"id":"test-run","status":"%s"}\n' "$RESPONSE"
exit "$EXIT_CODE"
MOCK
chmod +x "$temp/bin/xcrun"
fixture=(APPLE_API_KEY_P8_BASE64=Zml4dHVyZQ== APPLE_API_KEY_ID=fixture APPLE_API_ISSUER_ID=fixture)
expect_failure 'did not accept' "${fixture[@]}" RESPONSE=Invalid EXIT_CODE=0 "$script" submit
expect_failure 'did not accept' "${fixture[@]}" RESPONSE=Accepted EXIT_CODE=1 "$script" submit
run_step "${fixture[@]}" RESPONSE=Accepted EXIT_CODE=0 "$script" submit
[[ -z "$(find "$temp" -name key.p8 -print -quit)" ]]
echo 'Offline notarization checks passed'
