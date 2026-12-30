[2026-09-04T00:00:00Z]
Task: engine 9.27.0 — hook registration survives an install that moves (PR 1 of 2 from the rule-audit discussion)
Action: added resources/scripts/hook-launcher.sh (+ test) and the ~/.claude/kerby/install-root pointer; SessionStart heartbeat; skills/kerby/VERSION as sixth parity surface; load engine line + offline update advisory; check-updates engine row; SKILL.md install/status/hooks/uninstall doctrine for launcher-form and legacy entries; docs and CHANGELOG
Files: skills/kerby/SKILL.md, skills/kerby/VERSION, skills/kerby/resources/scripts/hook-launcher.sh, hook-launcher.test.sh, skills/kerby/resources/hooks/session-start-context.sh, session-start-context.test.sh, skills/kerby/resources/references/hooks.md, skills/kerby/README.md, scripts/check-skill-compat.py, README.md, CHANGELOG.md, .claude-plugin/plugin.json, .claude-plugin/marketplace.json, .codex-plugin/plugin.json
Commit: 2190097
Status: DONE (pending Codex review)
Notes: fail-open-visibly chosen for every tier (user decision). Heartbeat root is the script's own location, not the pointer. External rulebook enforcers stay bare-path. PowerShell launcher twin out of scope. PR 2 (swe 2.12.0: § Accuracy docs clause, context7 registry row, case table in Expected Outcomes) follows.
Observations: this repo's .claude/settings.local.json and .git/hooks/pre-commit still point at the vanished ~/.claude/skills/kerby; the git hook printed "scanner missing — NOT scanning this commit" on 2190097. check-skill-compat.py has no test of its own (pre-existing). Test counts: hook-launcher 18, session-start-context 20.

