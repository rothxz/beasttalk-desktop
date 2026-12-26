#!/usr/bin/env bash
# Prints a release's notes: the app's commits since the last published
# release. A start to edit: it lists every commit, the phone apps' too.
# Reads TAG, SOURCE, SOURCE_TOKEN (the app) and GH_TOKEN (here).
set -euo pipefail

source_api() {
  GH_TOKEN="$SOURCE_TOKEN" gh api "repos/$SOURCE/$1" "${@:2}"
}

previous=$(gh release list --exclude-drafts --exclude-pre-releases --limit 1 --json tagName --jq '.[].tagName')
# A commit's first line, newest first; not merges.
if [ -n "$previous" ]; then
  subjects=$(source_api "compare/$previous...$TAG" --jq '[.commits[] | select(.parents | length < 2)] | reverse[] | .commit.message | split("\n")[0]')
else
  subjects=$(source_api "commits?sha=$TAG&per_page=30" --jq '.[] | select(.parents | length < 2) | .commit.message | split("\n")[0]')
fi

echo "## What's new"
echo
# "feat(macos): add a tray icon" → "Add a tray icon", without CI and chores.
printf '%s\n' "$subjects" |
  { grep -vE '^$|^(chore|ci|docs|test|style|refactor|build)(\([^)]*\))?!?:' || true; } |
  sed -E 's/^[a-z]+(\([^)]*\))?!?: *//' |
  awk '{ print "- " toupper(substr($0, 1, 1)) substr($0, 2) }'
