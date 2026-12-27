#!/bin/bash
# tests.sh [--post]: run the logic tests (MetrixTests) on this Mac.
#
#   --post   report the result on GitHub as the commit status "Logic tests" for
#            HEAD, which a PR into dev needs before it can merge. Needs a clean
#            tree, pushed to GitHub.
#
# On nugget it uses the whole machine; anywhere else it stays within the
# daytime limits from CLAUDE.md. METRIX_DD moves DerivedData and METRIX_DEST
# picks another simulator.
set -euo pipefail

post=false
case "${1:-}" in
  "") ;;
  --post) post=true ;;
  *) sed -n '2,10s/^# \{0,1\}//p' "$0"; exit 2 ;;
esac

cd "$(git rev-parse --show-toplevel)"
sha=$(git rev-parse HEAD)
host=$(hostname -s)
gentle=() jobs=()
[[ "$host" == nugget ]] || { gentle=(nice -n 15 taskpolicy -b); jobs=(-jobs 4); }

status() { # status <state> <description>
  $post || return 0
  gh api -X POST "repos/snowskeleton/metrix-ios/statuses/$sha" -f state="$1" -f context="Logic tests" -f description="$2" > /dev/null
}

if $post; then
  [[ -z "$(git status --porcelain)" ]] || { echo "--post needs a clean tree (untracked files too): the result must be for exactly $sha." >&2; exit 2; }
  git fetch -q origin
  [[ -n "$(git branch -r --contains "$sha")" ]] || { echo "--post needs $sha pushed to GitHub first." >&2; exit 2; }
fi

trap 'code=$?; (( code == 0 )) || status failure "Failed on $host"; exit $code' EXIT
status pending "Running on $host"
${gentle[@]+"${gentle[@]}"} xcodebuild test -project Metrix.xcodeproj -scheme Metrix \
  -destination "${METRIX_DEST:-platform=iOS Simulator,name=iPhone 18 Pro}" \
  -derivedDataPath "${METRIX_DD:-.build/xcode}" \
  -only-testing:MetrixTests -parallel-testing-enabled NO -quiet ${jobs[@]+"${jobs[@]}"}
status success "Passed on $host"
echo "Logic tests passed."
