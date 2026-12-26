#!/usr/bin/env bash
# Packs the logs and the files given into $RUNNER_TEMP/debug.tgz.enc,
# encrypted with DEBUG_PASSWORD: anyone can download it, and it has the app's
# source. Without a password it packs nothing. To open one:
#
#   openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -in debug.tgz.enc | tar -xz
#
# (Homebrew's openssl, if the Mac's own refuses the options.)
set -euo pipefail

if [ -z "${DEBUG_PASSWORD:-}" ]; then
  echo "::notice::No DEBUG_PASSWORD: the logs and debug files of this run aren't kept."
  exit 0
fi
# It can be guessed at offline, for ever.
if [ "${#DEBUG_PASSWORD}" -lt 32 ]; then
  echo "::warning::DEBUG_PASSWORD is shorter than 32 characters, so nothing was kept. Use: openssl rand -base64 32"
  exit 0
fi

stage="$RUNNER_TEMP/debug"
rm -rf "$stage"
mkdir -p "$stage"
for path in "$RUNNER_TEMP/logs" "$@"; do
  if [ -e "$path" ]; then cp -R "$path" "$stage/$(echo "${path#"$RUNNER_TEMP/"}" | tr '/' '_' | sed 's/^\.//')"; fi
done
tar -cz -C "$stage" . |
  openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt -pass env:DEBUG_PASSWORD -out "$RUNNER_TEMP/debug.tgz.enc"
rm -rf "$stage"
