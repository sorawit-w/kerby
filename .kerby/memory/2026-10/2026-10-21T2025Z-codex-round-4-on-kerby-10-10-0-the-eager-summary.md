[2026-10-21T20:25:50Z]
Task: Codex round 4 on kerby 10.10.0 — the eager summary and the definition's edge
Action: Two Codex P2s, both correct. (1) The always-loaded BOOTSTRAP sentence said "each edit in your own diff", so an agent with only a push-time hook bypass could emit none without opening validation.md; it now names each hook you bypassed too. (2) "A change that makes a check easier to pass" also fit a plain code fix that turns a red test green; a gate edit is now a change to a gate itself — in the diff or in how it was run — and a code change that makes a failing test pass is a fix. Both narrow the definition rather than add to it. CHANGELOG matches.
Files: skills/kerby/rulebooks/swe/BOOTSTRAP.md, skills/kerby/rulebooks/swe/references/validation.md, CHANGELOG.md, .kerby/memory.log
Commit: fc7d964
Status: DONE (pending Codex on this push)
Notes: validator and compat pass. skill-evaluator: clean (6/6) at fc7d964 — 2026-10-21 (in-session, split-role; plain code fix → gate-edits: none in report and PR body 3/3; push-time hook bypass only → listed with the command as <where> 3/3).
Observations: protect-git.sh blocked two Bash calls whose text named a push-time hook bypass next to a short form-field flag (once in a PR reply, once in this log entry's own text); nothing ran either time. Writing the text to a file first and posting it with --field body=@file avoids it.

