#!/usr/bin/env bash
# Puts the files of the newest complete Build run in dist/, and checks they
# are the app at its release tag. Used by draft.yml.
# Reads SOURCE, SOURCE_TOKEN (the app) and GH_TOKEN (here).
set -euo pipefail

fail() {
  echo "::error::$1"
  exit 1
}

source_api() {
  GH_TOKEN="$SOURCE_TOKEN" gh api "repos/$SOURCE/$1" "${@:2}"
}

artifacts=(BeastTalk-macOS-arm64 BeastTalk-macOS-x86_64 BeastTalk-Windows-x64)

run=""
for id in $(gh run list --workflow release.yml --status success --limit 10 --json databaseId --jq '.[].databaseId'); do
  kept=$(gh api "repos/$GITHUB_REPOSITORY/actions/runs/$id/artifacts" --jq '.artifacts[] | select(.expired | not) | .name')
  complete=true
  for name in "${artifacts[@]}"; do
    grep -qx -- "$name" <<< "$kept" || complete=false
  done
  if [ "$complete" = true ]; then
    run=$id
    break
  fi
done
[ -n "$run" ] || fail "No successful Build run still has the files of every platform. Run Build first."

mkdir -p dist
for name in "${artifacts[@]}"; do
  gh run download "$run" --name "$name" --dir dist
done

version=$(basename dist/BeastTalk-*-arm64.zip | sed -E 's/^BeastTalk-(.+)-arm64\.zip$/\1/')
for file in arm64.dmg arm64.zip x86_64.dmg x86_64.zip x64-setup.exe; do
  [ -f "dist/BeastTalk-$version-$file" ] || fail "The run has no BeastTalk-$version-$file."
done

# The build must be of the tag's code: made after its commit, with its build
# number.
tag="beasttalk-v$version"
committed=$(source_api "commits/$tag" --jq .commit.committer.date) || fail "The app has no tag $tag."
started=$(gh api "repos/$GITHUB_REPOSITORY/actions/runs/$run" --jq .created_at)
[ "$(date -d "$started" +%s)" -ge "$(date -d "$committed" +%s)" ] ||
  fail "The newest build is older than $tag. Run Build again."
expected=$(source_api "contents/package.json?ref=$tag" --jq .content | base64 --decode | jq -r '"\(.version) \(.buildNumber)"')
for arch in arm64 x86_64; do
  built=$(unzip -p "dist/BeastTalk-$version-$arch.zip" BeastTalk.app/Contents/Info.plist |
    python3 -c 'import plistlib, sys; p = plistlib.loads(sys.stdin.buffer.read()); print(p["CFBundleShortVersionString"], p["CFBundleVersion"])')
  [ "$built" = "$expected" ] || fail "The $arch app is $built, but $tag is $expected."
done

{
  echo "TAG=$tag"
  echo "VERSION=$version"
} >> "$GITHUB_ENV"
echo "$tag, from run $run."
