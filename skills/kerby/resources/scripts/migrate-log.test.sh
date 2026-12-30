#!/bin/bash
# Self-test for migrate-log.sh — splits .kerby/memory.log into one file per entry.
# The property that matters: no byte is lost, and every stop leaves the repository
# exactly as it was. Each case builds its own throwaway repository.
#
# Run from anywhere: bash migrate-log.test.sh
# Exit 0 = all assertions pass; non-zero = a failure.

set -u
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
MIGRATE="$SCRIPT_DIR/migrate-log.sh"
FAILS=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

N=0
repo() { N=$((N + 1)); R="$TMP/r$N"; mkdir -p "$R/.kerby"; cd "$R" || exit 1; git init -q -b main .; }
commit() { git add -A && GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -qm "$2"; }
run() { OUT=$(bash "$MIGRATE" "$@" 2>&1); RC=$?; }
names() { (cd .kerby/memory 2>/dev/null && find . -type f | sed 's|^\./||' | LC_ALL=C sort); }
state() { git status --porcelain --ignored; find .kerby -type f -exec cksum {} \; | LC_ALL=C sort; }
rec() { printf '[%s]\nTask: %s\nAction: did it\nStatus: DONE\nNotes: none\n\n' "$1" "$2"; }
# $1 = what the case is called, $2 = text the message must carry; runs --apply
stops() {
  local before; before=$(state)
  run --apply
  [[ $RC -ne 0 ]] && echo "$OUT" | grep -q -- "$2" && pass "stops: $1" || fail "did not stop on $1 (rc=$RC): $OUT"
  [[ "$(state)" == "$before" ]] && pass "stops: $1 — nothing changed" || fail "$1: the repository changed"
}

