#!/bin/bash
# Self-test for knowledge-bootstrap.sh — which checkout the hook scaffolds, reindexes
# and scans. In a worktree session the harness can run the hook in the main checkout
# while the payload's .cwd is the worktree. The location rules themselves are tested
# in context-bootstrap.test.sh.
#
# Run from anywhere: bash knowledge-bootstrap.test.sh
# Exit 0 = all assertions pass; non-zero = a failure.

set -u

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
HOOK="$SCRIPT_DIR/knowledge-bootstrap.sh"

FAILS=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

T="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$T"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
newrepo() { mkdir -p "$1/sub"; touch "$1/sub/f"; git -C "$1" init -q; git -C "$1" add .; git -C "$1" commit -qm x; }
# $1 = process folder, $2 = payload; stdout and stderr go to $T/out and $T/err
run() { printf '%s' "$2" | ( cd "$1" && env -u CODING_RULES_HOOK_DISABLED -u KERBY_DIR bash "$HOOK" ) >"$T/out" 2>"$T/err"; }
cwd() { printf '{"cwd":"%s","source":"startup"}' "$1"; }   # no quotes or backslashes in $1
bases() { ( cd "$T" && find . -name KNOWLEDGE.md | sort | tr '\n' ' ' ); }
clean() { find "$T" -type d -name .kerby -prune -exec rm -rf {} +; }
want() { # $1 = label, $2 = the one checkout that must hold a knowledge base
  [[ "$(bases)" == "./$2/.kerby/knowledge/KNOWLEDGE.md " && ! -s "$T/err" ]] \
    && pass "$1" || fail "$1 (got: $(bases)$(cat "$T/err"))"
}

newrepo "$T/main"; git -C "$T/main" worktree add -q -b wt "$T/a wt"; newrepo "$T/other"

run "$T/main" "$(cwd "$T/a wt")";     want "process in main, .cwd is the worktree -> scaffolded in the worktree" "a wt"
grep -q 'from template' "$T/out" && pass "scaffolded from the template" || fail "not from the template: $(cat "$T/out")"
clean; run "$T/main" "$(cwd "$T/a wt/sub")"; want ".cwd is a subfolder of the worktree -> its top level" "a wt"
clean; run "$T/main" "$(cwd "$T/main/sub")"; want ".cwd is a subfolder of the process checkout -> stays" main
clean; run "$T/main" "$(cwd "$T/other")";    want ".cwd is another repository -> stays" main
clean; run "$T/main" '{"source":"startup"}'; want "no .cwd in the payload -> stays" main
clean; run "$T/main" '';                     want "empty stdin -> stays" main

# Reindex and stale scan follow into the worktree; the main checkout is not touched.
clean
for r in main "a wt"; do
  run "$T/$r" ''
  printf -- '---\ntitle: Entry of %s\ncreated: 2001-01-01\n---\n\nText.\n' "$r" > "$T/$r/.kerby/knowledge/decision-${r// /-}.md"
done
cp "$T/main/.kerby/knowledge/KNOWLEDGE.md" "$T/before"
run "$T/main" "$(cwd "$T/a wt")"
grep -q 'Entry of a wt' "$T/a wt/.kerby/knowledge/KNOWLEDGE.md" && cmp -s "$T/before" "$T/main/.kerby/knowledge/KNOWLEDGE.md" \
  && pass "the reindex writes the worktree's index, not main's" || fail "the reindex ran in the wrong checkout"
[[ "$(grep 'last touched' "$T/out")" == 'DATA>   - decision-a-wt.md (last touched 2001-01-01)' ]] \
  && pass "the stale scan lists the worktree's entries, behind DATA>" || fail "stale scan: $(grep 'last touched' "$T/out")"

# An opt-out that git does not carry into the worktree still counts; the worktree's own file wins.
clean; printf 'knowledge:\n  enabled: false\n' > "$T/main/agent-context.yaml"
run "$T/main" "$(cwd "$T/a wt")"
[[ -z "$(bases)" ]] && pass "opt-out only in the process folder -> nothing created" || fail "created despite the opt-out: $(bases)"
printf 'knowledge:\n  enabled: true\n' > "$T/a wt/agent-context.yaml"
run "$T/main" "$(cwd "$T/a wt")"; want "the worktree's own agent-context.yaml wins" "a wt"

echo "---"
if [[ "$FAILS" -eq 0 ]]; then
  echo "All assertions passed."
  exit 0
else
  echo "$FAILS assertion(s) failed."
  exit 1
fi
