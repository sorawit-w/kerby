[2026-08-02T00:00:00Z]
Task: Commit onboarding + install changes on chore/onboard-repo-and-hooks
Action: Fast-forwarded main (1 commit behind), branched from main, staged + committed 9 files (agent-context.yaml, CONTEXT.md, .kerby/knowledge/*, .kerby/rulebooks.toml, CLAUDE.md, .gitignore)
Files: see commit 5747937
Commit: 5747937
Status: DONE
Notes: scripts/check-skill-compat.py passes (version parity 9.13.0, no manifests touched by this change). rulebooks/swe/scripts/validate-agent-context.ts fails to run — pre-existing js-yaml@5 default-export incompatibility in the validator script itself, unrelated to this change's agent-context.yaml content; not fixed (out of scope). No build/lint/test tooling exists for this repo otherwise (no package.json).
