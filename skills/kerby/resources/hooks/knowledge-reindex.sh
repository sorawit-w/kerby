#!/bin/bash
# Hook: Regenerate .kerby/knowledge/KNOWLEDGE.md AUTO-INDEX block
# Name: knowledge-reindex
#
# Two trigger modes:
#   (default) — git post-commit: only regen if the just-made commit
#               touched a .kerby/knowledge/*.md file (excluding KNOWLEDGE.md).
#               Requires being inside a git work tree.
#   --force   — Always regen, no git checks. Used by knowledge-bootstrap.sh
#               on session start, and safe for the agent to call directly
#               after writing a new entry.
#   --print   — Build the regenerated KNOWLEDGE.md and print it to stdout;
#               write nothing. Exit 0 = printed; exit 3 = skipped (opted out,
#               no KNOWLEDGE.md, no AUTO-INDEX markers) and nothing printed.
#               Used by swe's knowledge-index-check.sh, which runs it in a
#               temp dir holding the STAGED entries, so the commit-time check
#               and the SessionStart reindex share one index builder.
#
# The default (post-commit) mode is OPTIONAL — knowledge-bootstrap.sh
# (SessionStart) already calls this script with --force. A post-commit run
# leaves the index unstaged for the next commit; refusing a stale index at the
# commit itself is a commit-time check's job (--print). See references/hooks.md.
#
# Behavior either way:
# - The regenerated KNOWLEDGE.md is left UNSTAGED. Review and commit
#   when convenient. (Auto-amending the just-made commit would mutate
#   git history under your feet — explicitly avoided.)
# - Only the block between AUTO-INDEX:START and AUTO-INDEX:END is
#   rewritten. Everything else in KNOWLEDGE.md is preserved. If those
#   markers are missing, the script prints a warning and exits without
#   touching the file.
#
# Disable with: CODING_RULES_HOOK_DISABLED=knowledge-reindex

set -u

# Force a UTF-8 locale for deterministic multi-byte string slicing below.
# `${var:0:N}` truncation length is locale-dependent — a caller running under
# `C`/`POSIX` slices by byte, while a UTF-8 locale slices by character, so the
# same title/body containing an em-dash or arrow produces a different cut
# (and a different regenerated KNOWLEDGE.md) depending on the invoking
# environment. Try common UTF-8 locale names in order; if none is installed,
# LC_ALL is left unset and behavior reverts to whatever the caller had —
# an explicit fallback, not a silently masked one.
for _KR_LOCALE in C.UTF-8 en_US.UTF-8 en_US.utf8; do
  if locale -a 2>/dev/null | grep -qx "$_KR_LOCALE"; then
    export LC_ALL="$_KR_LOCALE"
    break
  fi
done
unset _KR_LOCALE

FORCE=0
PRINT=0
SKIP_RC=0   # a skip is a success for --force/post-commit; --print reports it as 3
case "${1:-}" in
  --force) FORCE=1 ;;
  --print) FORCE=1; PRINT=1; SKIP_RC=3 ;;
esac

case ",${CODING_RULES_HOOK_DISABLED:-}," in
  *,knowledge-reindex,*) exit 0 ;;
esac

# Opt-out check (same shape as knowledge-bootstrap.sh).
if [[ -f "agent-context.yaml" ]]; then
  if awk '
    /^knowledge:[[:space:]]*$/ { in_block=1; next }
    in_block && /^[^[:space:]]/ { in_block=0 }
    in_block && /^[[:space:]]+enabled:[[:space:]]*false[[:space:]]*$/ { found=1 }
    END { exit found ? 0 : 1 }
  ' agent-context.yaml; then
    exit "$SKIP_RC"
  fi
fi

if [[ "$FORCE" == "0" ]]; then
  # Default mode: only fire on a relevant commit.
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    exit 0
  fi

  # What changed in the just-made commit, scoped to entry files.
  # --root makes the initial commit (no parent) diff against the empty tree
  # instead of returning nothing.
  CHANGED=$(git diff-tree --no-commit-id --name-only -r --root HEAD -- .kerby/knowledge 2>/dev/null \
    | grep -v '^\.kerby/knowledge/KNOWLEDGE\.md$' || true)

  if [[ -z "$CHANGED" ]]; then
    exit 0
  fi
fi

INDEX=".kerby/knowledge/KNOWLEDGE.md"
if [[ ! -f "$INDEX" ]]; then
  echo "knowledge-reindex: $INDEX missing; skipping." >&2
  exit "$SKIP_RC"
fi

