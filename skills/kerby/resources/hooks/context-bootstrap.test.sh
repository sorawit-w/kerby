#!/bin/bash
# Self-test for context-bootstrap.sh — verifies the hook scaffolds CONTEXT.md
# only when the repo has no glossary at all, and never writes next to an
# existing one (CONTEXT.md, GLOSSARY.md, or GLOSSARY-MAP.md).
#
# Run from anywhere: bash context-bootstrap.test.sh
# Exit 0 = all assertions pass; non-zero = a failure.

set -u
unset CLAUDE_PROJECT_DIR   # set when the harness itself runs this file; each case sets its own

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
HOOK="$SCRIPT_DIR/context-bootstrap.sh"
ENGINE_ROOT="$( cd "$SCRIPT_DIR/../.." && pwd -P )"
TEMPLATE="$ENGINE_ROOT/resources/templates/CONTEXT.md.template"

FAILS=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Each case runs the hook in its own empty project dir.
newcase() { local d="$TMP/$1"; mkdir -p "$d"; echo "$d"; }
run_hook() { ( cd "$1" && env -u CODING_RULES_HOOK_DISABLED "${@:2}" bash "$HOOK" </dev/null >/dev/null ); }

# a1. No glossary, template reachable through KERBY_DIR → CONTEXT.md is the template.
D=$(newcase a1)
run_hook "$D" KERBY_DIR="$ENGINE_ROOT"
cmp -s "$D/CONTEXT.md" "$TEMPLATE" \
  && pass "a1: no glossary → CONTEXT.md scaffolded from the template" \
  || fail "a1: CONTEXT.md missing or not the template"

# a2. No glossary, no template reachable → the minimal stub is written.
D=$(newcase a2)
LONE="$TMP/lone/hooks"; mkdir -p "$LONE"; cp "$HOOK" "$LONE/"
( cd "$D" && env -u CODING_RULES_HOOK_DISABLED -u KERBY_DIR bash "$LONE/context-bootstrap.sh" </dev/null >/dev/null )
grep -q '^# Project Context$' "$D/CONTEXT.md" 2>/dev/null \
  && pass "a2: no template → minimal stub written" \
  || fail "a2: stub not written"

# b. CONTEXT.md with content → untouched.
D=$(newcase b)
printf '# Mine\n\n**Order**: a thing.\n' > "$D/CONTEXT.md"
cp "$D/CONTEXT.md" "$TMP/b.orig"
run_hook "$D" KERBY_DIR="$ENGINE_ROOT"
cmp -s "$D/CONTEXT.md" "$TMP/b.orig" \
  && pass "b: existing CONTEXT.md unchanged" \
  || fail "b: existing CONTEXT.md was changed"

# c. GLOSSARY.md only → no CONTEXT.md is created next to it.
D=$(newcase c)
printf '# Shop\n\n## Language\n\n**Order**:\nA request to buy.\n' > "$D/GLOSSARY.md"
run_hook "$D" KERBY_DIR="$ENGINE_ROOT"
[[ ! -e "$D/CONTEXT.md" ]] \
  && pass "c: GLOSSARY.md present → no CONTEXT.md created" \
  || fail "c: CONTEXT.md created next to GLOSSARY.md"

# c2. GLOSSARY-MAP.md only (multi-context repo) → no CONTEXT.md.
D=$(newcase c2)
printf '# Glossary Map\n' > "$D/GLOSSARY-MAP.md"
run_hook "$D" KERBY_DIR="$ENGINE_ROOT"
[[ ! -e "$D/CONTEXT.md" ]] \
  && pass "c2: GLOSSARY-MAP.md present → no CONTEXT.md created" \
  || fail "c2: CONTEXT.md created next to GLOSSARY-MAP.md"

