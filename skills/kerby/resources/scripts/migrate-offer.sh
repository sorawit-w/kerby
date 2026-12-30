#!/bin/bash
# May `load` offer `kerby migrate-log` here? Run from the directory that holds .kerby/.
#
#   migrate-offer.sh            print "ask", or "skip — <reason>"; change nothing
#   migrate-offer.sh --decline  remember a "no" for this project, on this machine
#
# The files decide each time; no flag for the log format is kept anywhere. Only a "no" is
# saved: one project key per line in ~/.claude/kerby/migrate-log-declined. That file is
# data: when it is missing, damaged or unreadable, the question counts as not answered.
# It never affects `kerby migrate-log` itself. There is no offer where that command would
# stop at its first checks, outside git for example: its own --check answers that.
#
# Exit: 0, or 2 for wrong usage.

set -u
SAVED="${HOME:-/dev/null}/.claude/kerby/migrate-log-declined"

# The key is the clone, so every worktree of it shares one answer; a .kerby/ in a
# subfolder is a project of its own.
KEY=""
common=$(git rev-parse --git-common-dir 2>/dev/null) && common=$(cd "$common" 2>/dev/null && pwd -P) \
  && KEY="$common:$(git rev-parse --show-prefix 2>/dev/null)"

case "${1:-}" in
  "") ;;
  --decline)
    if [[ -z "$KEY" ]]; then echo "not saved — not a git repository"
    elif grep -aqFx -- "$KEY" "$SAVED" 2>/dev/null; then echo "saved already"
    # The leading newline ends a last line that a damaged file may have left open.
    elif { mkdir -p "${SAVED%/*}" && { [[ ! -s "$SAVED" || -z "$(tail -c 1 "$SAVED")" ]] || echo >> "$SAVED"; } \
           && printf '%s\n' "$KEY" >> "$SAVED"; } 2>/dev/null; then echo "saved in $SAVED"
    else echo "not saved — could not write $SAVED"; fi
    exit 0 ;;
  *) echo "usage: migrate-offer.sh [--decline]" >&2; exit 2 ;;
esac

[[ -z "${CI:-}" ]] || { echo "skip — CI, nobody can answer"; exit 0; }
[[ -s .kerby/memory.log ]] || { echo "skip — no .kerby/memory.log"; exit 0; }
ENTRY_NAME='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{4}Z-[a-z0-9]+(-[a-z0-9]+)*\.md$'
# Links do not count, as in the hook that lists the entries.
for f in .kerby/memory/[0-9][0-9][0-9][0-9]-[0-9][0-9]/*.md; do
  [[ -f "$f" && ! -L "$f" && ! -L "${f%/*}" && "${f##*/}" =~ $ENTRY_NAME ]] && { echo "skip — .kerby/memory/ already holds entries"; exit 0; }
done
grep -aqFx -- "$KEY" "$SAVED" 2>/dev/null && { echo "skip — the answer was no"; exit 0; }
why=$(bash "$(dirname "${BASH_SOURCE[0]}")/migrate-log.sh" --check 2>&1) || { echo "skip — ${why%%$'\n'*}"; exit 0; }
echo ask