if ! grep -q 'AUTO-INDEX:START' "$INDEX" || ! grep -q 'AUTO-INDEX:END' "$INDEX"; then
  echo "knowledge-reindex: AUTO-INDEX markers not found in $INDEX." >&2
  echo "  Add <!-- AUTO-INDEX:START --> and <!-- AUTO-INDEX:END --> markers" >&2
  echo "  to enable index regeneration. Skipping for now." >&2
  exit "$SKIP_RC"
fi

# Build the new index block.
TMP_BLOCK=$(mktemp)
shopt -s nullglob
for f in .kerby/knowledge/*.md; do
  base=$(basename "$f")
  [[ "$base" == "KNOWLEDGE.md" ]] && continue

  # Extract title from frontmatter; fall back to filename stem.
  TITLE=$(awk '
    /^---[[:space:]]*$/ { fm++; next }
    fm == 1 && /^title:[[:space:]]*/ {
      sub(/^title:[[:space:]]*/, "")
      gsub(/^["\047]|["\047]$/, "")
      print
      exit
    }
    fm >= 2 { exit }
  ' "$f")
  if [[ -z "$TITLE" ]]; then
    TITLE="${base%.md}"
  fi

  # First body paragraph (all lines up to the next blank line or heading)
  # becomes the hook, so a hard-wrapped sentence — e.g. a backtick code span
  # split across a line break — is rejoined before truncation instead of
  # being cut mid-span. Files with no frontmatter (fm stays 0) still get
  # scanned from the top.
  HOOK=$(awk '
    BEGIN { fm=0; saw_fm=0; started=0 }
    /^---[[:space:]]*$/ { fm++; saw_fm=1; next }
    saw_fm && fm < 2 { next }    # inside frontmatter, skip
    !started && /^[[:space:]]*$/ { next }
    !started && /^#/ { next }
    /^[[:space:]]*$/ { if (started) exit; next }
    /^#/ { if (started) exit; next }
    { started=1; print }
  ' "$f")
  HOOK=$(echo "$HOOK" | tr -s '[:space:]' ' ' | sed 's/^ //;s/ $//')

  # Truncate the hook so the FULL rendered line — "- [title](file) — hook" —
  # stays under knowledge-management.md's ~120-char index-line convention.
  # The budget is derived from the prefix length, not a flat constant: a
  # flat 90-char hook budget ignores title+filename overhead and regularly
  # produced 170+ char lines for a long title.
  PREFIX="- [$TITLE]($base) — "
  BUDGET=$(( 116 - ${#PREFIX} ))   # 116, not 120: a few chars of slack
  if (( BUDGET < 15 )); then
    # Title + filename alone already eat the line budget — a forced-floor
    # hook here would either be too short to be useful or push the line
    # past the ~120-char convention regardless. Drop the hook; the link
    # still reaches the full entry.
    HOOK=""
  elif [[ ${#HOOK} -gt $BUDGET ]]; then
    HOOK="${HOOK:0:$((BUDGET - 3))}"
    # Don't leave a dangling code span: an odd backtick count means the cut
    # landed inside a `...` run, which breaks markdown rendering. Trim back
    # to before the last (now-unterminated) backtick.
    BT_COUNT=$(tr -cd '`' <<< "$HOOK" | wc -c)
    if (( BT_COUNT % 2 == 1 )); then
      HOOK="${HOOK%\`*}"
    fi
    HOOK="${HOOK}..."
  fi

  if [[ -n "$HOOK" ]]; then
    echo "${PREFIX}${HOOK}" >> "$TMP_BLOCK"
  else
    echo "- [$TITLE]($base)" >> "$TMP_BLOCK"
  fi
done
shopt -u nullglob

# Sort entries alphabetically by title for stable ordering (case-fold).
sort -f -o "$TMP_BLOCK" "$TMP_BLOCK"

# Splice the new block in between the markers.
TMP_OUT=$(mktemp)
awk -v block_file="$TMP_BLOCK" '
  /AUTO-INDEX:START/ {
    print
    while ((getline line < block_file) > 0) print line
    close(block_file)
    in_block=1
    next
  }
  /AUTO-INDEX:END/ { in_block=0 }
  !in_block { print }
' "$INDEX" > "$TMP_OUT"

if [[ "$PRINT" == "1" ]]; then
  cat "$TMP_OUT"
  rm -f "$TMP_OUT" "$TMP_BLOCK"
  exit 0
fi

# Only overwrite if the content actually changed (keeps git status clean).
if ! cmp -s "$TMP_OUT" "$INDEX"; then
  mv "$TMP_OUT" "$INDEX"
  echo "knowledge-reindex: regenerated $INDEX (now unstaged; commit when ready)."
else
  rm -f "$TMP_OUT"
fi

rm -f "$TMP_BLOCK"
exit 0