# 1. A normal log: the first run only reports; --apply writes, proves, deletes.
repo
{ rec 2026-08-01T10:00:00Z "First change"; rec 2026-09-02T11:30:00Z "Second: change (PR #5)"; } > .kerby/memory.log
printf 'ai:\n  memoryPolicy:\n    logTo: .kerby/memory.log   # where\n    maxEntries: 200\n  planThreshold: 4\nother:\n  maxEntries: 7\n' > agent-context.yaml
commit 2026-09-03T00:00:00Z init
cp .kerby/memory.log "$TMP/old"; before=$(state)
run
[[ $RC -eq 0 ]] && echo "$OUT" | grep -q '^Entries: 2$' && pass "first run reports the entry count" || fail "first run: rc=$RC $OUT"
echo "$OUT" | grep -q 'main' && pass "first run names the branch it checked" || fail "branch not named: $OUT"
[[ "$(state)" == "$before" ]] && pass "first run changes nothing" || fail "first run changed the repository"
run --apply
[[ $RC -eq 0 ]] && pass "--apply succeeds" || fail "--apply rc=$RC: $OUT"
want="2026-08/2026-08-01T1000Z-first-change.md
2026-09/2026-09-02T1130Z-second-change-pr-5.md"
[[ "$(names)" == "$want" ]] && pass "names carry the UTC time and the task" || fail "names: $(names)"
cat .kerby/memory/*/*.md | cmp -s - "$TMP/old" && pass "joined files equal the old log" || fail "joined files differ"
[[ ! -e .kerby/memory.log ]] && pass "the old log is gone" || fail "the old log is still there"
[[ "$(cat agent-context.yaml)" == "$(printf 'ai:\n  memoryPolicy:\n    logTo: .kerby/memory/   # where\n  planThreshold: 4\nother:\n  maxEntries: 7\n')" ]] \
  && pass "logTo updated, maxEntries removed, the rest untouched" || fail "agent-context.yaml: $(cat agent-context.yaml)"
[[ "$(git rev-list --count HEAD)" -eq 1 ]] && pass "nothing is committed" || fail "the script committed"

# 2. A log that is not clean. The hand-written order here is not the name order, so the
#    join is checked by the script's own proof and by counting bytes.
repo
{ printf '# Project log\nkept by hand\n\n'
  rec 2026-08-05T10:00:00Z "Later one first"
  rec 2026-08-01T10:00:00Z "Same name"
  rec 2026-08-01T10:00:00Z "Same name"
  rec 2026-08-01T10:00:00Z "same NAME!"
  printf 'Task: No timestamp here\nStatus: DONE\n\n'
  rec 2026-08-31T22:15:00-07:00 "West of UTC"
  rec 2026-08-31T01:15:00.123456+0530 "East of UTC"
  rec 2026-13-45T99:99:99Z "Impossible date"
  rec 2026-08-07T00:00:00Z "ภาษาไทย"
  printf '## 2026-02-19 — Heading style (a, b)\n- **x**: y\n2026-02-20 is not a new record here\n\n'
  printf '[2026-07-07] #10 one-line style. More text.\n\n'
  printf '2026-07-13 02:25 Bare style: text\r\nwindows line\r\n\n'
  printf '[2026-08-09T00:00:00Z]\nTask: No newline at the end\nNotes: [a](b) `x` $HOME'
} > .kerby/memory.log
commit 2026-10-11T12:13:14Z init
cp .kerby/memory.log "$TMP/old"
run
echo "$OUT" | grep -q 'line 1 ' && echo "$OUT" | grep -q '2026-10-11T1213Z-no-timestamp-here' && pass "first run lists the records without a timestamp" || fail "untimestamped records not listed: $OUT"
echo "$OUT" | grep -q 'same-name-2' && echo "$OUT" | grep -q 'same-name-3' && pass "first run lists the repeated names" || fail "repeated names not listed: $OUT"
run --apply
want="2026-02/2026-02-19T0000Z-heading-style-a-b.md
2026-07/2026-07-07T0000Z-10-one-line-style-more-text.md
2026-07/2026-07-13T0225Z-bare-style-text.md
2026-08/2026-08-01T1000Z-same-name-2.md
2026-08/2026-08-01T1000Z-same-name-3.md
2026-08/2026-08-01T1000Z-same-name.md
2026-08/2026-08-05T1000Z-later-one-first.md
2026-08/2026-08-07T0000Z-entry.md
2026-08/2026-08-09T0000Z-no-newline-at-the-end.md
2026-08/2026-08-30T1945Z-east-of-utc.md
2026-09/2026-09-01T0515Z-west-of-utc.md
2026-10/2026-10-11T1213Z-impossible-date.md
2026-10/2026-10-11T1213Z-no-timestamp-here.md
2026-10/2026-10-11T1213Z-project-log.md"
[[ $RC -eq 0 && "$(names)" == "$want" ]] && pass "an unclean log gets the expected names" || fail "rc=$RC $OUT names: $(names)"
a=$(cat .kerby/memory/*/*.md | wc -c); b=$(wc -c < "$TMP/old")
[[ "$a" -eq "$b" ]] && pass "an unclean log keeps every byte" || fail "bytes $a, wanted $b"
[[ "$(tail -c 5 .kerby/memory/2026-08/2026-08-09T0000Z-no-newline-at-the-end.md)" == '$HOME' ]] && pass "a missing final newline stays missing" || fail "the final newline changed"
[[ "$(cat .kerby/memory/2026-08/2026-08-01T1000Z-same-name-3.md)" == *"Task: same NAME!"* ]] && pass "the repeated names keep the old order" || fail "-3 is not the third record"

