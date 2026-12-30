[2026-10-21T00:00:00Z]
Task: Codex round 7 on kerby 10.7.0 — second dropped STATUS.md dependency
Action: Codex (P2): the refresh also dropped the sibling-cleanup row's dependency on refreshing the installed copy. Restored as "row 4". Same class as round 5 (a dependency lost while rewriting the queue), so every row's dependency cell was compared against main: none other was lost; the only removed row is the shipped status-guard release.
Files: .kerby/STATUS.md, .kerby/memory.log
Commit: b739772
Status: DONE (pending Codex on this push)
Notes: On this machine the dependency is already met (installed copy is past the codex-review removal), but STATUS.md is read on other machines. No rule text changed.

