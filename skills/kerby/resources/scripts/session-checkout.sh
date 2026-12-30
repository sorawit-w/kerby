#!/bin/bash
# Sourced by the SessionStart hooks (not a hook itself): start in the session's checkout.
#
# In a worktree session the harness can run hooks in the main checkout, while the
# payload's .cwd is the worktree. The start hooks read and create files relative to the
# project folder, and .cwd alone is not that folder: it can be a subfolder after a `cd`
# that persists, or another repository. So the hook moves to the same project folder in
# .cwd's checkout, and only between checkouts of one repository (same git common
# directory). In every other case it stays where it was started.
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

enter_session_checkout() { # $1 = the hook's stdin payload
  local cwd here there prefix top
  # The pattern takes a whole string whose only escapes are \" \\ and \/, so a value with
  # any other escape does not match and the hook stays.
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
