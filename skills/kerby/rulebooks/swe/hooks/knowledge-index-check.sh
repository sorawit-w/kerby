#!/bin/bash
# Hook: refuse a commit whose staged .kerby/knowledge/KNOWLEDGE.md is stale.
# Type: PreToolUse on Bash matching git commit; also git's pre-commit hook (--git-hook)
# Name: knowledge-index-check  (swe's knowledge-index-fresh enforcer)
# Exit 2 = block action, stderr shown to the agent as feedback.
#
# WHY. The SessionStart service knowledge-bootstrap.sh rebuilds the AUTO-INDEX block
# with knowledge-reindex.sh --force and writes KNOWLEDGE.md when the result differs.
# So a KNOWLEDGE.md that shows as modified at the start of a session, before any
# work, means a stale index was COMMITTED: an entry added or renamed without a
# reindex, or a line hand-added out of sorted order or not in the generated form.
# The edit then lands on whoever opens the next session. This check moves the catch
# to the commit that causes it. It never writes or stages anything — auto-staging
# would change a commit without the author seeing it, and a post-commit reindex
# leaves the same unstaged edit behind (resources/references/hooks.md).
#
# WHAT IS COMPARED. Only the STAGED state, in both doors: the staged entry files are
# copied into a temp dir, the engine's knowledge-reindex.sh --print rebuilds the
# index there, and the result must equal the staged KNOWLEDGE.md byte for byte. One
# index builder, so this check and the SessionStart reindex cannot disagree. The
# working tree is never scanned: an index that is stale only in the working tree
# does not block a commit whose staged copy is fresh (the test's false-positive
# probe). Runs only when the commit adds, changes, deletes or renames a top-level
# .kerby/knowledge/*.md file (KNOWLEDGE.md itself included); otherwise exits 0.
#
# TWO FRONT DOORS, one comparison.
#   (default)    Claude Code PreToolUse — decides from the command TEXT whether a
#                commit is happening (the regex status-provenance-check.sh uses),
#                then compares the index as it stands before the command runs.
#   --git-hook   git's own pre-commit — git hands it the index the commit records
#                (`-a`, pathspecs and `git add … &&` already applied). Must not use
#                jq: a GUI git client runs hooks with PATH=/usr/bin:/bin.
#
# WHERE THE BUILDER COMES FROM. ~/.claude/kerby/install-root — the user-local pointer
# `kerby load` writes and the hook launcher reads — never a path relative to this
# script: a copy of this rulebook materialized under .kerby/rulebooks/ would resolve
# a relative engine path into the workspace, and run a script nobody approved.
#
# NOT DISABLABLE via CODING_RULES_HOOK_DISABLED: severity is `block`, so the tier is
# `recommended` (docs/rulebook-contract.md § Hook tiers). Decline the PreToolUse door
# at `kerby install` Phase 2; the git door goes only with Phase 3 as a whole. Honored
# opt-outs are the index builder's own: `knowledge.enabled: false` in the staged
# agent-context.yaml, and a KNOWLEDGE.md without the AUTO-INDEX marker pair.
#
# CEILINGS, stated:
#   - The PreToolUse door reads the index BEFORE the command runs, so a `git add` or
#     `-a` inside the same command is seen only by the git door. A wrapper (`env`,
#     `bash -c`) or alias is not recognised as a commit; the git door covers both.
#   - The PreToolUse door reads only the repo at the tool call's .cwd, NOT a `-C`/`cd`
#     target: a commit into another repo may be blocked on, or pass, this repo's index.
#     The git door covers that too, because git resolves the target.
#   - The git door is skipped by `git commit --no-verify` and exists only where
#     install Phase 3 was accepted. The PreToolUse door still sees `--no-verify`.
#   - FAILS OPEN, visibly (additionalContext; stderr in --git-hook mode), exit 0,
#     when the builder cannot run: no pointer, no script, a builder older than
#     --print, or one disabled with CODING_RULES_HOOK_DISABLED=knowledge-reindex. A
#     disabled builder is reported, never silently skipped — an ambient variable
#     does not turn a recommended check off quietly.
#   - A symlinked entry is compared as the blob git stores (its target text); the
#     SessionStart reindex reads through the link. Not worth a special case.

set -u

GIT_HOOK_MODE=0
if [[ "${1:-}" == "--git-hook" ]]; then
  GIT_HOOK_MODE=1
else
  INPUT=$(cat)
  COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')
  q="'"
  COMMIT_RE='(^|[;&|(]|\$\()[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*git([[:space:]]+((-C|-c|--git-dir|--work-tree|--namespace)[[:space:]]+("[^"]*"|'"$q[^$q]*$q"'|[^[:space:]]+)|-[A-Za-z]+|--[A-Za-z-]+(=[^[:space:]]+)?))*[[:space:]]+commit([[:space:];&|)]|$)'
  echo "$COMMAND" | grep -qE "$COMMIT_RE" || exit 0
  # The command runs in the payload's .cwd, which is not always this process's own
  # directory: in a worktree session the harness can run hooks in the main checkout.
  # No usable .cwd -> stay here.
  CWD=$(echo "$INPUT" | jq -r '.cwd // empty')
  [[ -d "$CWD" ]] && cd -- "$CWD" >/dev/null 2>&1
