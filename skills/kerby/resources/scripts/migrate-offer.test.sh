#!/bin/bash
# Self-test for migrate-offer.sh — decides whether `load` may offer `kerby migrate-log`,
# and remembers a "no" per project, on this machine only.
#
# Run from anywhere: bash migrate-offer.test.sh
# Exit 0 = all assertions pass; non-zero = a failure.

set -u
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
OFFER="$SCRIPT_DIR/migrate-offer.sh"
FAILS=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
unset CI
export HOME="$TMP/home"; mkdir "$HOME"
SAVED="$HOME/.claude/kerby/migrate-log-declined"

old() { mkdir -p "$1/.kerby"; printf '[2026-08-01T10:00:00Z]\nTask: x\n' > "$1/.kerby/memory.log"; }
repo() { old "$1"; git -C "$1" init -q -b main; git -C "$1" add -A; git -C "$1" commit -qm init; }
# $1 = the case, $2 = folder, $3 = wanted first word; more args go to the script
says() {
  local what=$1 dir=$2 want=$3 out rc; shift 3
  out=$(cd "$dir" && bash "$OFFER" "$@" 2>"$TMP/err"); rc=$?
  [[ $rc -eq 0 && "${out%% *}" == "$want" && ! -s "$TMP/err" ]] && pass "$what → $want" \
    || fail "$what: wanted '$want', got rc=$rc '$out' stderr '$(cat "$TMP/err")'"
}

# 1. When to ask. The files decide, every time; asking saves nothing.
repo "$TMP/a";                                     says "only memory.log" "$TMP/a" ask
[[ ! -e "$HOME/.claude" ]] && pass "asking saves nothing" || fail "a check wrote $(find "$HOME" -type f)"
mkdir -p "$TMP/a/.kerby/memory/2026-08";           says "an empty folder beside it" "$TMP/a" ask
touch "$TMP/a/.kerby/memory/2026-08/Notes.md";     says "a folder with no valid entry" "$TMP/a" ask
repo "$TMP/both"; mkdir -p "$TMP/both/.kerby/memory/2026-08"; echo x > "$TMP/both/.kerby/memory/2026-08/2026-08-02T1000Z-new.md"
says "both layouts present" "$TMP/both" skip
rm "$TMP/both/.kerby/memory.log";                  says "already migrated" "$TMP/both" skip
mkdir -p "$TMP/none";                              says "no log at all" "$TMP/none" skip
mkdir -p "$TMP/empty/.kerby"; : > "$TMP/empty/.kerby/memory.log"; says "an empty memory.log" "$TMP/empty" skip
mkdir -p "$TMP/link/.kerby"; ln -s "$TMP/a/.kerby/memory.log" "$TMP/link/.kerby/memory.log"; says "a linked memory.log" "$TMP/link" skip
out=$(cd "$TMP/a" && CI=true bash "$OFFER"); [[ "$out" == skip* ]] && pass "CI → skip" || fail "CI: $out"

# 2. A saved "no": this project, every worktree of the clone, and nothing else.
repo "$TMP/b"
says "saving a no" "$TMP/a" saved --decline
says "after a no" "$TMP/a" skip
says "another project after that no" "$TMP/b" ask
git -C "$TMP/a" worktree add -q "$TMP/a-tree" -b other; says "a second worktree of the same clone" "$TMP/a-tree" skip
git clone -q "$TMP/a" "$TMP/a-clone";              says "a second clone" "$TMP/a-clone" ask
old "$TMP/a/pkg/app";                              says "a second .kerby/ in a subfolder of that clone" "$TMP/a/pkg/app" ask
says "saving the same no again" "$TMP/a" saved --decline
[[ $(wc -l < "$SAVED") -eq 1 ]] && pass "a repeated no is saved once" || fail "saved file: $(cat "$SAVED")"
git -C "$TMP/a" status --porcelain | grep -q declined && fail "the answer reached the repository" || pass "nothing is stored in the repository"

# 3. Outside git the folder itself is the key.
old "$TMP/plain dir"; says "outside git" "$TMP/plain dir" ask
says "saving a no outside git" "$TMP/plain dir" saved --decline
ln -s "$TMP/plain dir" "$TMP/alias";               says "the same folder through a link" "$TMP/alias" skip

# 4. A damaged or unreadable file means "not answered", and never stops anything.
printf '\000\377\376garbage' > "$SAVED";           says "a damaged file" "$TMP/a" ask
says "saving into a damaged file" "$TMP/a" saved --decline
says "after that" "$TMP/a" skip
chmod 000 "$SAVED"; [[ -r "$SAVED" ]] || says "an unreadable file" "$TMP/a" ask; chmod 600 "$SAVED"
rm "$SAVED"; mkdir "$SAVED";                       says "a folder in its place" "$TMP/a" ask
says "a no that cannot be saved" "$TMP/a" "not" --decline
out=$(cd "$TMP/a" && env -u HOME bash "$OFFER" 2>&1); [[ "$out" == ask* ]] && pass "no HOME → ask" || fail "no HOME: $out"

# 5. One shape for an entry name: the hook that lists entries holds the same pattern.
a=$(grep '^ENTRY_NAME=' "$OFFER"); b=$(grep '^ENTRY_NAME=' "$SCRIPT_DIR/../hooks/session-start-context.sh")
[[ -n "$a" && "$a" == "$b" ]] && pass "same entry-name pattern as session-start-context.sh" || fail "patterns differ: '$a' / '$b'"
(cd "$TMP/a" && bash "$OFFER" --nope >/dev/null 2>&1); [[ $? -eq 2 ]] && pass "an unknown option is refused" || fail "unknown option accepted"

echo "---"
if [[ "$FAILS" -eq 0 ]]; then echo "All assertions passed."; exit 0
else echo "$FAILS assertion(s) failed."; exit 1; fi
