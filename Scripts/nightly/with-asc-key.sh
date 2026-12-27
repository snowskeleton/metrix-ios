#!/bin/bash
# with-asc-key.sh <command...>: run a command with the App Store Connect Admin
# key in its environment (ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_FILE), and
# ASC_KEY_READY=1. nightly.sh and upload.sh run themselves through it.
#
# The account's key is shared with Snowdoku, so this reads the same
# ~/.config/snowdoku/asc.env: the two IDs and ASC_KEY_SECRET, the key's name in
# Bitwarden Secrets Manager. None of it belongs in this public repo. xcodebuild
# needs the key as a file, so it goes in a temporary one only this user can
# read, deleted when the command ends.
#
# Exits 3 if it can't get the key, otherwise with the command's status.
set -uo pipefail
(( $# )) || { echo "usage: with-asc-key.sh <command...>" >&2; exit 2; }

set -a; source "$HOME/.config/snowdoku/asc.env" || exit 3; set +a
[[ -n "${ASC_KEY_ID:-}" && -n "${ASC_ISSUER_ID:-}" && -n "${ASC_KEY_SECRET:-}" ]] \
  || { echo "asc.env needs ASC_KEY_ID, ASC_ISSUER_ID and ASC_KEY_SECRET" >&2; exit 3; }

dir=$(mktemp -d "${TMPDIR:-/tmp}/metrix-asc.XXXXXX") || exit 3 # mktemp makes it mode 700
trap 'rm -rf "$dir"' EXIT
trap 'exit 143' TERM; trap 'exit 130' INT; trap 'exit 129' HUP
ASC_KEY_FILE="$dir/AuthKey.p8"
for try in 1 2 3; do
  (umask 077; "$HOME/.local/bin/bws-get" "$ASC_KEY_SECRET" > "$ASC_KEY_FILE") && [[ -s "$ASC_KEY_FILE" ]] && break
  [[ $try == 3 ]] && { echo "can't get $ASC_KEY_SECRET from Bitwarden" >&2; exit 3; }
  sleep 20
done
export ASC_KEY_FILE ASC_KEY_READY=1
"$@"
