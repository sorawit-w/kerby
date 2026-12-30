#!/bin/bash
# STATUS.md holds position, never provenance.
#
# `.kerby/STATUS.md` answers "where do things stand". It must NOT restate a fact
# that already has an authority: a version (the manifests), a commit or review
# SHA (git), or a working branch (`git branch --show-current`). A second copy one
# tier below its authority can only drift — which is exactly what happened: a
# STATUS.md shipped naming a release two patch versions behind what the release
# manifests said, written from memory an hour after the author bumped them.
#
# This guard asserts an ABSENCE, so it matches shapes, not phrasings. That is why
# it is mechanically checkable where the commit-time gate-tier rule is not (see
# `skills/kerby/CLAUDE.md` — "guard a constant, not a sentence"): there is no
# wording a status-file author writes without thinking that defeats a semver
# pattern.
#
# Run: bash skills/kerby/rulebooks/swe/scripts/check-status-provenance.sh [file]
# Default file: .kerby/STATUS.md relative to the current directory.
# EXIT 0 HAS EXACTLY ONE CASE: the file was a regular file, was opened, read, and
# stated no version
# and no SHA-shaped token. Every other outcome is non-zero — a token was found;
# the file could not be opened for ANY reason, absence included; or the scan
# itself could not run (no `awk`, a failed `mktemp`, an interpreter error). The
# last group matters: those exits are neither a hit nor an open failure, and a
# contract naming only the first two would be another claim wider than the code.
# There is no SKIP and no third *passing* state; see ONE PRECONDITION, THEN THE
# OPEN below for why absence is not special-cased — it is rejected by the
# regular-file precondition, before any open is attempted. Exit 0 says nothing about branch
# names — see below.
#
# WHAT IT MATCHES — four things, all unambiguous shapes:
#   version  a whole dotted token of exactly three parts, optional `v` prefix
#   sha      a whole hex token 6-40 chars containing BOTH a digit and a hex letter
#   pr       a `PR` token (either case) + optional space or `#` + digits: `PR 7552`,
#            `PR#7552`, `pr 12` — never `APR 2026`, `PRs`, or a `PR` with no number
#   issue    a `#` immediately followed by digits ONLY: `#54`, `#1234` — an issue or
#            pull-request reference, whose authority is the tracker and the commit
#            message (v2.13.0: PR numbers left STATUS.md by decision; a completed PR
#            is history, and history has a home already)
#
# WHY THERE IS NO BRANCH CHECK. There was one, through three designs and three
# review rounds, and it never converged:
#   1. an unanchored regex        -> matched the `fix` inside "prefix/name"
#   2. word boundary + path-shape -> missed `branch=feature/x`, fired on
#      rejection                     `docs/README`, skipped git-valid `fix/v2.1`
#   3. keyed on a "branch" label  -> missed `Working on feature/x now.` and a
#                                    `| Git ref |` field, fired on "Review branch
#                                    policy, then edit docs/README"
# Each design fixed the cited cases and produced new ones, because the question
# is undecidable from the text: `docs/README` is a valid branch name AND a common
# file path, and no pattern separates them. This is exactly the case
# `skills/kerby/CLAUDE.md` names — "ask what the guard extracts; if the answer is
# a phrasing, don't" — and the reason its predecessor guard was deleted rather
# than sharpened. A guard that under-matches is worse than no guard: it turns
# *nobody checked* into *the check passed*.
#
# The branch field is already deleted from the STATUS.md template, so the failure
# this would have caught is structurally prevented rather than merely detected.
# A branch name written into a hand-edited STATUS.md is left to the rule text
# (`references/communication.md` § Status Tracking) and to review — the same
# place the wrong-`Phase`-sentence residual already sits.
#
# CEILINGS — stated rather than papered over. The PASS message is worded to
# match these, so it never claims more than the guard checks:
#   - It says NOTHING about branch names. See above.
#   - It cannot catch a wrong `Phase` SENTENCE. "Shipped" when nothing shipped is
#     prose, and prose is what the doctrine says not to guard. The independent
#     review covers that residual.
#   - A hex token with no digit ("defaced") or no letter ("123456") is not
#     matched — those two exclusions are what keep English words and ordinary
#     numbers from firing. The cost is a SHA abbreviation that happens to be all
#     letters or all digits. Bounded: a seven-character abbreviation contains
#     both about 96% of the time, and a full-length SHA effectively always.
#     Deliberate — both false-positive classes are frequent in a status file and
#     these misses are not.
#   - A four-part version ("1.2.3.4") is not matched. That shape is exactly what
#     separates an IP address from a semver, and this repo ships semver.
#   - `#` plus digits ONLY is a PR/issue reference even at six digits, although
#     `#123456` is also a valid CSS colour. The mirror of the 8-digit RGBA trade
#     below: a status file names issues far more often than all-digit colours,
#     and a visible false positive beats a silent miss. A hyphenated `PR-7552`
#     is not matched — that shape is a branch-name habit, and branch names are
#     deliberately not guarded (above).
#   - `#` plus exactly 3, 4 or 6 hex digits is treated as a CSS colour and
#     skipped. 3 and 4 cost nothing. SIX is genuinely ambiguous — `#1a2b3c` is
#     both a valid colour and a valid short SHA — and is resolved in favour of the
#     colour, because a status file carries brand colours far more often than
#     `#`-prefixed short SHAs. A SHA written as `#` plus 7-40 hex digits is
#     caught, eight included: eight is an ordinary git abbreviation, so exempting it as
#     RGBA hid a real SHA. The cost is that an 8-digit RGBA literal reads as a
#     SHA — a visible false positive, which this guard prefers to a silent miss.
#     (A five-digit run is not exempted either, but passes anyway: it is below the
#     six-character SHA minimum, so nothing was ever going to match it.)

