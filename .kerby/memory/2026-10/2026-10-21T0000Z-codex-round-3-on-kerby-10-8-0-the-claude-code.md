[2026-10-21T00:00:00Z]
Task: Codex round 3 on kerby 10.8.0 — the Claude Code install step
Action: Codex (P2): the row's Claude Code command only added the marketplace, which registers a catalog and installs no skill. Checked greensock/gsap-skills' own .claude-plugin/marketplace.json: marketplace "gsap-skills", one plugin "gsap-skills". The Install cell now reads `/plugin marketplace add greensock/gsap-skills && /plugin install gsap-skills@gsap-skills`, the same two-step form as the modern-web-guidance row.
Files: skills/kerby/rulebooks/swe/references/external-resources.md, .kerby/memory.log
Commit: 91c5d95
Status: DONE (pending Codex on this push)
Notes: validator passes. skill-evaluator not re-run: the change is an install command string, not a directive, threshold or trigger, so the 9/9 verdict at 14c43a1 still covers every decision the row asks the agent to make. Different finding class from rounds 1–2 (install mechanics, not ladder order).

