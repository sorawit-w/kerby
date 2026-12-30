#!/bin/bash
# Move .kerby/memory.log into one file per entry under .kerby/memory/<YYYY-MM>/.
#
#   migrate-log.sh           report what would happen; change nothing
#   migrate-log.sh --apply   do it: write the files, prove them, delete the log
#   migrate-log.sh --check   only the first checks, silent when they pass; for migrate-offer.sh
#
# Run it from the directory that holds .kerby/. It never commits.
#
# THE GUARANTEE. The log is cut at byte offsets and each piece is copied unchanged, so
# the new files joined in the old order are the old log. That is checked with `cmp`
# before the log is deleted; a mismatch removes the new files and keeps the log.
#
# WHERE AN ENTRY STARTS — four shapes, all seen in logs that people and agents wrote:
#   [2026-08-01T10:00:00Z]      a line that opens with a bracketed date
#   ## 2026-08-01 — title       a heading or a bare date, after a blank line only
#   2026-08-01 title
#   Task: ...                   when the entry above already has its Task line
# Anything above the first one is kept as a piece of its own. A wrong cut would put one
# entry in two files; it cannot lose text.
#
# WHAT IT CANNOT SEE: a branch that was not fetched, and uncommitted text in another
# worktree. The report says to fetch first.
#
# Exit: 0 done or reported, 1 stopped with nothing changed, 2 wrong usage.

set -u
export LC_ALL=C          # awk must count bytes, and names must sort the same everywhere
LOG=.kerby/memory.log
DIR=.kerby/memory

CHECK=""; APPLY=""
case "${1:-}" in
  "") ;;
  --check) CHECK=1 ;;
  --apply) APPLY=1 ;;
  *) echo "usage: migrate-log.sh [--apply]" >&2; exit 2 ;;
esac
stop() { echo "STOPPED: $1" >&2; echo "Nothing was changed." >&2; exit 1; }

TMP=$(mktemp -d) || stop "could not create a temporary directory."
: > "$TMP/created"; : > "$TMP/dirs"
DONE=""
finish() { # any exit before the log is deleted takes the new files away again
  if [[ -z "$DONE" ]]; then
    while IFS= read -r f; do rm -f "$f"; done < "$TMP/created"
    sort -r "$TMP/dirs" | while IFS= read -r d; do rmdir "$d" 2>/dev/null; done
  fi
  rm -rf "$TMP"
}
trap finish EXIT
trap 'exit 1' HUP INT TERM

