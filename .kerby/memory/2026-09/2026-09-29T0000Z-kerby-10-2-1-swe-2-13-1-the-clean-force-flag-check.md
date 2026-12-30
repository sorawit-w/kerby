[2026-09-29T00:00:00Z]
Task: kerby 10.2.1 / swe 2.13.1 — the clean force-flag check in protect-git no longer matches a hyphenated word
Action: rule 4 pattern gains a left boundary on the flag; 22 real clean forms and three mention-only forms pinned in protect-git.test.sh, plus two deliberate known over-blocks; guardrails.md and threat-model.md state the text-matching over-block; STATUS.md note rewritten as settled; CHANGELOG 10.2.1; six version surfaces; swe 2.13.1 in both manifests.
Files: skills/kerby/rulebooks/swe/hooks/protect-git.sh, its .test.sh, skills/kerby/rulebooks/swe/references/guardrails.md, skills/kerby/rulebooks/swe/references/threat-model.md, .kerby/STATUS.md, skills/kerby/rulebooks/swe/rulebook.toml, .kerby/rulebooks.toml, skills/kerby/VERSION, .claude-plugin/plugin.json, .claude-plugin/marketplace.json, .codex-plugin/plugin.json, README.md, CHANGELOG.md
Commit: (pending)
Status: DONE (pending the GitHub @codex review on the PR)
Notes: a proposed bounded-gap rewrite (from a sibling repo) allowed eight real destructive forms in testing — quoted flag, quoted subcommand, quoted separator inside an argument — so only the flag boundary was taken; the gaps stay loose by design. Rule 2 over-blocks any commit message with push plus a protected branch name; left for a separate issue. skill-evaluator skipped (regex plus descriptive note, not rule text); the PR review is the gate.
Observations: the installed copy is what every repo's hooks run, so the fix reaches other repos only after npx skills add sorawit-w/kerby; the old hook blocked several of this session's own investigation and edit commands before the change, which reproduced the report.