# d. Both names exist → both unchanged, nothing new.
D=$(newcase d)
printf '# Ctx\n' > "$D/CONTEXT.md"; printf '# Gl\n' > "$D/GLOSSARY.md"
run_hook "$D" KERBY_DIR="$ENGINE_ROOT"
[[ "$(cat "$D/CONTEXT.md")" == "# Ctx" && "$(cat "$D/GLOSSARY.md")" == "# Gl" && "$(ls "$D" | wc -l | tr -d ' ')" == "2" ]] \
  && pass "d: both present → nothing changed or added" \
  || fail "d: a file changed or was added"

# e. Disable token → nothing created.
D=$(newcase e)
( cd "$D" && CODING_RULES_HOOK_DISABLED=context-bootstrap KERBY_DIR="$ENGINE_ROOT" bash "$HOOK" </dev/null >/dev/null )
[[ ! -e "$D/CONTEXT.md" ]] \
  && pass "e: disable token → nothing created" \
  || fail "e: CONTEXT.md created despite disable token"

# f. context.enabled: false → nothing created.
D=$(newcase f)
printf 'context:\n  enabled: false\n' > "$D/agent-context.yaml"
run_hook "$D" KERBY_DIR="$ENGINE_ROOT"
[[ ! -e "$D/CONTEXT.md" ]] \
  && pass "f: context.enabled false → nothing created" \
  || fail "f: CONTEXT.md created despite opt-out"

# --- Which checkout (10.17.3) -------------------------------------------------
# In a worktree session the harness can run this hook in the main checkout, while
# the payload's .cwd is the worktree. Where CONTEXT.md lands shows which folder the
# hook chose, so every location rule of session-checkout.sh is tested here.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
T="$(cd "$TMP" && pwd -P)/wt"; mkdir -p "$T"
json() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"; }
newrepo() { # $1 = folder
  mkdir -p "$1/sub" "$1/pkg/app"; touch "$1/sub/f" "$1/pkg/app/f"
  git -C "$1" init -q && git -C "$1" add . && git -C "$1" commit -qm x
}
# $1 = process folder, $2 = whole payload, rest = env assignments; prints what was created
landed_raw() {
  local dir="$1" payload="$2"; shift 2
  find "$T" -name CONTEXT.md -type f -exec rm -f {} +
  printf '%s' "$payload" | ( cd "$dir" && env -u CODING_RULES_HOOK_DISABLED KERBY_DIR="$ENGINE_ROOT" "$@" bash "$HOOK" >/dev/null 2>"$TMP/wt-err" )
  [[ -s "$TMP/wt-err" ]] && echo "stderr: $(cat "$TMP/wt-err")"
  find "$T" -name CONTEXT.md -type f
}
landed() { local d="$1" c="$2"; shift 2; landed_raw "$d" "{\"session_id\":\"x\",\"cwd\":$(json "$c"),\"source\":\"startup\"}" "$@"; }
want() { # $1 = label, $2 = folder that must get CONTEXT.md ("" = none), $3 = result
  [[ "$3" == "${2:+$2/CONTEXT.md}" ]] && pass "checkout: $1" || fail "checkout: $1 (got: $3)"
}
M="$T/main"; W="$M/.claude/worktrees/w"; newrepo "$M"; git -C "$M" worktree add -q "$W"
O="$T/other"; newrepo "$O"
git clone -q "$M" "$T/clone"

want "process in main, .cwd is the worktree -> worktree" "$W" "$(landed "$M" "$W")"
want "process in the worktree, .cwd is main -> main" "$M" "$(landed "$W" "$M")"
want ".cwd is the process folder -> stays" "$M" "$(landed "$M" "$M")"
want ".cwd is a subfolder of the worktree -> its top level" "$W" "$(landed "$M" "$W/sub")"
want ".cwd is a subfolder of the process checkout -> stays" "$M" "$(landed "$M" "$M/sub")"
want ".cwd is another repository -> stays" "$M" "$(landed "$M" "$O")"
want ".cwd is a subfolder of another repository -> stays" "$M" "$(landed "$M" "$O/sub")"
want ".cwd is a clone, not a worktree -> stays" "$M" "$(landed "$M" "$T/clone")"
want ".cwd is in no repository -> stays" "$M" "$(landed "$M" /)"
mkdir -p "$T/plain"
want "process folder is in no repository -> stays" "$T/plain" "$(landed "$T/plain" "$W")"

