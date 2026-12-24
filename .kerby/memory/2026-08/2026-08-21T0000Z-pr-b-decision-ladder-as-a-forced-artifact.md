[2026-08-21T00:00:00Z]
Task: PR B — decision ladder as a forced artifact
Action: Added two forced lines to BOOTSTRAP § 1b (`rung:` with the § 2.5 grade line, `skipped:` in the final report), wired § 2.5 emission block and § 4 Output Discipline, scoped the plan opt-out so it waives the plan but not the forced lines.
Files: skills/kerby/rulebooks/swe/BOOTSTRAP.md, swe/rulebook.toml, CHANGELOG.md, README.md, 3 plugin manifests
Commit: cf79d7d
Status: DONE
Notes: Named it `rung:` not `ladder:` (plan said `ladder:`) — § 2.5 already calls the complexity table a ladder, so `ladder:` under `complexity:` would read as the same scale. Split the emission across two points rather than both up front: `rung:` is a design-time decision, `skipped:` is only knowable after implementing, which matches ponytail's own output pattern.
Observations: check-plan-gate-parity.sh still passes — the new text has no digits in the `≥ N` / `default N` shapes its extractors match. Only BOOTSTRAP.md restates the grade-line emission, so no cross-file sweep was needed.
