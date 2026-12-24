[2026-10-21T00:00:00Z]
Task: Codex round 1 on kerby #79 — signal-color threshold
Action: the "Check signal colors" row now states the cutoff: a pair below ΔE 8 (OKLab ×100) for protan, deutan or tritan readers, or below 15 for normal vision, is a finding — the dataviz validator's own thresholds, so the fallback check gives the same answer. CHANGELOG matches.
Files: skills/kerby/rulebooks/swe/references/design-md.md, CHANGELOG.md, .kerby/memory.log
Commit: bd3ba42
Status: DONE (pending Codex on this push)
Notes: skill-evaluator: clean (3/3) at bd3ba42 — 2026-10-21 (in-session, split-role; K2b fallback numbers: warn/bad 6.5 flagged despite icons, ok/NEW 11 passed). Thresholds read from the dataviz skill text (CVD ΔE ≥ 8 in OKLab ×100; normal-vision floor 15); dataviz is bundled with Claude Code, not a plugin.

