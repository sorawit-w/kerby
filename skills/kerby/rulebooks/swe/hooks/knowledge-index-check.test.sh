#!/bin/bash
# Self-test for knowledge-index-check.sh — zero-framework, self-contained.
#
# Run from anywhere: bash knowledge-index-check.test.sh
# Exit 0 = all assertions pass; non-zero = a failure.
#
# Every case runs in a fresh `git init` fixture, through BOTH doors (PreToolUse JSON
# and --git-hook), so the index-vs-working-tree distinction is real. The hook finds
# the index builder through the user-local install-root pointer, so HOME points at a
# temp dir whose pointer names this checkout's engine.

set -u

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
HOOK="$SCRIPT_DIR/knowledge-index-check.sh"
ENGINE="$( cd "$SCRIPT_DIR/../../.." >/dev/null 2>&1 && pwd )"   # skills/kerby
REINDEX="$ENGINE/resources/hooks/knowledge-reindex.sh"

FAILS=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
mkdir -p "$HOME/.claude/kerby"
echo "$ENGINE" > "$HOME/.claude/kerby/install-root"
unset CODING_RULES_HOOK_DISABLED

INDEX_TEMPLATE='# Knowledge Base Index

## Entries

<!-- AUTO-INDEX:START -->
<!-- AUTO-INDEX:END -->
'

new_repo() { # fresh fixture at $REPO with one unrelated commit (or none, with $1=unborn)
  REPO="$TMP/repo$((++N))"
  mkdir -p "$REPO/.kerby/knowledge" "$REPO/src"
  git -C "$REPO" init -q
  git -C "$REPO" config user.email t@example.com
  git -C "$REPO" config user.name t
  printf '%s' "$INDEX_TEMPLATE" > "$REPO/.kerby/knowledge/KNOWLEDGE.md"
  [[ "${1:-}" == "unborn" ]] && return
  printf "x\n" > "$REPO/src/a.ts"
  git -C "$REPO" add -A; git -C "$REPO" commit -q -m seed
}
N=0
entry() { # $1=file stem $2=title — writes a knowledge entry in the working tree
  printf -- '---\ntitle: %s\n---\n\nWhy %s matters.\n' "$2" "$2" > "$REPO/.kerby/knowledge/$1.md"
}
reindex() { (cd "$REPO" && bash "$REINDEX" --force >/dev/null); }
add() { git -C "$REPO" add -- "$@"; }

tool_door() { # PreToolUse door; $1=command; sets RC, ERR, OUT
  local json; json=$(jq -n --arg c "$1" '{tool_input:{command:$c}}')
  OUT=$(cd "$REPO" && printf '%s' "$json" | bash "$HOOK" 2>"$TMP/err"); RC=$?
  ERR=$(cat "$TMP/err")
}
git_door() { # git's pre-commit door; sets RC, ERR, OUT
  OUT=$(cd "$REPO" && bash "$HOOK" --git-hook 2>"$TMP/err"); RC=$?
  ERR=$(cat "$TMP/err")
}
expect() { # $1=want rc, $2=label — runs both doors
  tool_door 'git commit -m x'
  [[ "$RC" -eq "$1" ]] && pass "$2 [tool door]" || fail "$2 [tool door] (exit $RC; err: $(echo "$ERR" | head -3 | tr '\n' ' '))"
  git_door
  [[ "$RC" -eq "$1" ]] && pass "$2 [git door]" || fail "$2 [git door] (exit $RC; err: $(echo "$ERR" | head -3 | tr '\n' ' '))"
}
staged_unchanged() { # the hook must never write or stage
  local before="$1"
  [[ "$(git -C "$REPO" ls-files -s)" == "$before" ]] && pass "$2: index untouched" || fail "$2: hook changed the git index"
}

