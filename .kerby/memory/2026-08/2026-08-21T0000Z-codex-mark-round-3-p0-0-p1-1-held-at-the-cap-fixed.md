[2026-08-21T00:00:00Z]
Task: codex-mark round 3 — P0=0 P1=1 -> HELD at the cap; fixed the P1 anyway
Action: Round 3 confirmed the digest binding, the ordering, the empty/8MiB digest parity, exit-7 behaviour and the lock's no-deadlock property. One P1 remained and it was in code I added in round 2: `trap '...' EXIT INT TERM` releases the lock but does NOT stop sh — the handler runs and the next statement resumes, so a SIGTERM during codex-mark released the lock and carried on hashing, parsing and marking unserialized. Reproduced exactly (printed "continued-after-term", rc=0). Fixed: separate handlers that exit (130/143), plus a `held` flag so a signal in the window between mkdir and the flag strands the lock rather than removing one this process may not own — the safe direction, and the same reasoning codex-run.py applies to its own acquire. Three regression pins added, including one asserting the real script's trap shape. Also corrected doc drift: CHANGELOG/README/pr-workflow still described the superseded inode binding, and the "teed log" ceiling note predated the completion record.
Files: codex-review/scripts/codex-mark.{sh,test.sh}, references/pr-workflow.md, codex-review/README.md, CHANGELOG.md, README.md
Commit: (pending)
Status: BLOCKED — HELD at the 3-round cap, awaiting the maintainer
Notes: Round budget exhausted. The fix above is UNREVIEWED. P0 went 1 -> 0 -> 0 and P1 went 0 -> 4 -> 1, so this converged; the last finding was a five-line signal-handling flaw, not a design problem.
Observations: Codex emitted a `skipped:` line in its own review output — the forced artifact PR #55 added to BOOTSTRAP is being picked up by the reviewer reading this repo's rules. First evidence that rule is landing outside the sessions that authored it.

