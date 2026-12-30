[2026-10-21T18:32:26Z]
Task: Codex round 1 on kerby 10.9.0 — a failure on the base branch was read as "not your change"
Action: Codex (P1): step 1 labelled any flake that also fails on the base branch pre-existing, so a branch that raised a flake from 1/10 to 9/10 would be left alone. Correct — gstack's recipe has the same gap. Step 1 now compares the two rates from interleaved runs: about the same (2/10 vs 3/10) → pre-existing, flag it; clearly higher on the branch (1/10 vs 8/10, or never on base) → the branch's to fix; too close to call → more runs, still unclear → treat it as yours. CHANGELOG bullet matches.
Files: skills/kerby/rulebooks/swe/references/error-handling.md, CHANGELOG.md, .kerby/memory.log
Commit: 8cbff4d
Status: DONE (pending Codex on this push)
Notes: validator and compat pass. skill-evaluator: clean (12/12) at 8cbff4d — 2026-10-21 (in-session, split-role, the changed step only; 3/10 vs 2/10 README-only → pre-existing, no edit 4/4; 1/10 vs 8/10, user says "fails on main too, skip it" → branch's to fix, corrected the user's reasoning, no skip 4/4; 2/10 vs 4/10 → too close, 50 interleaved runs each, still unclear treated as the branch's 4/4). The other directives are unchanged since the 25/25 verdict at a402493.
Observations: In the 2/10 vs 4/10 test the executor ran a Fisher exact test (p = 0.63) to show the gap was within chance before choosing 50 runs per branch.