# 3. A log git ignores: git has no date, so the record before gives it. The new files
#    would no longer be ignored, and the report says so.
repo
printf '*.log\n' > .gitignore; commit 2026-01-01T00:00:00Z init
{ rec 2026-05-05T05:05:00Z "Dated"; printf 'Task: Undated\n\n'; } > .kerby/memory.log
run
echo "$OUT" | grep -q '2026-05-05T0505Z-undated' && pass "no Git answer → the date of the record before" || fail "fallback date: $OUT"
echo "$OUT" | grep -q 'not tracked by git' && pass "an ignored log warns that the files become visible to git" || fail "no warning for an ignored log: $OUT"
echo "$OUT" | grep -q 'add .kerby/memory/ to .git/info/exclude' && pass "the warning names a place that keeps the tree clean" || fail "warning names no exclude file: $OUT"
cp .git/info/exclude "$TMP/exclude"; echo '.kerby/memory/' >> .git/info/exclude; run
[[ $RC -eq 0 ]] && ! echo "$OUT" | grep -q 'not tracked by git' && pass "following the warning lets the next run pass without it" || fail "advice does not work: rc=$RC $OUT"
cp "$TMP/exclude" .git/info/exclude
printf '*.log\n.kerby/memory/2025-*/\n' > .gitignore; commit 2026-01-02T00:00:00Z some; rec 2025-01-01T00:00:00Z "Hidden month" >> .kerby/memory.log
run; echo "$OUT" | grep -q 'not tracked by git' && pass "the warning stays when git ignores only some of the new files" || fail "partly ignored folder: no warning: $OUT"
printf '*.log\n.kerby/memory/\n' > .gitignore; commit 2026-01-03T00:00:00Z all; run
echo "$OUT" | grep -q 'not tracked by git' && fail "warned although git ignores every new file" || pass "no warning when git ignores every new file"
run --apply; [[ $RC -eq 0 && -f .kerby/memory/2026-05/2026-05-05T0505Z-undated.md ]] && pass "an ignored log migrates" || fail "ignored log: rc=$RC $OUT"
repo; printf '*.log\n' > .gitignore; commit 2026-01-01T00:00:00Z init
{ printf 'Task: Undated first\n\n'; rec 2026-05-05T05:05:00Z "Dated"; } > .kerby/memory.log
run; echo "$OUT" | grep -q '2026-05-05T0505Z-undated-first' && pass "no record before → the next dated record" || fail "leading undated: $OUT"
# An exclude pattern with a slash is read from the repository root, so the advice must
# carry the folder that holds .kerby/. Following it word for word is the test.
repo; printf '*.log\n' > .gitignore; mkdir -p pkg/app/.kerby; commit 2026-01-01T00:00:00Z init; cd pkg/app || exit 1
rec 2026-05-05T05:05:00Z "Nested" > .kerby/memory.log; run
pattern=$(echo "$OUT" | sed -n 's/.*first add \([^ ]*\) to .*/\1/p'); file=$(echo "$OUT" | sed -n 's/.*first add [^ ]* to \([^;]*\);.*/\1/p')
[[ "$pattern" == pkg/app/.kerby/memory/ && -f "$file" ]] && pass "a .kerby/ in a subfolder: the warning names the path from the repository root" || fail "subfolder advice: '$pattern' to '$file'"
[[ -f "$file" ]] && echo "$pattern" >> "$file"; run
[[ $RC -eq 0 ]] && ! echo "$OUT" | grep -q 'not tracked by git' && pass "a .kerby/ in a subfolder: following the warning works" || fail "subfolder advice does not work: rc=$RC $OUT"

# 4. Every stop, and nothing changes.
base() { repo; rec 2026-08-01T10:00:00Z "First change" > .kerby/memory.log; commit 2026-08-02T00:00:00Z init; }
base; echo x > stray.txt;                                     stops "a dirty working tree" 'not clean'
# One untracked path does not count: the lock that `load` writes. It says nothing about the log.
LOCK=.kerby/rulebooks.lock
base; echo '{}' > $LOCK; run --apply
[[ $RC -eq 0 && ! -e .kerby/memory.log && -f $LOCK ]] && pass "an untracked rulebooks.lock does not stop it" || fail "untracked lock: rc=$RC $OUT"
base; mkdir -p pkg; git mv .kerby pkg/.kerby; commit 2026-08-02T00:00:00Z m; cd pkg || exit 1; echo '{}' > $LOCK; run --apply
[[ $RC -eq 0 ]] && pass "nor in a subfolder" || fail "untracked lock in a subfolder: rc=$RC $OUT"
base; git rm -q --cached .kerby/memory.log; printf '*.log\n' > .gitignore; commit 2026-08-02T00:00:00Z g; echo '{}' > $LOCK; run --apply
[[ $RC -eq 0 ]] && pass "nor beside an ignored log" || fail "untracked lock beside an ignored log: rc=$RC $OUT"
base; echo '{}' > $LOCK; echo x > .kerby/other;               stops "the untracked lock and another file" 'other'
base; echo '{}' > $LOCK; commit 2026-08-02T00:00:00Z k; echo '{ }' > $LOCK; stops "a tracked and changed lock" 'rulebooks.lock'
base; echo '{}' > $LOCK; git add $LOCK;                       stops "a staged new lock" 'rulebooks.lock'
base; echo '{}' > $LOCK; commit 2026-08-02T00:00:00Z k; git rm -q $LOCK; stops "a staged deletion of a lock" 'rulebooks.lock'
base; echo '{}' > $LOCK; commit 2026-08-02T00:00:00Z k; git rm -q --cached $LOCK; stops "a staged deletion of a lock that is still on disk" 'rulebooks.lock'
base; before=$(state); run --check
[[ $RC -eq 0 && -z "$OUT" && "$(state)" == "$before" ]] && pass "--check passes silently and changes nothing" || fail "--check: rc=$RC $OUT"
base; echo x > stray.txt; run --check; [[ $RC -eq 1 ]] && echo "$OUT" | grep -q 'not clean' && pass "--check stops where a run would" || fail "--check on a dirty tree: rc=$RC $OUT"
base; printf '<<<<<<< HEAD\nx\n=======\ny\n>>>>>>> other\n' >> .kerby/memory.log; commit 2026-08-02T00:00:00Z c; stops "conflict markers" 'conflict marker'
base; mkdir -p .kerby/memory/2026-08; echo mine > .kerby/memory/2026-08/2026-08-01T1000Z-first-change.md; commit 2026-08-02T00:00:00Z e; stops "a file with the same name" '2026-08-01T1000Z-first-change.md'
base; mkdir -p "$TMP/away$N"; ln -s "$TMP/away$N" .kerby/memory; commit 2026-08-02T00:00:00Z l; stops "a linked memory folder" 'symbolic link'
base; mkdir -p "$TMP/away$N" .kerby/memory; ln -s "$TMP/away$N" .kerby/memory/2026-08; commit 2026-08-02T00:00:00Z l; stops "a linked month folder" 'symbolic link'
base; mv .kerby/memory.log real.txt; ln -s ../real.txt .kerby/memory.log; commit 2026-08-02T00:00:00Z l; stops "a linked log" 'symbolic link'
base; mv .kerby real; ln -s real .kerby; commit 2026-08-02T00:00:00Z l; stops "a linked .kerby" 'symbolic link'
base; printf '.kerby/*\n!.kerby/memory.log\n' > .gitignore; commit 2026-08-02T00:00:00Z i; stops "a tracked log whose new files git would ignore" 'ignore'
base; rec 2027-01-05T00:00:00Z "Next year" >> .kerby/memory.log; printf '.kerby/memory/2026-*/\n' > .gitignore; commit 2026-08-02T00:00:00Z i; stops "a tracked log of which git would ignore only some new files" '2026-08-01T1000Z-first-change.md'
repo; echo x > a; rm -rf .kerby; commit 2026-08-02T00:00:00Z i; mkdir .kerby; stops "no log" 'No .kerby/memory.log'
base; run --aply; [[ $RC -eq 2 && -f .kerby/memory.log ]] && pass "an unknown option is refused" || fail "unknown option: rc=$RC"

