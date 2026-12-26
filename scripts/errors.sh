#!/usr/bin/env bash
# After a failed step: the error messages in the steps' logs, without the
# source code that compilers quote around them ("12 | let x = …"). The whole
# logs are in the run's debug artifact, encrypted.
# Reads RUNNER_TEMP, or the folder given.
set -euo pipefail

logs=${1:-$RUNNER_TEMP/logs}
found=false
for log in "$logs"/*.log; do
  [ -f "$log" ] || continue
  errors=$(
    # Colours off, then lines like "src/a.ts(3,1): error TS1005: …",
    # "a.swift:3:1: error: …", "LINK : fatal error LNK1181: …", "error: …".
    sed -E $'s/\x1b\\[[0-9;]*[A-Za-z]//g; s/\r$//' "$log" |
      grep -aE '^[^|[:space:]][^|]*$|^ *status: (Invalid|Rejected)' |
      grep -aE '(^|[:)] ?)(fatal )?[Ee]rror( [A-Z]+[0-9]+)?: |^[A-Za-z][A-Za-z ]* failed|[Cc]ould not resolve|status: ' |
      cut -c1-300 | awk '!seen[$0]++' | head -n 40 || true
  )
  [ -n "$errors" ] || continue
  found=true
  echo "--- $(basename "$log")"
  echo "$errors"
done
[ "$found" = true ] || echo "The logs have no error messages this script knows."
echo "The whole logs are in this run's debug artifact, if DEBUG_PASSWORD is set."
