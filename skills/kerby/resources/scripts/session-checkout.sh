#!/bin/bash
# Sourced by the SessionStart hooks (not a hook itself): work in the session's project folder.
#
# The start hooks read and create files relative to the project folder. The harness does
# not always start them there: the hook process can be in the folder of the last `cd`, or
# in the main checkout while the session works in a worktree. Two steps find the folder:
#   1. The start folder: CLAUDE_PROJECT_DIR, where the session started. A `cd` does not
#      change it. Without it, the folder of the hook process.
#   2. When .cwd in the payload is in another checkout of the same repository (same git
#      common directory), the same project folder there: a worktree session.
# .cwd is never used as the folder itself: it can be a subfolder or another repository.
# CLAUDE_PROJECT_DIR chooses only this folder, never where kerby's own files come from.
#
# Runs without jq and python, on bash 3.2. Prints nothing.

# $1 = folder -> its path inside its checkout, the checkout's top level, and the
# repository's shared git directory, one per line; nothing outside a work tree.
# The git variables are unset because an inherited GIT_DIR makes any folder a top level.
checkout_of() (
  unset CDPATH $(git rev-parse --local-env-vars)
  cd -- "$1" && prefix=$(git rev-parse --show-prefix) && top=$(git rev-parse --show-toplevel) &&
    cd -- "$top" && cd -- "$(git rev-parse --git-common-dir)" && printf '%s\n' "$prefix" "$top" "$(pwd -P)"
) 2>/dev/null

enter_session_checkout() { # $1 = the hook's stdin payload; sets START_DIR, may change the folder
  local cwd here there prefix top
  [[ -d "${CLAUDE_PROJECT_DIR:-}" ]] && cd -- "$CLAUDE_PROJECT_DIR" >/dev/null 2>&1
  START_DIR="$PWD"
  # The pattern takes a whole string whose only escapes are \" \\ and \/, so a value with
  # any other escape does not match and step 2 is skipped.
  # shortcut: \uXXXX is not decoded, add it if a harness escapes letters outside ASCII.
  cwd=$(printf '%s' "$1" | tr -d '\r\n' \
    | LC_ALL=C grep -oE '"cwd"[[:space:]]*:[[:space:]]*"([^"\\]|\\["\\/])*"' | head -1 \
    | LC_ALL=C sed 's/^"cwd"[[:space:]]*:[[:space:]]*"//; s/"$//; s/\\\(["\\/]\)/\1/g')
  [[ -d "$cwd" && ! "$cwd" -ef . ]] || return 0
  here=$(checkout_of .); there=$(checkout_of "$cwd")
  [[ -n "$here" && -n "$there" ]] || return 0
  prefix="${here%%$'\n'*}"; there="${there#*$'\n'}"; top="${there%%$'\n'*}"
  # The target must be that folder of that checkout, in this repository: not missing, not
  # a link that leads elsewhere, not a repository of its own.
  if [[ "$(checkout_of "$top/$prefix")" == "$prefix"$'\n'"$top"$'\n'"${here##*$'\n'}" ]]; then
    cd -- "$top/$prefix"
  fi
  return 0
}