# 1. Stale: entry staged, index not regenerated → blocked, message names the fix.
new_repo
entry alpha "Alpha"; add .kerby/knowledge/alpha.md
BEFORE=$(git -C "$REPO" ls-files -s); WT_BEFORE=$(cat "$REPO/.kerby/knowledge/KNOWLEDGE.md")
expect 2 "staged entry with a stale staged index is blocked"
echo "$ERR" | grep -q '^BLOCKED: .kerby/knowledge/KNOWLEDGE.md' && pass "block names the file" || fail "block message lacks the file: $ERR"
echo "$ERR" | grep -qF "knowledge-reindex.sh\" --force" && pass "block names the reindex command" || fail "block lacks the reindex command"
echo "$ERR" | grep -qF 'git add .kerby/knowledge/KNOWLEDGE.md' && pass "block names the git add step" || fail "block lacks the git add step"
echo "$ERR" | grep -qF '+- [Alpha](alpha.md)' && pass "block shows the missing index line" || fail "block lacks the diff line"
OUT=$(cd "$REPO" && PATH=/usr/bin:/bin /bin/bash "$HOOK" --git-hook 2>/dev/null); RC=$?
[[ "$RC" -eq 2 ]] && pass "git door blocks under a GUI client's PATH=/usr/bin:/bin (no jq)" || fail "git door under PATH=/usr/bin:/bin exited $RC"
staged_unchanged "$BEFORE" "stale case"
[[ "$(cat "$REPO/.kerby/knowledge/KNOWLEDGE.md")" == "$WT_BEFORE" ]] && pass "stale case: working tree untouched" || fail "stale case: hook wrote the working-tree index"

# 2. Fresh: entry + regenerated index both staged → allowed.
reindex; add .kerby/knowledge/KNOWLEDGE.md
expect 0 "staged entry with a fresh staged index is allowed"
git -C "$REPO" commit -q -m "alpha"

# 3. Unrelated commit skips, even while the committed index is stale.
entry beta "Beta"; add .kerby/knowledge/beta.md; git -C "$REPO" commit -q --no-verify -m "stale on purpose"
printf "y\n" >> "$REPO/src/a.ts"; add src/a.ts
expect 0 "a commit touching no knowledge file skips a stale committed index"
git -C "$REPO" commit -q -m "src"
reindex; add .kerby/knowledge/KNOWLEDGE.md; git -C "$REPO" commit -q -m "repair"

# 4. Partial staging, way one: entry staged, index regenerated in the working tree but
#    not staged → blocked, and the message says the working-tree copy only needs adding.
entry gamma "Gamma"; add .kerby/knowledge/gamma.md; reindex
expect 2 "entry staged, regenerated index left unstaged, is blocked"
echo "$ERR" | grep -qi 'working-tree copy is already current' && pass "block says the working-tree index only needs staging" || fail "block lacks the already-current hint: $ERR"
add .kerby/knowledge/KNOWLEDGE.md
expect 0 "staging the regenerated index clears the block"
git -C "$REPO" commit -q -m gamma

# 5. Partial staging, way two — the false-positive probes: the WORKING TREE is stale,
#    the STAGED copy is fresh → allowed.
entry delta "Delta"; reindex; add .kerby/knowledge/delta.md .kerby/knowledge/KNOWLEDGE.md
printf '%s' "$INDEX_TEMPLATE" > "$REPO/.kerby/knowledge/KNOWLEDGE.md"      # hand-break the working-tree index
expect 0 "an index stale only in the working tree does not block a fresh staged commit"
git -C "$REPO" checkout -q -- .kerby/knowledge/KNOWLEDGE.md
entry delta "Delta Renamed In Working Tree Only"                         # unstaged entry edit
expect 0 "an unstaged entry edit does not block a fresh staged commit"
git -C "$REPO" checkout -q -- .kerby/knowledge/delta.md
git -C "$REPO" commit -q -m delta

