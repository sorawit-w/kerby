[2026-08-21T00:00:00Z]
Task: PR D rebased onto main after PR C merged
Action: Rebased fix/install-root-locator onto main. Two conflicts: README (two regions — the protect-env verdict quote, where main's newer text wins, and the release line) and .kerby/memory.log (first real append-vs-append conflict since that file became tracked). Resolved memory.log by the rule PR C shipped: keep both sides, and `git diff --numstat` against main reported additions=7 deletions=0. Also widened the locator's step 3 before review: it named only two paths and there is a third real one (a plugin install at ~/.claude/plugins/*/kerby/skills/kerby), and the paths are existence checks, not Glob patterns — a Glob rooted at cwd can never reach a home-directory install, which the OLD text nevertheless claimed as a common location.
Files: skills/kerby/SKILL.md, CHANGELOG.md, README.md, .kerby/memory.log, 3 plugin manifests
Commit: (pending)
Status: DONE
Notes: First rebase attempt was botched — a regex that grabbed the first conflict region overwrote the protect-env verdict quote inside a code fence with the release line. Aborted the rebase rather than patching the bad resolution, then redid it with a per-region handler that decides by content.
Observations: The append-only conflict rule worked on its first real use, and the deletions-must-be-zero check is what proved it rather than eyeballing the file.
