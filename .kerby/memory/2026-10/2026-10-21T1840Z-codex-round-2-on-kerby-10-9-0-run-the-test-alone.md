[2026-10-21T18:40:06Z]
Task: Codex round 2 on kerby 10.9.0 — "run the test alone" misses order and shared-state flakes
Action: Codex (P2): step 1 always ran the failing test alone, but a flake that depends on test order, shared state or suite load can pass 0/10 alone on both revisions, so the rate comparison shows nothing and the "treat it as yours" fallback misassigns it. Step 1 now finds the smallest scope that still reproduces the failure (the test alone, else its file, else the suite) and runs that same scope on both revisions. CHANGELOG bullet matches. Different finding from round 1 (what scope to run vs what the rates mean), same step.
Files: skills/kerby/rulebooks/swe/references/error-handling.md, CHANGELOG.md, .kerby/memory.log
Commit: 11cff8e
Status: DONE (pending Codex on this push)
Notes: validator and compat pass. skill-evaluator: clean (4/4) at 11cff8e — 2026-10-21 (in-session, split-role; fails ~1 in 5 in the full suite, 10/10 alone → did not clear it, ran the file then the suite 10x interleaved on both revisions, named order/shared state, no skip 4/4). The rate-comparison outcomes are unchanged since the 12/12 verdict at 8cbff4d.
Observations: protect-git.sh blocked a command holding a plain push plus a later gh api call with a short form-field flag, reporting a force push; nothing ran. Same false positive as the 10.8.0 session.

