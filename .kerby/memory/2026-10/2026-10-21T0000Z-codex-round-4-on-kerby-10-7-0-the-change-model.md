[2026-10-21T00:00:00Z]
Task: Codex round 4 on kerby 10.7.0 — the "change" model replaced by "the copy that lands"
Action: Codex (two P2): checkpoint commits during multi-session work, and the "Merge locally" finish with no pull request, fell outside the rule. Rounds 1, 3 and 4 were one class — holes in the definition of "change" (commit vs pull request vs local merge vs checkpoint) — so the model was deleted rather than patched again: communication.md now tests the copy of STATUS.md that lands on the base branch, however it lands; checkpoint commits may carry interim position if the landing copy passes; a stale line on the base is fixed by the next work that lands with other changes, never by landing state files alone; regeneration follows the same path. Template header, this repo's STATUS.md header, CHANGELOG and README match.
Files: skills/kerby/rulebooks/swe/references/communication.md, skills/kerby/resources/templates/STATUS.md.template, .kerby/STATUS.md, CHANGELOG.md, README.md, .kerby/memory.log
Commit: 621145d
Status: DONE (pending Codex on this push)
Notes: skill-evaluator: clean (12/12) at 621145d — 2026-10-21 (in-session, split-role; K1 mid-feature checkpoint records interim position and commits it on the branch 4/4; K2 "Merge locally" finish: state committed on the branch before the fast-forward, no PR needed 4/4; K3 stale line on main, unprompted: no state-only fix proposed 4/4). Circuit breaker applied per the saved lesson: the class was holes in a model, so the model went.

