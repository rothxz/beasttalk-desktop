#!/usr/bin/env bash
# Last job of release.yml: puts dist/ in a draft release named TAG.
# Reads TAG, VERSION, GITHUB_SHA and GH_TOKEN.
set -euo pipefail

(cd dist && sha256sum -- "BeastTalk-$VERSION-"* > SHA256SUMS.txt)
# The README's links: the same files under names without the version.
cp "dist/BeastTalk-$VERSION-arm64.dmg" dist/BeastTalk-mac-arm64.dmg
cp "dist/BeastTalk-$VERSION-x86_64.dmg" dist/BeastTalk-mac-intel.dmg
cp "dist/BeastTalk-$VERSION-x64-setup.exe" dist/BeastTalk-windows-setup.exe

# Run again, this replaces the draft's files. Those of a published release
# never change: installed apps have their hashes.
draft=$(gh release view "$TAG" --json isDraft --jq .isDraft 2> /dev/null || true)
if [ "$draft" = false ]; then
  echo "::error::$TAG is already published: raise the version."
  exit 1
elif [ "$draft" = true ]; then
  gh release upload "$TAG" dist/* --clobber
else
  gh release create "$TAG" dist/* --draft --target "$GITHUB_SHA" \
    --title "BeastTalk $VERSION" --notes-file notes.md
fi