fi

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
TOP=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
KDIR=".kerby/knowledge"
INDEX_REL="$KDIR/KNOWLEDGE.md"

# Fast exit: the staged state touches no top-level knowledge entry. --no-renames lists
# both sides of a rename; works on an unborn branch (compares with the empty tree).
# -z, never the default output: git quotes a non-ASCII name ("caf\303\251.md"), which
# a path regex would miss — a silent skip on exactly the commit this check exists for.
TOUCHED=0
while IFS= read -r -d '' p; do
  [[ "$p" =~ ^\.kerby/knowledge/[^/]+\.md$ ]] && { TOUCHED=1; break; }
done < <(git -C "$TOP" diff --cached --no-renames --name-only -z -- ":(top)$KDIR" 2>/dev/null)
[[ $TOUCHED -eq 1 ]] || exit 0

TMPD=""
trap '[[ -n "$TMPD" ]] && rm -rf "$TMPD"' EXIT

warn_open() { # $1 = why; visible fail-open, exit 0
  local msg="KNOWLEDGE-INDEX CHECK (kerby): $1 — $INDEX_REL was NOT checked against the staged entries before this commit. Run kerby load (or kerby install) to repair the engine pointer, or reindex by hand before committing."
  if [[ $GIT_HOOK_MODE -eq 1 ]]; then
    echo "$msg" >&2
  else
    jq -n --arg ctx "$msg" '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$ctx}}'
  fi
  exit 0
}

ROOT=""
if [[ -n "${HOME:-}" && -r "$HOME/.claude/kerby/install-root" ]]; then
  IFS= read -r ROOT < "$HOME/.claude/kerby/install-root"
  ROOT="${ROOT%$'\r'}"
fi
[[ -n "$ROOT" ]] || warn_open "no kerby install-root pointer at ~/.claude/kerby/install-root"
REINDEX="$ROOT/resources/hooks/knowledge-reindex.sh"
[[ -r "$REINDEX" ]] || warn_open "index builder missing at $REINDEX"

# Materialize the staged state: every top-level entry, the index, and agent-context.yaml
# (the builder reads its opt-out there). Blob contents, never the working tree.
TMPD=$(mktemp -d) || warn_open "cannot create a temp dir"
mkdir -p "$TMPD/$KDIR" || warn_open "cannot create a temp dir"
while IFS= read -r -d '' p; do
  [[ "$p" =~ ^\.kerby/knowledge/[^/]+\.md$ ]] || continue
  git -C "$TOP" show ":$p" > "$TMPD/$p" 2>/dev/null || warn_open "cannot read the staged $p"
done < <(git -C "$TOP" ls-files -z -- ":(top)$KDIR" 2>/dev/null)
if git -C "$TOP" cat-file -e ":agent-context.yaml" 2>/dev/null; then
  git -C "$TOP" show ":agent-context.yaml" > "$TMPD/agent-context.yaml" 2>/dev/null
fi

(cd "$TMPD" && bash "$REINDEX" --print > "$TMPD/.rebuilt" 2> "$TMPD/.err"); rc=$?
[[ $rc -eq 3 ]] && exit 0   # opted out, no staged KNOWLEDGE.md, or no AUTO-INDEX markers
if [[ $rc -ne 0 || ! -s "$TMPD/.rebuilt" ]]; then
  warn_open "the index builder produced no index (exit $rc; it may be disabled with CODING_RULES_HOOK_DISABLED=knowledge-reindex, or older than --print)"
fi

cmp -s "$TMPD/$INDEX_REL" "$TMPD/.rebuilt" && exit 0

{
  echo "BLOCKED: $INDEX_REL (staged) does not match the index rebuilt from the staged knowledge entries."
  diff -u -L "staged KNOWLEDGE.md" -L "rebuilt from staged entries" "$TMPD/$INDEX_REL" "$TMPD/.rebuilt" | head -20
  echo "Reason: a stale committed index is rewritten by the SessionStart reindex in the next session, leaving an edit nobody made."
  if [[ -f "$TOP/$INDEX_REL" ]] && cmp -s "$TOP/$INDEX_REL" "$TMPD/.rebuilt"; then
    echo "Fix: your working-tree copy is already current — stage it:"
  else
    echo "Fix: stage the entry files you mean to commit, then from the repo root run:"
    echo "  bash \"$REINDEX\" --force"
  fi
  echo "  git add $INDEX_REL"
  echo "This check never writes or stages anything. It is not disablable — decline it at 'kerby install' if you do not want it."
  echo "See kerby guardrails (rulebooks/swe/references/knowledge-management.md; hooks/knowledge-index-check.sh)."
} >&2
exit 2
