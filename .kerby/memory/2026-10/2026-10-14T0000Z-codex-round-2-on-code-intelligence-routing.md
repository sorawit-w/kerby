[2026-10-14T00:00:00Z]
Task: Codex round 2 on code-intelligence routing — refactor gap threshold matches the operation
Action: the refactor tool-gap threshold now fires when a rename, move or delete was done by hand because no connected tool could do that operation; a rename tool does not count for a move or delete.
Files: skills/kerby/rulebooks/swe/references/working-patterns.md, .kerby/memory.log
Commit: (pending)
Status: DONE (pending the fresh-session re-run on this SHA and Codex)
Notes: skill-evaluator (in-session, split-role): clean (5/5) on the changed line — move with a rename-only Serena connected: no rename tool used, usages found first, typecheck after, `tool gap: Refactor` reported. Codex's other round-2 comment (fresh-session gate on the fixed tree) is the re-run already in progress.