set -u

FILE="${1:-.kerby/STATUS.md}"

FAILS=0
pass() { echo "PASS: $1"; }
fail() { echo "FAIL: $1"; FAILS=$((FAILS + 1)); }

finish() {
  echo "---"
  if [[ "$FAILS" -eq 0 ]]; then
    echo "All assertions passed."
    exit 0
  fi
  echo "$FAILS assertion(s) failed."
  exit 1
}

# ONE PRECONDITION, THEN THE OPEN. The path must be a regular file; everything
# else about it is left to the open. There is deliberately no attempt to classify
# WHY a path is unavailable — no "does it exist", no parent-permission probe. Four fail-opens on this branch all came from a
# predicate that answered two questions at once, with the silent answer winning:
# `! -f` folded absent with not-a-regular-file; `! -e` folded absent with
# cannot-be-stat'd; a parent check missed a locked GRANDPARENT and a path long
# enough to break `dirname`. Each fix answered the question more carefully and
# was wrong again, because "prove this path is absent" is unbounded — every
# ancestor, every resolution failure, every path-length limit is another way to
# fail to observe something that is really there.
#
# So that question is removed rather than answered. The one test that remains is
# bounded and has a single answer: a regular file, or not. Absence lands in "not",
# alongside a directory and a dangling symlink, and they are reported identically.
# (The precondition is not optional. Opening a DIRECTORY succeeds on Linux and
# macOS; only the scanner erroring afterwards stopped it, and whether it errors is
# implementation-specific — mawk can exit 0 having read nothing.) Then open the
# file; if the open succeeds, scan it; if it does not, exit 1. Absence is no longer
# a special case — it is one of the many ways the PRECONDITION can fail, alongside
# a directory and a dangling symlink, and all of them are reported the same way. That costs a caller who legitimately has
# no STATUS.md yet a non-zero exit, which is the deliberate trade: this guard's
# whole purpose is to never report a pass on something it did not read, and a
# loud "I could not read it" is the honest answer to every case at once.

# A REGULAR FILE IS THE ONLY THING WORTH OPENING, and this test is bounded in a
# way the deleted absence-classification was not: every branch below fails closed,
# so there is no "which kind of missing is this" question to get wrong. Absence
# lands here too and is reported like any other non-regular path.
#
# It is not redundant with the open. Opening a DIRECTORY succeeds on Linux and on
# macOS; what stops it is the scanner erroring on the read, and whether it does is
# implementation-specific — BSD awk reports an i/o error, mawk can exit 0 having
# read nothing, which leaves the capture empty and indistinguishable from a clean
# file. Relying on that was a fail-open on any host with mawk.
if [[ ! -f "$FILE" ]]; then
  fail "$FILE is not a regular file that can be scanned — it was NOT scanned"
  echo "      (a directory, a device, a dangling symlink, or nothing there at all;" >&2
  echo "      if this project has no .kerby/STATUS.md yet, that is fine — this check" >&2
  echo "      does not apply until the file exists)" >&2
  finish
fi

ERRFILE=$(mktemp) || { echo "FAIL: cannot create a temp file"; exit 1; }
trap 'rm -f "$ERRFILE"' EXIT

