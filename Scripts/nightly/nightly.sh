#!/bin/bash
# nightly.sh: the nightly TestFlight build of dev, all on nugget (the Mac mini).
# launch.sh (installed by install.sh, run by launchd at 4:00) updates a clone in
# ~/.metrix-nightly/repo to origin/dev and runs this from it.
#
# First, if the newest build-<N> tag isn't in App Store Connect (an upload that
# failed, or a tag pushed by hand), upload it. Then, if dev has commits since
# that tag: run the logic tests (Scripts/tests.sh), merge the note files added
# since the tag (Scripts/build_notes.py), tag the commit with the next build
# number and the notes, push the tag, and upload it (upload.sh). Writes one line
# to ~/Library/Logs/metrix-nightly/status: skipped, uploaded <tag>, or
# failed <step> (details in nightly.log next to it).
set -uo pipefail

STATUS="$HOME/Library/Logs/metrix-nightly/status"
status() { echo "$(date '+%F %T') $*" > "$STATUS"; echo "$(date '+%F %T') status: $*"; }
fail() { status "failed $*"; exit 1; }

cd "$(dirname "$0")/../.."
if [[ -z "${ASC_KEY_READY:-}" ]]; then
  # Run this again with the App Store Connect key, deleted when that run ends.
  Scripts/nightly/with-asc-key.sh Scripts/nightly/nightly.sh; code=$?
  (( code == 3 )) && fail "getting the App Store Connect key"
  exit "$code"
fi
sha=$(git rev-parse HEAD)
last=$(git tag -l 'build-*' | grep -E '^build-[0-9]+$' | sort -t- -k2 -n | tail -1)
[[ -n "$last" ]] || fail "finding the last build tag"

# Every build number App Store Connect has, one per line.
uploaded=$(
  out=$(Scripts/asc.sh GET "/v1/builds?filter[app]=6851927681&sort=-uploadedDate&limit=200&fields[builds]=version") \
    && [[ "$(tail -n1 <<<"$out")" == 200 ]] \
    && sed '$d' <<<"$out" | python3 -I -c 'import sys, json; [print(b["attributes"]["version"]) for b in json.load(sys.stdin)["data"]]'
) || fail "checking App Store Connect"

if ! grep -qx "${last#build-}" <<<"$uploaded"; then
  echo "== $last was never uploaded; uploading it first"
  git checkout --quiet --detach "$last" || fail "checkout $last"
  Scripts/nightly/upload.sh "$last" || fail "upload $last"
  git checkout --quiet --detach "$sha"
fi

if [[ -z "$(git rev-list "$last..HEAD")" ]]; then
  status "skipped: no changes on dev since $last"; exit 0
fi
# The user sometimes uploads from Xcode, so go past App Store Connect's numbers too.
highest=$(printf '%s\n' "${last#build-}" "$uploaded" | grep -E '^[0-9]+$' | sort -n | tail -1)
build=$(( highest + 1 ))
version=$(sed -nE 's/^ *MARKETING_VERSION: *"?([0-9.]+)"?.*/\1/p' project.yml | head -1)
echo "Building $build ($version) from $sha, changes since $last."

echo "== Tests"
# A simulator of its own, so another session's run can't disturb this one.
sim="Metrix Nightly"
runtime=$(xcrun simctl list runtimes available | grep -o 'com.apple.CoreSimulator.SimRuntime.iOS-[0-9-]*' | tail -1)
xcrun simctl list devices available | grep -q "^ *$sim (" \
  || xcrun simctl create "$sim" com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro "$runtime" > /dev/null \
  || fail "creating the simulator"
trap 'xcrun simctl shutdown "$sim" 2>/dev/null' EXIT
METRIX_DD="$HOME/Library/Caches/metrix-nightly/DerivedData" METRIX_DEST="platform=iOS Simulator,name=$sim" \
  Scripts/tests.sh || fail "tests (build $build, $sha)"
xcrun simctl shutdown "$sim" 2>/dev/null
git checkout --quiet --force HEAD # xcodebuild can rewrite the project file

echo "== Tag"
notes=$(mktemp)
python3 -I Scripts/build_notes.py "$last" > "$notes" || fail "notes (build $build)"
{ printf 'TestFlight build %s (%s)\n\n' "$build" "$version"; cat "$notes"; } > "$notes.tag"
cat "$notes.tag"
git tag -a "build-$build" -F "$notes.tag" || fail "tag build-$build"
git push origin "build-$build" || fail "push build-$build"

echo "== Upload"
Scripts/nightly/upload.sh "build-$build" || fail "upload build-$build"
status "uploaded build-$build ($version)"
