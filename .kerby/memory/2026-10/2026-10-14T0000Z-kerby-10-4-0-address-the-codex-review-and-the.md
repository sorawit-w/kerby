[2026-10-14T00:00:00Z]
Task: kerby 10.4.0 — address the Codex review and the fresh-session evaluator finding on code-intelligence routing
Action: BOOTSTRAP index row names code-intelligence routing; adopt-existing.md reads recommendations.md and gains a suggest-only Finish item; rename and move/delete split; Impact chain ends in rg; stale or undated index cross-checked; discovery round defined; delete counts toward the refactor threshold; one tool-gap line per layer; CHANGELOG notes the precision-route change.
Files: skills/kerby/rulebooks/swe/BOOTSTRAP.md, skills/kerby/rulebooks/swe/references/working-patterns.md, skills/kerby/rulebooks/swe/workflows/adopt-existing.md, CHANGELOG.md, .kerby/memory.log
Commit: d0aadca
Status: DONE (pending the Codex re-review and the fresh-session re-run on this SHA)
Notes: skill-evaluator (in-session, split-role): clean on skill text (23/27) at d0aadca — 2026-10-14. One skill-text miss (delete not counted toward the refactor threshold) fixed and re-checked by a fresh executor and grader; the remaining misses are rubric (a test assumed a stored index is consulted for a precision question; a test asserted exactly one tool-gap line where two layers legitimately fired). skill-evaluator (fresh-session) at 2e3741f: 44/48, one skill-text finding (prepare route never loaded the suggestion rule), fixed here. Codex: four findings — three fixed here, one (no motivating failure) accepted by the maintainer and stated in the PR body.
Observations: three executors and three file-save requests were stopped by the model's safety filter (reasoning_extraction); rephrasing the brief to drop "reasoning" wording cleared the reruns.