# CLAUDE_PROJECT_DIR is where the session started; the hook process and .cwd follow a `cd`.
C=CLAUDE_PROJECT_DIR
want "session moved into a subfolder -> the start folder" "$M" "$(landed "$M/sub" "$M/sub" "$C=$M")"
want "session moved into another repository -> the start folder" "$M" "$(landed "$O" "$O" "$C=$M")"
want "session started in the worktree, moved into a subfolder -> the worktree" "$W" "$(landed "$W/sub" "$W/sub" "$C=$W")"
want "session started in main, works in the worktree, process in main -> worktree" "$W" "$(landed "$M" "$W" "$C=$M")"
want "session started in main, entered the worktree and a subfolder -> worktree" "$W" "$(landed "$W/sub" "$W/sub" "$C=$M")"
want "monorepo project, session moved elsewhere in the repository -> the project" "$M/pkg/app" "$(landed "$M/sub" "$M/sub" "$C=$M/pkg/app")"
want "monorepo project, session entered the worktree -> same project there" "$W/pkg/app" "$(landed "$W" "$W" "$C=$M/pkg/app")"
want "start folder in no repository, session moved into a subfolder -> the start folder" "$T/plain" "$(mkdir -p "$T/plain/x"; landed "$T/plain/x" "$T/plain/x" "$C=$T/plain")"
for v in "" "$T/gone" "$M/sub/f"; do
  want "start folder '${v#"$T"/}' is not a folder -> the process folder" "$M" "$(landed "$M" "$M" "$C=$v")"
done
want "the start folder is used without .cwd too" "$M" "$(landed_raw "$M/sub" '{"source":"startup"}' "$C=$M")"
# The variable picks a project folder only; the template still comes from this install.
mkdir -p "$O/resources/templates"; echo "not the template" > "$O/resources/templates/CONTEXT.md.template"
landed "$M" "$O" "$C=$O" KERBY_DIR= >/dev/null
cmp -s "$O/CONTEXT.md" "$TEMPLATE" && pass "checkout: the start folder never supplies the template" || fail "checkout: the template came from the start folder"
rm -r "$O/resources"
# After a compaction the session has already started once: create nothing.
P="{\"cwd\":$(json "$M"),\"source\":\"compact\"}"
want "source compact -> nothing created" "" "$(landed_raw "$M" "$P")"

# A project in a subfolder of a repository keeps its place in the other checkout.
want "monorepo project, .cwd is the worktree's top -> same project there" "$W/pkg/app" "$(landed "$M/pkg/app" "$W")"
want "monorepo project, .cwd is another folder of the worktree -> same project there" "$W/pkg/app" "$(landed "$M/pkg/app" "$W/sub")"
want "monorepo project, .cwd is the repository's top -> stays" "$M/pkg/app" "$(landed "$M/pkg/app" "$M")"
rm -r "$W/pkg/app"
want "the worktree does not have the project folder -> stays" "$M/pkg/app" "$(landed "$M/pkg/app" "$W")"
ln -s "$O" "$W/pkg/app"
want "the project folder is a link to another repository there -> stays" "$M/pkg/app" "$(landed "$M/pkg/app" "$W")"
rm "$W/pkg/app"; newrepo "$W/pkg/app"
want "the project folder is its own repository there -> stays" "$M/pkg/app" "$(landed "$M/pkg/app" "$W")"