# 6. Deleted entry staged, index not regenerated → blocked; regenerated → allowed.
git -C "$REPO" rm -q .kerby/knowledge/delta.md
expect 2 "a staged entry deletion with a stale index is blocked"
reindex; add .kerby/knowledge/KNOWLEDGE.md
expect 0 "a staged entry deletion with a regenerated index is allowed"
git -C "$REPO" commit -q -m "drop delta"

# 7. Renamed entry → blocked until reindexed (the link target changed).
git -C "$REPO" mv .kerby/knowledge/gamma.md .kerby/knowledge/gamma-two.md
expect 2 "a staged entry rename with a stale index is blocked"
reindex; add .kerby/knowledge/KNOWLEDGE.md
expect 0 "a staged entry rename with a regenerated index is allowed"
git -C "$REPO" commit -q -m "rename gamma"

# 7b. A non-ASCII entry name (git quotes it in plain --name-only output) is still seen.
entry "café" "Café"; add ".kerby/knowledge/café.md"
expect 2 "a staged non-ASCII entry name with a stale index is blocked"
reindex; add .kerby/knowledge/KNOWLEDGE.md
expect 0 "a staged non-ASCII entry name with a regenerated index is allowed"
git -C "$REPO" commit -q -m "cafe"

# 8. Opt-out: knowledge.enabled: false in the staged agent-context.yaml → skipped.
printf 'knowledge:\n  enabled: false\n' > "$REPO/agent-context.yaml"; add agent-context.yaml
entry eps "Epsilon"; add .kerby/knowledge/eps.md
expect 0 "knowledge.enabled: false skips the check"
git -C "$REPO" rm -q --cached agent-context.yaml; rm -f "$REPO/agent-context.yaml"
git -C "$REPO" reset -q .kerby/knowledge/eps.md; rm -f "$REPO/.kerby/knowledge/eps.md"

# 9. Missing AUTO-INDEX markers → skipped (the reindex skips too).
printf '# Knowledge\n\nhand-kept list\n' > "$REPO/.kerby/knowledge/KNOWLEDGE.md"
entry zeta "Zeta"; add .kerby/knowledge/KNOWLEDGE.md .kerby/knowledge/zeta.md
expect 0 "a KNOWLEDGE.md without AUTO-INDEX markers skips the check"
git -C "$REPO" reset -q --hard

# 10. First commit (unborn branch): stale → blocked, fresh → allowed.
new_repo unborn
entry one "One"; add .kerby/knowledge/one.md .kerby/knowledge/KNOWLEDGE.md
expect 2 "first commit with a stale index is blocked"
reindex; add .kerby/knowledge/KNOWLEDGE.md
expect 0 "first commit with a fresh index is allowed"

# 11. The tool door ignores a command that is not a commit.
new_repo
entry alpha "Alpha"; add .kerby/knowledge/alpha.md
tool_door 'git status'
[[ "$RC" -eq 0 ]] && pass "tool door ignores a non-commit command" || fail "tool door blocked git status (exit $RC)"

# 12. A real `git commit -a` through an installed pre-commit hook: git's temporary index
#     includes the -a change, so the git door sees what the commit records.
git -C "$REPO" reset -q .kerby/knowledge/alpha.md
reindex; add .kerby/knowledge/alpha.md .kerby/knowledge/KNOWLEDGE.md; git -C "$REPO" commit -q --no-verify -m alpha
printf '#!/bin/sh\nexec bash "%s" --git-hook\n' "$HOOK" > "$REPO/.git/hooks/pre-commit"; chmod +x "$REPO/.git/hooks/pre-commit"
entry alpha "Alpha Retitled"                                              # tracked, unstaged
git -C "$REPO" commit -q -am "retitle" 2>"$TMP/err"; RC=$?
[[ "$RC" -ne 0 ]] && pass "real git commit -a with a stale index is refused" || fail "real git commit -a went through with a stale index"
reindex
git -C "$REPO" commit -q -am "retitle" 2>"$TMP/err"; RC=$?
[[ "$RC" -eq 0 ]] && pass "real git commit -a with a regenerated index goes through" || fail "real git commit -a refused after reindex: $(head -3 "$TMP/err")"
rm -f "$REPO/.git/hooks/pre-commit"

