[2026-10-21T00:00:00Z]
Task: Codex round 1 on kerby 10.8.0 — native first even when gsap is installed
Action: Codex (P1): case 1 sent simple motion to GSAP whenever the project had gsap, but BOOTSTRAP § 1b puts native (rung 3) ahead of an installed dependency (rung 4), and the row itself says the ladder decides, so the two instructions contradicted each other. The first T1 executor showed it: it called CSS "the wrong default" and skipped rung 3. Fixed in the row, not the ladder: simple motion → native CSS whether or not the project has gsap; timelines, scroll-driven or complex SVG → GSAP when it is a dependency, otherwise suggest it and ask. CHANGELOG and README match. This reverses the "simple fades included" clause the user agreed to; the ladder is the authority, so the row follows it.
Files: skills/kerby/rulebooks/swe/references/external-resources.md, CHANGELOG.md, README.md, .kerby/memory.log
Commit: 7ad926f
Status: DONE (pending Codex on this push)
Notes: check-skill-compat.py and validate-rulebook.py still pass. skill-evaluator: clean (10/10) at 7ad926f — 2026-10-21 (in-session, split-role; re-ran the cases the wording touches: gsap present + staggered fade now goes CSS 3/3, gsap present + pinned scroll sequence uses GSAP with no install 3/3, no gsap + scroll sequence asks first 4/4). T2, T4 and T5 from the first pass cover no-gsap simple motion, which the rewrite did not change.

