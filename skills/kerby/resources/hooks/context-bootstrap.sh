#!/bin/bash
# Hook: Bootstrap CONTEXT.md at project root on session start
# Type: SessionStart
# Name: context-bootstrap
# Outputs context that Claude reads at the beginning of the session.
#
# Behavior:
# - If agent-context.yaml has `context.enabled: false`, exits silently.
# - Otherwise, if the project root has no glossary at all, scaffolds
#   CONTEXT.md from templates/CONTEXT.md.template (resolved via
#   $KERBY_DIR or repo-relative fallback). A glossary is CONTEXT.md,
#   GLOSSARY.md, or GLOSSARY-MAP.md (the names mattpocock/skills uses).
# - Never overwrites a glossary, and never writes next to one.
#
# Disable with: CODING_RULES_HOOK_DISABLED=context-bootstrap
# See references/hooks.md for the env-var convention.

set -u

# Respect the disable list.
case ",${CODING_RULES_HOOK_DISABLED:-}," in
  *,context-bootstrap,*) exit 0 ;;
esac

# Go to the session's project folder (session-checkout.sh says how). SCRIPT_DIR is
# resolved first: BASH_SOURCE can be a relative path.
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
START_DIR="$PWD"
PAYLOAD=""
[[ ! -t 0 ]] && PAYLOAD=$(cat 2>/dev/null)
if [[ -r "$SCRIPT_DIR/../scripts/session-checkout.sh" ]]; then
  source "$SCRIPT_DIR/../scripts/session-checkout.sh"
  enter_session_checkout "$PAYLOAD"
fi

# After a compaction the session has already started once, so there is nothing to scaffold.
COMPACT_RE='"source"[[:space:]]*:[[:space:]]*"compact"'
[[ "$PAYLOAD" =~ $COMPACT_RE ]] && exit 0

# Opt-out check: context.enabled: false in agent-context.yaml disables.
# Default is enabled (any other value, or missing config, treated as on).
# An opt-out that git does not carry into a new worktree still counts.
CONFIG="agent-context.yaml"
[[ -f "$CONFIG" ]] || CONFIG="$START_DIR/agent-context.yaml"
if [[ -f "$CONFIG" ]]; then
  if awk '
    /^context:[[:space:]]*$/ { in_block=1; next }
    in_block && /^[^[:space:]]/ { in_block=0 }
    in_block && /^[[:space:]]+enabled:[[:space:]]*false[[:space:]]*$/ { found=1 }
    END { exit found ? 0 : 1 }
  ' "$CONFIG"; then
    exit 0
  fi
fi

# A glossary already exists — nothing to do. Never overwrite human-curated
# content, and never add CONTEXT.md beside a GLOSSARY.md (two glossaries).
if [[ -f "CONTEXT.md" || -f "GLOSSARY.md" || -f "GLOSSARY-MAP.md" ]]; then
  exit 0
fi

# Resolve template path. Prefer $KERBY_DIR; fall back to script-relative.
TEMPLATE=""
if [[ -n "${KERBY_DIR:-}" && -f "$KERBY_DIR/resources/templates/CONTEXT.md.template" ]]; then
  TEMPLATE="$KERBY_DIR/resources/templates/CONTEXT.md.template"
elif [[ -f "$SCRIPT_DIR/../templates/CONTEXT.md.template" ]]; then
  TEMPLATE="$SCRIPT_DIR/../templates/CONTEXT.md.template"
fi

if [[ -n "$TEMPLATE" ]]; then
  cp "$TEMPLATE" "CONTEXT.md"
  echo "=== Domain Glossary Bootstrapped ==="
  echo "Created CONTEXT.md from template."
  echo "Add domain terms as you encounter them. See references/domain-glossary.md."
  echo ""
else
  # Template not found — write a minimal stub so the file exists.
  cat > "CONTEXT.md" <<'EOF'
# Project Context

> Domain glossary and shared language. Use these terms in code, commits, and prose.

## Glossary

<!-- Add entries here as you encounter domain jargon. -->
EOF
  echo "=== Domain Glossary Bootstrapped ==="
  echo "Created CONTEXT.md (template not found; minimal stub used)."
  echo ""
fi

exit 0
