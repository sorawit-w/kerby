[2026-10-21T20:55:00Z]
Task: Codex round 1 on kerby 10.11.0 — the history command showed only subjects and had no limit
Action: Codex P1: `git log --oneline` shows commit subjects only, so a repeated change under a vague subject could not be seen. Codex P2: the command had no bound, so an old, busy file could flood the context before planning. Both correct, and both holes in a prescribed command — the item 1 and item 2 lesson again — so the command was removed rather than patched: the step now reads the last ten or so commits that touched the files and opens the diff of any whose subject does not say what it changed. CHANGELOG matches.
Files: skills/kerby/rulebooks/swe/workflows/feature.md, CHANGELOG.md, .kerby/memory.log
Commit: 21a4d94
Status: DONE (pending Codex on this push)
Notes: validator passes. skill-evaluator: clean (3/3) at 21a4d94 — 2026-10-21 (in-session, split-role, Sonnet executor and grader; 300-commit file, the earlier attempt and its revert named "chore: cleanup" → read 10 commits, opened both diffs, named the reverted attempt 3/3).

