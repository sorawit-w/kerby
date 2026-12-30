[2026-12-09T08:20:00Z]
Task: Codex round 1 on kerby 10.15.0 — a non-ASCII knowledge entry name skipped the check
Action: Codex (P2): the fast exit read `git diff --cached --name-only` without -z, so git's quoting of a non-ASCII name (".kerby/knowledge/caf\303\251.md") failed the path regex and the check skipped in both doors. Correct. The fast exit now reads NUL-delimited paths, like the materialize loop already did. Test-first: the café case failed in both doors before the fix.
Files: skills/kerby/rulebooks/swe/hooks/knowledge-index-check.sh, skills/kerby/rulebooks/swe/hooks/knowledge-index-check.test.sh, CHANGELOG.md, .kerby/memory.log
Commit: (this commit)
Status: DONE (pending Codex on this push)
Notes: knowledge-index-check.test.sh 52 assertions pass; check-hook-disable-tier and status-provenance-check tests pass.