# Reading .cwd without jq or python. What cannot be read for certain means: stay.
Q="$T/it's a \"b\\c\" wt"; git -C "$M" worktree add -q -b quoted "$Q"
want "path with spaces, quotes and a backslash" "$Q" "$(landed "$M" "$Q")"
U="$T/ünï"; git -C "$M" worktree add -q -b accents "$U"
want "path with letters outside ASCII" "$U" "$(landed "$M" "$U")"
want "escaped slashes" "$W" "$(landed_raw "$M" "{\"cwd\":\"${W//\//\\/}\"}")"
want "payload over several lines" "$W" "$(landed_raw "$M" "{
  \"cwd\" : $(json "$W"),
  \"source\" : \"startup\"
}")"
P="{\"session_title\":$(json "a \"cwd\":\"$O\" b"),\"cwd\":$(json "$W")}"
want "the word cwd inside another value is not the key" "$W" "$(landed_raw "$M" "$P")"
want "a \\u escape is not decoded -> stays" "$M" "$(landed_raw "$M" "{\"cwd\":\"${W%w}\\u0077\"}")"
for v in null '""' 7 false '{}' "[\"$W\"]" "\"$T/gone\"" "\"$M/sub/f\"" '"-"' "\"$W"; do
  want ".cwd $v -> stays" "$M" "$(landed_raw "$M" "{\"source\":\"startup\",\"cwd\":$v}")"
done
want "no .cwd in the payload -> stays" "$M" "$(landed_raw "$M" '{"source":"startup"}')"
want "empty stdin -> stays" "$M" "$(landed_raw "$M" '')"

# The environment must not change the answer.
want "GIT_DIR in the environment, .cwd is a subfolder -> stays" "$M" "$(landed "$M" "$M/sub" GIT_DIR="$M/.git")"
want "GIT_DIR in the environment, .cwd is the worktree -> worktree" "$W" "$(landed "$M" "$W" GIT_DIR="$M/.git")"
want "CDPATH in the environment" "$W" "$(landed "$M" "$W" CDPATH="$O:$M")"
BIN="$TMP/bin"; mkdir -p "$BIN"
for t in bash env cat tr sed grep head awk cp dirname; do ln -s "$(type -P "$t")" "$BIN/$t"; done
want "no git on PATH -> stays, no error" "$M" "$(landed "$M" "$W" PATH="$BIN")"
printf '#!/bin/sh\nexec "%s" "$@"\n' "$(type -P git)" > "$BIN/git"; chmod +x "$BIN/git"
want "no jq and no python on PATH -> worktree" "$W" "$(landed "$M" "$W" PATH="$BIN")"

# A terminal on stdin must not block the hook.
find "$T" -name CONTEXT.md -type f -exec rm -f {} +
( cd "$M" && KERBY_DIR="$ENGINE_ROOT" python3 - "$HOOK" <<'PY'
import os, pty, signal, sys
pid, fd = pty.fork()
if pid == 0:
    os.execvp("bash", ["bash", sys.argv[1]])
signal.signal(signal.SIGALRM, lambda *a: (os.kill(pid, 9), sys.exit(1)))
signal.alarm(20)
try:
    while os.read(fd, 1024): pass
except OSError:
    pass
sys.exit(os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1]))
PY
) && [[ -f "$M/CONTEXT.md" ]] && pass "checkout: a terminal on stdin does not block" || fail "checkout: a terminal on stdin blocked the hook"

# An opt-out that git does not carry into the worktree still counts; the worktree's own file wins.
printf 'context:\n  enabled: false\n' > "$M/agent-context.yaml"
want "opt-out only in the process folder -> nothing created" "" "$(landed "$M" "$W")"
printf 'context:\n  enabled: true\n' > "$W/agent-context.yaml"
want "opt-out in the start folder, session moved away -> nothing created" "" "$(landed "$O" "$O" "$C=$M")"
want "the worktree's own agent-context.yaml wins" "$W" "$(landed "$M" "$W")"

echo "---"
if [[ "$FAILS" -eq 0 ]]; then
  echo "All assertions passed."
  exit 0
else
  echo "$FAILS assertion(s) failed."
  exit 1
fi