# The brace group's stderr is captured too, so a failure of the redirect itself —
# which happens BEFORE awk runs, and would otherwise print past the capture — is
# reported rather than lost.
HITS=$( { awk '
  # A whole-token test everywhere. Matching a bare pattern anywhere inside a line
  # is what made the first version read 127.0.0.1 as a semver and the "fix" inside
  # "prefix/name" as a branch.
  function strip(s) {                       # drop surrounding markup/punctuation
    gsub(/^[^A-Za-z0-9_\/.-]+|[^A-Za-z0-9_\/.-]+$/, "", s)
    gsub(/^\.+|\.+$/, "", s)                # leading ellipsis, trailing full stop
    return s
  }
  {
    line = $0

    # --- version: whole dotted token, exactly three parts.
    nv = split(line, vt, /[^0-9A-Za-z.]+/)
    for (i = 1; i <= nv; i++) {
      t = strip(vt[i])
      if (t ~ /^[vV]?[0-9]+\.[0-9]+\.[0-9]+$/)
        printf "%d\tversion\t%s\n", NR, t
    }

    # --- pr / issue number: tracker identity. Tested on the RAW line, before the
    # colour blanking below, because `#1234` and `#123456` are exactly the shapes
    # that blanking removes. `#` + digits ONLY — a hex letter makes it a colour or
    # a SHA, which the passes below decide.
    np = split(line, pt, /[^0-9A-Za-z#]+/)
    for (i = 1; i <= np; i++) {
      t = pt[i]
      if (t ~ /^#[0-9]+$/)
        printf "%d\tPR/issue number\t%s\n", NR, t
    }
    # `PR` (either case) + optional space or `#` + digits, bounded on both sides by
    # a non-letter: `PR 7552`, `PR#7552`, `pr 12` match; `APR 2026`, `PRs`, `PR-less`
    # and a `PR` with no number do not. The line is padded with a space on each
    # side so the boundary classes need no `^`/`$` inside a group (BSD awk).
    rest = " " line " "
    while (match(rest, /[^A-Za-z][Pp][Rr] ?#?[0-9]+[^0-9A-Za-z]/)) {
      t = substr(rest, RSTART, RLENGTH)
      gsub(/^[^Pp]+|[^0-9]+$/, "", t)
      printf "%d\tpull-request number\t%s\n", NR, t
      rest = substr(rest, RSTART + RLENGTH - 1)
    }

    # Blank CSS colour shapes before tokenising: `#` plus exactly 3, 4 or 6 hex
    # digits. Blanking every `#`-hex run would let a SHA written as `#1a2b3c7`
    # escape, which is plausible shorthand. 3 and 4 are below the SHA minimum and
    # cost nothing. 6 is genuinely ambiguous and is resolved in favour of the
    # colour, because a status file carries brand colours far more often than
    # `#`-prefixed short SHAs.
    # EIGHT IS NOT EXEMPT, though 8-digit RGBA is valid CSS: eight is an ordinary
    # git abbreviation length, so exempting it hid a real SHA. An RGBA literal is
    # therefore a false positive here — visible and fixable, which is the trade
    # this guard makes everywhere over a silent miss.
    # The repeats are written out: some mawk versions read `{6}` as plain text.
    shaline = line
    gsub(/#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]([^0-9a-fA-F]|$)/, " ", shaline)
    gsub(/#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]?([^0-9a-fA-F]|$)/, " ", shaline)

    # --- sha: hex token, 6-40 chars, containing BOTH a digit and a hex letter.
    # The digit keeps English words spelled in hex letters out ("defaced"); the
    # letter keeps ordinary numbers out ("Milestone 123456"). Both classes are
    # frequent in a status file, so both are excluded. See the header for what
    # this misses.
    n = split(shaline, tok, /[^0-9A-Za-z]+/)
    for (i = 1; i <= n; i++) {
      t = tok[i]
      if (length(t) >= 6 && length(t) <= 40 && t ~ /^[0-9a-fA-F]+$/ \
          && t ~ /[0-9]/ && t ~ /[a-fA-F]/)
        printf "%d\tsha\t%s\n", NR, t
    }

    # There is deliberately NO branch check here. See the header.
    # Input arrives by REDIRECT, never as an awk operand: an operand named `-`
    # is read as stdin and one containing `=` as a variable assignment, so both
    # would scan nothing and exit 0 on a file that does exist.
  }
' < "$FILE" ; } 2>"$ERRFILE" )
scan_status=$?

if [[ "$scan_status" -ne 0 ]]; then
  fail "$FILE was NOT scanned (exit $scan_status): $(tr '\n' ' ' < "$ERRFILE")"
  echo "      If this project simply has no .kerby/STATUS.md yet, that is fine — this" >&2
  echo "      check does not apply until the file exists. It reports non-zero rather" >&2
  echo "      than passing, because it cannot tell 'absent' from 'there but unreadable'." >&2
  finish
fi

if [[ -z "$HITS" ]]; then
  pass "$FILE states no version, no SHA-shaped hex token, and no PR or issue number (branch names are not checked — see this script's header)"
else
  while IFS=$'\t' read -r ln kind tokentext; do
    [[ -n "$ln" ]] || continue
    fail "$FILE:$ln states a $kind ('$tokentext') — that fact's authority is elsewhere"
  done <<< "$HITS"
fi

finish
