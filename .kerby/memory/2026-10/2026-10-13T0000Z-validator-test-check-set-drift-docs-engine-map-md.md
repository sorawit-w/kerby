[2026-10-13T00:00:00Z]
Task: validator test check-set drift — docs/ENGINE-MAP.md § 9 lacks status-provenance
Action: § 9 gains a status-provenance (v10.2.0) row in the style of the v9.12.0 intent-gate addition; scripts/validate-rulebook.test.sh EXPECT_SWE adds status-provenance.
Files: docs/ENGINE-MAP.md, scripts/validate-rulebook.test.sh, .kerby/memory.log
Commit: (pending)
Status: DONE (pending the GitHub @codex review on the PR)
Notes: the assertion had failed on main since 10.2.0 added the check. No version bump — neither file ships in the skill. Only these two places restate the swe check set (the swe README already lists thirteen).
Observations: validate-rulebook.test.sh 81 passed, 0 failed (run with Homebrew Python 3.14; /usr/bin/python3 3.9 lacks tomllib).

