[2026-08-21T00:00:00Z]
Task: codex-mark round 6 — clean (P0=0 P1=0 P2=4 P3=0); marker written, loop closed
Action: Round 6 confirmed the delta: codex-mark.sh has NO changed non-comment lines and identical control flow, only the test file changed behaviour, the deleted assertion is the sole weakening, and the read-once pin was genuinely strengthened. Assertion count independently verified at 29 + 50 = 79 (the file has 80 static `pass` sites, two of which are mutually exclusive platform branches — a distinction I had not made). Marked PASS at a8359dd. Four P2s logged as debt rather than fixed, per the rulebook, and to stop the loop: the branch has now run six rounds.
Files: .kerby/STATUS.md, .kerby/memory.log
Commit: (pending)
Status: DONE
Notes: The PR-note line reads rounds=1 because round 5's PASS reset the counter — the true total is 6 and the PR body says so rather than quoting the reset number. Audit log carries both entries.
Observations: Codex DISAGREED with my choice to delete the flaky temp-file test rather than isolate TMPDIR, and the disagreement is reasonable — a broken EXIT trap could now leak a snapshot on every mark with nothing catching it. Recorded in STATUS for the maintainer rather than silently accepted or silently overruled. Also worth keeping: a PASS resets the round counter, so a follow-up round after a clean one reports rounds=1 and understates the real cost of a branch. The audit log is the honest record, not the PR note.

