#!/bin/bash
# launch.sh: what launchd runs at 4:00 (net.snowskeleton.metrix-nightly), an
# hour after Snowdoku's nightly. install.sh copies it to ~/.metrix-nightly/. It
# updates the clone in ~/.metrix-nightly/repo to origin/dev and runs that
# commit's Scripts/nightly/nightly.sh, so script changes on dev apply the next
# night. Logs to ~/Library/Logs/metrix-nightly/nightly.log.
#   launch.sh --dry-run   check fetch, push auth, gh and the key; build nothing
set -uo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
home="$HOME/.metrix-nightly"
repo="$home/repo"
logs="$HOME/Library/Logs/metrix-nightly"
mkdir -p "$logs"
exec >>"$logs/nightly.log" 2>&1
status() { echo "$(date '+%F %T') $*" > "$logs/status"; echo "$(date '+%F %T') status: $*"; }

echo; echo "==== $(date '+%F %T') nightly (pid $$) ===="
# A lock whose process is gone (the Mac restarted mid-run) doesn't count.
if [[ -d "$home/lock" ]] && ! kill -0 "$(cat "$home/lock/pid" 2>/dev/null)" 2>/dev/null; then
  echo "clearing a lock left behind"; rm -rf "$home/lock"
fi
if ! mkdir "$home/lock" 2>/dev/null; then
  echo "another nightly is running ($home/lock); not starting"; exit 0
fi
echo $$ > "$home/lock/pid"
trap 'rm -rf "$home/lock"' EXIT

# The network can lag after a wake; retry for half an hour.
for try in 1 2 3 4 5 6 7; do
  if [[ -d "$repo/.git" ]]; then
    git -C "$repo" fetch --quiet --force --prune --tags origin && break
  else
    git clone --quiet https://github.com/snowskeleton/metrix-ios.git "$repo" && break
  fi
  [[ $try == 7 ]] && { status "error: can't fetch from GitHub"; exit 1; }
  echo "fetch failed (try $try), retrying in 5 min"; sleep 300
done

git -C "$repo" checkout --quiet --force --detach origin/dev && git -C "$repo" clean -qfdx \
  || { status "error: can't check out origin/dev"; exit 1; }

if [[ "${1:-}" == --dry-run ]]; then
  gh auth status > /dev/null && git -C "$repo" log --oneline -1 \
    && git -C "$repo" push --dry-run origin HEAD:refs/heads/dev \
    && "$repo/Scripts/nightly/with-asc-key.sh" true && echo "dry run ok" || echo "dry run FAILED"
  exit
fi

status "started $(git -C "$repo" log --oneline -1)"
"$repo/Scripts/nightly/nightly.sh"
