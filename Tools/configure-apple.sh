#!/bin/bash
# Run interactively on the maintainer's Mac. Never pass a password on the command line.
set +x
set -euo pipefail
umask 077

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

if [[ $# != 3 || ! "$1" =~ ^[a-zA-Z0-9_.-]+/[a-zA-Z0-9_.-]+$ ]]; then
    fail "Usage: $0 OWNER/REPO /path/to/DeveloperID.p12 /path/to/AuthKey.p8"
fi
repo=$1
p12=$2
p8=$3
environment=apple-notarization
[[ -f "$p12" && -s "$p12" && -f "$p8" && -s "$p8" ]] || fail 'Both files must exist and be nonempty.'
command -v gh >/dev/null || fail 'Install GitHub CLI and sign in with gh auth login.'
export GH_HOST=github.com
policies=$(gh api "repos/$repo/environments/$environment/deployment-branch-policies" \
    --jq '.total_count == 1 and .branch_policies[0].type == "tag" and .branch_policies[0].name == "v*.*.*"')
[[ "$policies" == true ]] || fail "Configure a single v*.*.* tag policy for $environment first."

echo "Target: https://github.com/$repo → $environment (six environment secrets)"
echo 'Setting a secret replaces its old value. Press Ctrl-C to cancel.'
read -r -p 'Apple Developer Team ID: ' team
read -r -p 'App Store Connect team key ID: ' key_id
read -r -p 'App Store Connect issuer ID: ' issuer
[[ "$team" =~ ^[A-Z0-9]{10}$ && "$key_id" =~ ^[A-Za-z0-9]{10}$ ]] || fail 'Check the Team ID and Key ID.'
[[ "$issuer" =~ ^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$ ]] || fail 'Expected an issuer UUID.'
IFS= read -rs -p 'Password used to export the .p12: ' password
printf '\n'
[[ -n "$password" ]] || fail 'Use a password-protected .p12.'
printf '%s\n' "$password" | /usr/bin/openssl pkcs12 -in "$p12" -passin stdin -noout ||
    fail 'Cannot open the PKCS#12 file. Check its format and password.'
/usr/bin/openssl pkey -in "$p8" -noout -passin pass: || fail 'Cannot read the .p8 key.'

set_secret() {
    gh secret set "$1" --env "$environment" --repo "$repo"
}
printf '%s' "$team" | set_secret APPLE_TEAM_ID
printf '%s' "$key_id" | set_secret APPLE_API_KEY_ID
printf '%s' "$issuer" | set_secret APPLE_API_ISSUER_ID
printf '%s' "$password" | set_secret APPLE_CERTIFICATE_PASSWORD
unset password
/usr/bin/base64 -i "$p12" | set_secret APPLE_CERTIFICATE_P12_BASE64
/usr/bin/base64 -i "$p8" | set_secret APPLE_API_KEY_P8_BASE64
echo 'Saved six environment secrets. The next version tag will validate the credentials with Apple.'