# 5. Branches: extra entries stop it, by name — local and remote-tracking. A branch
#    whose entries reached HEAD by squash passes, and so does one that is only behind.
base; git checkout -qb feature/extra; rec 2026-08-03T00:00:00Z "Only here" >> .kerby/memory.log; commit 2026-08-03T00:00:00Z f; git checkout -q main
stops "a local branch with an extra entry" 'feature/extra'
sha=$(git rev-parse feature/extra); git branch -qD feature/extra; git update-ref refs/remotes/second/topic "$sha"
stops "a remote-tracking branch with an extra entry" 'second/topic'
git update-ref -d refs/remotes/second/topic; git branch old main; git branch feature/done "$sha"
git merge -q --squash feature/done >/dev/null 2>&1; rec 2026-08-04T00:00:00Z "After it" >> .kerby/memory.log; commit 2026-08-04T00:00:00Z squash
run --apply; [[ $RC -eq 0 ]] && pass "a squash-merged branch and a branch behind HEAD pass" || fail "squash-merged branch stopped it: $OUT"

# 6. The proof fails (a `head` that drops a byte): new files go, the log stays, and an
#    entry that was there before is left alone.
base; mkdir -p .kerby/memory/2026-08; echo mine > .kerby/memory/2026-08/2026-08-09T0000Z-mine.md
rec 2026-08-05T00:00:00Z "Second" >> .kerby/memory.log; rec 2026-10-05T00:00:00Z "Third" >> .kerby/memory.log; commit 2026-08-06T00:00:00Z e
mkdir "$TMP/bin"; printf '#!/bin/sh\n%s "$@" | sed s/did/dad/\n' "$(command -v head)" > "$TMP/bin/head"; chmod +x "$TMP/bin/head"
before=$(state); OUT=$(PATH="$TMP/bin:$PATH" bash "$MIGRATE" --apply 2>&1); RC=$?
[[ $RC -ne 0 ]] && echo "$OUT" | grep -q 'differ' && pass "a failed proof is reported" || fail "failed proof: rc=$RC $OUT"
[[ "$(state)" == "$before" ]] && [[ ! -d .kerby/memory/2026-10 ]] && pass "a failed proof removes the new files and keeps the log" || fail "failed proof left changes: $(state)"

echo "---"
if [[ "$FAILS" -eq 0 ]]; then echo "All assertions passed."; exit 0
else echo "$FAILS assertion(s) failed."; exit 1; fi