# --- one parser, two outputs --------------------------------------------------------
# mode=plan: "<line> TAB <byte offset> TAB <UTC stamp or -> TAB <slug>" per entry
# mode=text: the entry on one line, blank lines at its end removed, for comparing logs
entries() { # $1 = mode; the log on stdin
  awk -v mode="$1" '
    function days(y, m, d,  e, a, b) {      # a day number; only differences matter
      if (m <= 2) y--
      e = int(y / 400); a = y - e * 400
      b = int((153 * (m + (m > 2 ? -3 : 9)) + 2) / 5) + d - 1
      return e * 146097 + a * 365 + int(a / 4) - int(a / 100) + b
    }
    function stamp_of_days(z,  e, a, y, b, p, m) {
      e = int(z / 146097); z -= e * 146097
      a = int((z - int(z / 1460) + int(z / 36524) - int(z / 146096)) / 365)
      b = z - (365 * a + int(a / 4) - int(a / 100)); p = int((5 * b + 2) / 153)
      m = p + (p < 10 ? 3 : -9); y = a + e * 400 + (m <= 2)
      return sprintf("%04d-%02d-%02d", y, m, b - int((153 * p + 2) / 5) + 1)
    }
    # Sets STAMP ("-" when the date is not a real one) and TITLE (the text after it).
    function read_date(s,  y, mo, d, h, mi, off, sign, t) {
      sub(/^(\[|## )/, "", s)
      y = substr(s, 1, 4) + 0; mo = substr(s, 6, 2) + 0; d = substr(s, 9, 2) + 0
      s = substr(s, 11); h = mi = off = 0
      if (s ~ /^[T ][0-9][0-9]:[0-9][0-9]/) {
        h = substr(s, 2, 2) + 0; mi = substr(s, 5, 2) + 0; s = substr(s, 7)
        sub(/^:[0-9][0-9](\.[0-9]+)?/, "", s)
        if (s ~ /^ ?[+-][0-9][0-9]:?[0-9][0-9]/) {
          sub(/^ /, "", s); sign = substr(s, 1, 1) == "-" ? -1 : 1
          t = substr(s, 2, 5); sub(/:/, "", t); s = substr(s, substr(s, 4, 1) == ":" ? 7 : 6)
          off = sign * (substr(t, 1, 2) * 60 + substr(t, 3, 2))
        } else sub(/^ ?Z/, "", s)
      }
      TITLE = s
      if (mo < 1 || mo > 12 || d < 1 || d > 31 || h > 23 || mi > 59) { STAMP = "-"; return }
      t = days(y, mo, d) * 1440 + h * 60 + mi - off
      d = int(t / 1440); t -= d * 1440
      STAMP = sprintf("%sT%02d%02dZ", stamp_of_days(d), int(t / 60), t % 60)
    }
    function slug(s) {
      s = tolower(s); gsub(/[^a-z0-9]+/, "-", s); sub(/^-/, "", s)
      if (length(s) > 50) { s = substr(s, 1, 51); sub(/-[^-]*$/, "", s); s = substr(s, 1, 50) }
      sub(/-$/, "", s)
      return s == "" ? "entry" : s
    }
    function flush() {
      if (!any) return
      if (mode == "text") { sub(/[\037 \t]+$/, "", text); print text }
      else print line "\t" at "\t" stamp "\t" slug(task != "" ? task : (title ~ /[A-Za-z0-9]/ ? title : first))
    }
    function open_entry(s) {
      # Blank lines above the first entry are no piece of their own; they go with it.
      if (any) { flush(); at = off } else at = 0
      line = NR; stamp = "-"; title = task = first = text = ""; any = 0; dated = has_task = 0
    }
    BEGIN { blank = 1; at = 0; line = 1; stamp = "-" }
    {
      raw = $0; sub(/\r$/, "", raw)
      if (raw ~ /^\[[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9][^\]]*\]/ ||
          (blank && raw ~ /^(## )?[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]([^0-9]|$)/)) {
        open_entry(); started = dated = 1
        read_date(raw); stamp = STAMP; title = TITLE
      } else if (raw ~ /^Task:/ && (has_task || !started)) { open_entry(); started = 1 }
      if (raw ~ /^Task:/ && !has_task) { has_task = 1; task = substr(raw, 6) }
      blank = raw ~ /^[ \t]*$/
      if (!blank) { any = 1; if (first == "" && !dated) first = raw }
      text = text raw "\037"
      off += length($0) + 1
    }
    END { flush() }'
}

# --- what must be true before anything is touched -----------------------------------
git rev-parse --verify -q HEAD >/dev/null 2>&1 || stop "this is not a git repository with a commit."
[[ -L .kerby || -L "$LOG" ]] && stop "$LOG is a symbolic link, or .kerby is."
[[ -f "$LOG" ]] || stop "No $LOG here. Run this from the directory that holds .kerby/."
# `kerby load` writes this file. While it is untracked it is local to this machine and says
# nothing about the log; a tracked one that changed, or whose deletion is staged,
# still counts.
LOCK=.kerby/rulebooks.lock
SKIP=()
git ls-files --error-unmatch "$LOCK" >/dev/null 2>&1 || git cat-file -e "HEAD:./$LOCK" 2>/dev/null || SKIP=(":(exclude)$LOCK")
dirty=$(git status --porcelain --untracked-files=all -- :/ ${SKIP[@]+"${SKIP[@]}"}) || stop "git status failed."
[[ -z "$dirty" ]] || stop "the working tree is not clean. Commit or remove these first:
$(printf '%s\n' "$dirty" | sed -n '1,10p')"
marker=$(grep -nE '^(<<<<<<<|>>>>>>>)( |$)' "$LOG" | sed -n '1s/:.*//p')
[[ -z "$marker" ]] || stop "$LOG has a conflict marker at line $marker. Resolve it first, and keep every entry."
[[ -L "$DIR" ]] && stop "$DIR is a symbolic link."
[[ -z "$CHECK" ]] || exit 0

TRACKED=""; git ls-files --error-unmatch "$LOG" >/dev/null 2>&1 && TRACKED=1

entries plan < "$LOG" > "$TMP/plan"
[[ -s "$TMP/plan" ]] || stop "$LOG has no entries."

# --- a date for every entry, then a name nobody else has ----------------------------
git_stamp() { # $1 = line; the date git gives that line, in UTC
  local sha
  sha=$(git blame --porcelain -L "$1,$1" HEAD -- "$LOG" 2>/dev/null | sed -n '1s/ .*//p')
  [[ -n "$sha" ]] && TZ=UTC0 git -c log.showSignature=false log -1 --format=%ad --date=format-local:%Y-%m-%dT%H%MZ "$sha"
}
while IFS=$'\t' read -r line at stamp slug; do
  src=log
  [[ "$stamp" == - && -n "$TRACKED" ]] && { stamp=$(git_stamp "$line"); src="date from git"; [[ -n "$stamp" ]] || stamp=-; }
  printf '%s\t%s\t%s\t%s\t%s\n' "$line" "$at" "$stamp" "$slug" "$src"
done < "$TMP/plan" > "$TMP/dated"
awk -F'\t' -v dir="$DIR" -v now="$(date -u +%Y-%m-%dT%H%MZ)" '
  { line[NR] = $1; at[NR] = $2; stamp[NR] = $3; slug[NR] = $4; src[NR] = $5; if ($3 != "-" && next_dated == "") next_dated = $3 }
  END {
    last = next_dated == "" ? now : next_dated
    for (i = 1; i <= NR; i++) {
      if (stamp[i] == "-") { stamp[i] = last; src[i] = "date from the entry beside it" }
      last = stamp[i]
      name = base = stamp[i] "-" slug[i]
      for (n = 2; name in used; n++) name = base "-" n
      used[name] = 1
      # line, offset, length ("-" = to the end), path, where the date came from, repeated?
      print line[i] "\t" at[i] "\t" (i < NR ? at[i + 1] - at[i] : "-") "\t" dir "/" substr(name, 1, 7) "/" name ".md\t" src[i] "\t" (name == base ? "" : "repeated")
    }
  }' "$TMP/dated" > "$TMP/files"
COUNT=$(wc -l < "$TMP/files" | tr -d ' ')

while IFS=$'\t' read -r line at len path src; do
  [[ -L "${path%/*}" ]] && stop "${path%/*} is a symbolic link."
  [[ -e "$path" || -L "$path" ]] && stop "$path already exists."
done < "$TMP/files"

# An ignore rule can name one month or one file, so ask about every planned path. A
# tracked log whose replacement git ignores would vanish from the next commit.
IGNORED=$(cut -f4 "$TMP/files" | git check-ignore --stdin | wc -l | tr -d ' ')
[[ -n "$TRACKED" && "$IGNORED" -gt 0 ]] && stop "git tracks $LOG but would ignore $IGNORED of the new files. Change the rule first:
$(cut -f4 "$TMP/files" | git check-ignore -v --stdin | sed -n '1,3p')"

# --- entries that live only on another branch ---------------------------------------
# Records are compared, not commits: a squash merge leaves the branch's commits behind
# but brings its entries over, and that branch is not a reason to stop.
entries text < "$LOG" | sort -u > "$TMP/here"
HERE=$(git rev-parse -q --verify "HEAD:./$LOG")
: > "$TMP/branches"; : > "$TMP/extra"
while read -r ref sym; do
  [[ -z "$sym" ]] || continue
  echo "${ref#refs/*/}" >> "$TMP/branches"
  blob=$(git rev-parse -q --verify "$ref:./$LOG") || continue
  [[ "$blob" == "$HERE" ]] && continue
  extra=$(git cat-file blob "$blob" | entries text | sort -u | comm -13 "$TMP/here" - | wc -l | tr -d ' ')
  [[ "$extra" -eq 0 ]] || echo "  ${ref#refs/*/} ($extra)" >> "$TMP/extra"
done < <(git for-each-ref --format='%(refname) %(symref)' refs/heads refs/remotes)
[[ -s "$TMP/extra" ]] && stop "these branches have entries that HEAD does not have (number of entries):
$(cat "$TMP/extra")
Merge each one first, or delete it if nobody needs it."

# --- the report ---------------------------------------------------------------------
echo "Entries: $COUNT"
echo "Without a timestamp: $(awk -F'\t' '$5 != "log"' "$TMP/files" | wc -l | tr -d ' ')"
awk -F'\t' '$5 != "log" { print "  line " $1 " -> " $4 " (" $5 ")" }' "$TMP/files"
echo "Repeated names: $(awk -F'\t' '$6 != ""' "$TMP/files" | wc -l | tr -d ' ')"
awk -F'\t' '$6 != "" { print "  line " $1 " -> " $4 }' "$TMP/files"
echo "Branches checked: $(wc -l < "$TMP/branches" | tr -d ' ')"
sed -n '1,40s/^/  /p' "$TMP/branches"
[[ $(wc -l < "$TMP/branches") -gt 40 ]] && echo "  ... and more; 'git branch -a' lists them all"
echo "Only fetched branches can be checked. Remotes to fetch first: $(git remote | tr '\n' ' ')"
[[ -z "$TRACKED" && "$IGNORED" -lt "$COUNT" ]] && echo "WARNING: $LOG is not tracked by git, but git will see the new files. Once committed, everyone who can read this repository can read them. To keep them on this machine, first add $(git rev-parse --show-prefix)$DIR/ to $(git rev-parse --git-path info/exclude); a change to .gitignore would leave the working tree not clean."
if [[ -z "$APPLY" ]]; then
  echo "Nothing was changed. Run again with --apply to migrate."
  exit 0
fi

# --- write, prove, delete -----------------------------------------------------------
make_dir() { [[ -d "$1" ]] || { mkdir "$1" && echo "$1" >> "$TMP/dirs"; }; }
make_dir "$DIR" || stop "could not create $DIR."
while IFS=$'\t' read -r line at len path src; do
  make_dir "${path%/*}" || stop "could not create ${path%/*}."
  echo "$path" >> "$TMP/created"
  if [[ "$len" == - ]]; then tail -c "+$((at + 1))" "$LOG" > "$path"
  else tail -c "+$((at + 1))" "$LOG" | head -c "$len" > "$path"; fi
done < "$TMP/files"
while IFS= read -r f; do cat "$f" || echo "unreadable"; done < "$TMP/created" | cmp -s - "$LOG" \
  || stop "the new files joined together differ from $LOG. The new files were removed and the log was kept."

rm "$LOG" || stop "could not delete $LOG."
DONE=1
echo "Created $COUNT files. Joined in the old order they equal the old log byte for byte, so $LOG was deleted."

# --- the setting that names the log -------------------------------------------------
CTX=agent-context.yaml
if [[ -f "$CTX" && ! -L "$CTX" ]] && awk '
    /^[ \t]*memoryPolicy:[ \t]*(#.*)?\r?$/ { match($0, /^[ \t]*/); depth = RLENGTH; inside = 1; print; next }
    inside && /[^ \t\r]/ && !/^[ \t]*#/ { match($0, /^[ \t]*/); if (RLENGTH <= depth) inside = 0 }
    inside && /^[ \t]*maxEntries:/ { next }
    inside && /^[ \t]*logTo:/ { sub(/logTo:[ \t]*["\047]?[^ \t"\047#]*memory\.log["\047]?/, "logTo: .kerby/memory/") }
    { print }' "$CTX" > "$TMP/ctx" && ! cmp -s "$TMP/ctx" "$CTX"; then
  cat "$TMP/ctx" > "$CTX" && echo "Updated memoryPolicy in $CTX."
fi
[[ -f "$CTX" ]] && grep -q 'memory\.log' "$CTX" && echo "NOTE: $CTX still names memory.log. Edit it by hand."
echo "Nothing is committed."
