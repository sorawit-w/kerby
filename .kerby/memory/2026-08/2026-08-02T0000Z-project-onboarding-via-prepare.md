[2026-08-02T00:00:00Z]
Task: Project onboarding via prepare
Action: Populated kerby context artifacts from code + git history
Files: agent-context.yaml, CONTEXT.md, .kerby/knowledge/decision-engine-rulebook-split.md, .kerby/knowledge/decision-code-to-swe-rename.md, .kerby/knowledge/decision-engine-independence-zoning.md, .kerby/knowledge/KNOWLEDGE.md, .kerby/STATUS.md
Status: DONE
Notes: Stack = bash (hook enforcers) + python (validator/compat-check) + markdown/toml (rules/manifests), no build manifest. 4 CONTEXT.md glossary terms + module map. 3 confidence:low knowledge candidates drafted from commit history (engine/rulebook split, code→swe rename, engine-independence zoning) — all need human review/promotion. Index regenerated via knowledge-reindex.sh --force.
