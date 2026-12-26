#!/usr/bin/env bash
# Puts the Developer ID certificate in a keychain of its own and stores the
# notarization login, then hands their names to the later steps as
# SIGNING_IDENTITY and NOTARY_PROFILE.
set -euo pipefail

keychain="$RUNNER_TEMP/signing.keychain-db"
certificate="$RUNNER_TEMP/certificate.p12"
keychain_password=$(uuidgen)
trap 'rm -f "$certificate"' EXIT

security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 21600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
# notarytool and codesign look in the default keychain and the search list.
security default-keychain -s "$keychain"
security list-keychains -d user -s "$keychain" login.keychain-db

printf '%s' "$MAC_CSC_LINK" | base64 --decode > "$certificate"
security import "$certificate" -k "$keychain" -P "$MAC_CSC_KEY_PASSWORD" -T /usr/bin/codesign
# Lets codesign use the key without a password prompt.
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$keychain_password" "$keychain" > /dev/null

identity=$(security find-identity -v -p codesigning "$keychain" |
  sed -nE 's/.*"(Developer ID Application: .*)"$/\1/p' | head -1)
if [ -z "$identity" ]; then
  echo "::error::MAC_CSC_LINK has no valid \"Developer ID Application\" certificate with its private key."
  exit 1
fi
echo "SIGNING_IDENTITY=$identity" >> "$GITHUB_ENV"

if [ "${HAS_NOTARY:-}" = true ]; then
  xcrun notarytool store-credentials beasttalk-notary \
    --apple-id "$APPLE_ID" --team-id "$APPLE_TEAM_ID" --password "$APPLE_APP_SPECIFIC_PASSWORD"
  echo "NOTARY_PROFILE=beasttalk-notary" >> "$GITHUB_ENV"
else
  echo "::warning::No notarization secrets: Gatekeeper will block this build on other Macs."
fi
