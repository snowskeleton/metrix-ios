#!/bin/bash
# testflight.sh <build number> <notes file>: after an upload, wait for App Store
# Connect to process the build, then set its "What to Test" (en-US). The
# "Internal" group gets every build automatically. Uses asc.sh (same
# environment variables).
set -euo pipefail

BUILD="${1:?usage: testflight.sh <build number> <notes file>}"
NOTES="${2:?usage: testflight.sh <build number> <notes file>}"
APP_ID=6851927681 # Metrix
here="$(dirname "$0")"

# Processing usually takes a minute or two; give up after 30 minutes.
for _ in $(seq 1 60); do
  out=$("$here/asc.sh" GET "/v1/builds?filter[app]=$APP_ID&filter[version]=$BUILD&fields[builds]=processingState") || out=""
  if [[ "$(tail -n1 <<<"$out")" == 200 ]]; then
    read -r state id < <(sed '$d' <<<"$out" | python3 -I -c '
import sys, json
d = json.load(sys.stdin)["data"]
print(d[0]["attributes"]["processingState"], d[0]["id"]) if d else print("MISSING -")')
    echo "build $BUILD: $state"
    case "$state" in
      VALID)
        # Right after a build turns VALID, its other endpoints can still say it
        # doesn't exist, so try for a while.
        for _ in 1 2 3 4 5 6 7 8 9 10; do
          "$here/whats-new.sh" "$id" "$NOTES" && exit 0
          sleep 30
        done
        exit 1 ;;
      FAILED|INVALID) echo "App Store Connect rejected build $BUILD ($state)" >&2; exit 1 ;;
    esac
  else
    echo "lookup failed, retrying"
  fi
  sleep 30
done
echo "build $BUILD still not processed after 30 minutes" >&2
exit 1
