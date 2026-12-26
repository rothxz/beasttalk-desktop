#!/usr/bin/env bash
# Run in the app's folder before a build: writes .env from the NITRO_PUBLIC_*
# variables, and stops a build that must not ship.
# Reads RELEASE, HAS_CERTIFICATE and HAS_NOTARY.
set -euo pipefail

fail() {
  echo "::error::$1"
  exit 1
}

# Where the later steps write what they print.
mkdir -p "$RUNNER_TEMP/logs"

# An app without these can't reach the server, so don't spend an hour on it.
for name in NITRO_PUBLIC_SUPABASE_URL NITRO_PUBLIC_SUPABASE_ANON_KEY; do
  [ -n "${!name:-}" ] || fail "The secret $name is missing from the release environment."
done
[ -n "${NITRO_PUBLIC_KLIPY_API_KEY:-}" ] ||
  echo "::warning::NITRO_PUBLIC_KLIPY_API_KEY is missing: GIFs and stickers won't work in this build."

# Set values only: an empty one would win over the app's default.
printenv | grep -E '^NITRO_PUBLIC_[A-Z_]+=.' > .env

# Test modes of src/config/app.ts.
if grep -qE '^export const (SCREENSHOT_DEMO|SIMULATE_WINDOWS) = true' src/config/app.ts; then
  fail "A test mode is on in src/config/app.ts."
fi

# macos/config.json and windows/config.json have package.json's version.
bun scripts/bump-version.ts --check > "$RUNNER_TEMP/logs/versions.log" 2>&1 ||
  fail "The versions are out of step: run 'bun run bump' and commit."

# macOS refuses to open a downloaded app that isn't signed and notarized.
if [ "$RELEASE" = true ] && [ "$(uname)" = Darwin ] &&
  { [ "${HAS_CERTIFICATE:-}" != true ] || [ "${HAS_NOTARY:-}" != true ]; }; then
  fail "A release needs the Mac signing and notarization secrets (listed in release.yml)."
fi