# 13. Fails open, visibly, when the index builder cannot be found or produces nothing.
entry beta "Beta"; add .kerby/knowledge/beta.md
mv "$HOME/.claude/kerby/install-root" "$HOME/.claude/kerby/install-root.off"
git_door
[[ "$RC" -eq 0 ]] && echo "$ERR" | grep -q 'NOT checked' && pass "missing pointer fails open with a message [git door]" || fail "missing pointer: exit $RC, err: $ERR"
tool_door 'git commit -m x'
[[ "$RC" -eq 0 ]] && echo "$OUT" | jq -e '.hookSpecificOutput.additionalContext | test("NOT checked")' >/dev/null && pass "missing pointer fails open with additionalContext [tool door]" || fail "missing pointer (tool door): exit $RC, out: $OUT"
mv "$HOME/.claude/kerby/install-root.off" "$HOME/.claude/kerby/install-root"
CODING_RULES_HOOK_DISABLED=knowledge-reindex git_door
[[ "$RC" -eq 0 ]] && echo "$ERR" | grep -q 'NOT checked' && pass "a disabled index builder fails open with a message, never silently" || fail "disabled builder: exit $RC, err: $ERR"

# 14. One builder: --print emits exactly what --force writes, and writes nothing itself.
new_repo
entry alpha "Alpha"; entry beta "Beta — with an em dash"
PRINTED=$(cd "$REPO" && bash "$REINDEX" --print)
[[ "$(cat "$REPO/.kerby/knowledge/KNOWLEDGE.md")" == "$INDEX_TEMPLATE" || "$(cat "$REPO/.kerby/knowledge/KNOWLEDGE.md")" == "${INDEX_TEMPLATE%$'\n'}" ]] && pass "--print writes nothing" || fail "--print modified KNOWLEDGE.md"
reindex
[[ "$PRINTED" == "$(cat "$REPO/.kerby/knowledge/KNOWLEDGE.md")" ]] && pass "--print output equals what --force writes" || fail "--print and --force disagree"
(cd "$REPO" && bash "$REINDEX" --print >/dev/null 2>&1); [[ $? -eq 0 ]] && pass "--print exits 0 with a result" || fail "--print did not exit 0"
printf 'knowledge:\n  enabled: false\n' > "$REPO/agent-context.yaml"
(cd "$REPO" && bash "$REINDEX" --print >/dev/null 2>&1); [[ $? -eq 3 ]] && pass "--print exits 3 when opted out" || fail "--print opt-out exit code is not 3"

# The payload's .cwd decides which repo is checked, not the hook process's own
# directory (a worktree session can run the hook in the main checkout).
want_cwd() { # $1=want rc  $2=label  $3=process dir  $4=.cwd (raw JSON value)
  local rc=0
  ( cd "$3" && printf '{"cwd":%s,"tool_input":{"command":"git commit -m x"}}' "$4" | bash "$HOOK" >/dev/null 2>&1 ) || rc=$?
  [[ "$rc" -eq "$1" ]] && pass ".cwd: $2" || fail ".cwd: $2 (got $rc, want $1)"
}
new_repo; CLEAN_REPO="$REPO"
new_repo; entry alpha "Alpha"; add .kerby/knowledge/alpha.md
want_cwd 2 "stale index in the command's checkout -> blocked" "$CLEAN_REPO" "\"$REPO\""
want_cwd 0 "stale index only in the process directory -> allowed" "$REPO" "\"$CLEAN_REPO\""
for bad in null '""' "\"$TMP/gone\""; do
  want_cwd 2 "$bad keeps the process directory" "$REPO" "$bad"
done

echo
if [[ $FAILS -eq 0 ]]; then echo "ALL PASS"; exit 0; else echo "$FAILS FAILURE(S)"; exit 1; fi
