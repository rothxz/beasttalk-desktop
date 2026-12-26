#!/usr/bin/env bash
# First job of release.yml: which commit of the app to build, its version, and
# whether this is a release. One commit for all jobs: a branch may move on
# while they run.
# Reads REF, PLATFORMS, SOURCE, SOURCE_TOKEN (the app) and GH_TOKEN (here).
set -euo pipefail

fail() {
  echo "::error::$1"
  exit 1
}

[ -n "${SOURCE_TOKEN:-}" ] || fail "The secret SOURCE_TOKEN is missing from the release environment."
[[ "$REF" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ ]] || fail "The ref isn't a branch, tag or commit."

source_api() {
  GH_TOKEN="$SOURCE_TOKEN" gh api "repos/$SOURCE/$1" "${@:2}"
}

commit=$(source_api "commits/$REF" --jq .sha 2> /dev/null) ||
  fail "$REF isn't in the app's repository, or SOURCE_TOKEN has expired or can't read it."
version=$(source_api "contents/package.json?ref=$commit" --jq .content | base64 --decode | jq -r .version)

release=false
if [[ "$REF" == beasttalk-v* ]]; then
  release=true
  [ "$REF" = "beasttalk-v$version" ] || fail "The tag $REF doesn't match package.json's version $version."
  [ "$PLATFORMS" = all ] || fail "A release needs all platforms."
  # Installed apps have the hashes of a published release's files.
  if [ "$(gh release view "$REF" --json isDraft --jq .isDraft 2> /dev/null || true)" = false ]; then
    fail "$REF is already published: raise the version."
  fi
fi

{
  echo "commit=$commit"
  echo "version=$version"
  echo "release=$release"
} >> "$GITHUB_OUTPUT"
echo "Version $version, $([ "$release" = true ] && echo "a release" || echo "a test build")."
