# Changelog

All notable changes to `kerby` are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/); versioning is semver.

## [10.17.3] — 2026-12-30

**swe 2.28.3 — the rules come back after a compaction, also when the session had moved into a subfolder.** The session start hooks worked in the folder of the last `cd`. After a compaction there, they found no `.kerby/rulebooks.lock`, and the session went on without its rules. Sometimes they also created `CONTEXT.md` and `.kerby/knowledge/` in the subfolder, or showed the state of another repository. In a desktop worktree session they stood in the main checkout instead. A guard who follows you around does not guard the gate.

- **The start hooks go to the project folder first** — `session-start-context.sh`, `context-bootstrap.sh` and `knowledge-bootstrap.sh` start from `CLAUDE_PROJECT_DIR`, the folder where the session started, and not from the folder of the last `cd`. When the session works in another checkout of the same repository, they move to the same project folder there, and one line names it. Without the variable, they start where the harness puts them, as before.
- **No rule is lost between two checkouts** — git usually ignores the lock, so a new worktree has none, and the hook then reads the one of the start folder. When the locks of these folders select different rulebooks, the rules of all of them come back. An opt-out in `agent-context.yaml` also counts from the start folder.
- **After a compaction, the bootstrap hooks create nothing** — the session has already started once.
- **After `/cd` to another project** — the rules of both projects come back, but `STATUS.md` and the log are still those of the project where the session started.
- **On Debian and other systems with an old mawk** — a CSS color such as `#1a2b3c` in `STATUS.md` no longer counts as a SHA, which could block a correct commit.
- **`.env.example` advice that passes the gate** (`project-entry.md`) — the recommended comment spelled a key prefix out, and kerby's own secret scan blocked it when no scanner was installed. The comment now describes the prefix in words.
- **Small corrections** — a `ROADMAP.md` item that is still `[!]` stays `[!]` when its implementation plan completes. `protect-env` says that it does not resolve relative paths; it still refuses them. `knowledge-index-check.sh` and the threat model name limits that were missing there.
- **Two fake keys are gone from the skill files** — security scanners reported a secret in kerby. They were an example and a test value, never real keys.

**If your project ignores `CONTEXT.md` or all of `.kerby/`:** a worktree now gets its own copies, and session start no longer shows the main checkout's state there.

## [10.17.2] — 2026-12-30

**base 1.3.2, swe 2.28.2 — the commit checks now look at the checkout where the command runs.** In a worktree session the harness can start hooks in the main checkout while the command runs in the worktree. The checks read the main checkout. So `protect-git` refused a correct commit on a feature branch, because the main checkout was on `main`. The secret scan did worse: it read the wrong index, found nothing, and let a staged key through. A gate that watches the wrong door is not a gate.

- **Five hooks read `.cwd` from the tool call** — `pre-commit-check.sh`, `protect-git.sh`, `hollow-test-check.sh`, `knowledge-index-check.sh` and `status-provenance-check.sh` start there, so a relative `cd` or `-C` in the command starts there too. When `.cwd` is missing, empty or not a directory, they stay in the process directory as before. What they block, the override, and the git `pre-commit` path are unchanged.
- **A finished `ROADMAP.md` item that is still `[!]` stays `[!]`** (`roadmap.md`, and the finish step of the feature workflow) until the developer says that the block is gone. `error-handling.md` now points to the same rule where it tells an agent to write `BLOCKERS.md`.
- **`kerby compact-status`** — an answer removes a question for a human only when it settles that question. "Not sure, ask someone else" does not.

**If you work in worktrees:** update the installed copy. Until then, a commit made from a worktree session may be scanned in the wrong checkout.

## [10.17.1] — 2026-12-30

**swe 2.28.1 — a blocker goes when the developer says so, not when it looks finished.** In a test of ordinary feature work, an agent took a blocker out of `.kerby/STATUS.md` because a price list had arrived. Most of the prices were missing. `kerby compact-status` already left that decision to the developer; normal work did not.

- **Only the developer removes a blocker** (`references/communication.md` § Status Tracking), in `STATUS.md`, `BLOCKERS.md` or `ROADMAP.md`. An agent that sees progress keeps the blocker, words it so that it is true, and tells the developer. When the developer says that it is resolved, that is enough. `project-entry.md`, `roadmap.md` and the feature workflow had their own versions of this and now point there.
- **`kerby compact-status`** — always saves a copy outside the repository when git does not have the current text, and gives its path. A blocker that looks resolved is reworded so that it is true. An answer to a question for a human removes the question, and a lasting decision in that answer gets a proposed place. After the write, the PR numbers, versions and SHAs that rewording took out are listed for the next log entry.
- **The `migrate-log` offer in `kerby load`** — a "no" is saved from the project root, so a session in a subfolder no longer saves it under the wrong name. `load` promises not to ask again only when the answer was really saved.

## [10.17.0] — 2026-12-30

**swe 2.28.0 — a status file that grew into a history book gets cut back to the current position.** Every session is told to read `.kerby/STATUS.md`. Three real ones had reached about 28,000, 21,000 and 8,000 tokens, most of it finished work, and every session paid for it again. The rules already said position only. Nothing measured the file, and nobody deletes a thousand lines without knowing what is in them.

- **New engine command `kerby compact-status`** (`resources/commands/compact-status.md`) — rewrites the file by the note at the top of the status template, and by the stricter rules of a loaded rulebook when there are any. Every removed line is listed with one reason: finished, history, false now, or moved. A blocker, a question for a human, a line that cannot be checked, and a decision or open work with a proposed new home stay in the draft until the developer says otherwise. The draft on screen is exactly what a plain `y` writes. It does not commit.
- **`migrate-log` is an engine command: `kerby migrate-log`.** The log and `STATUS.md` are engine state, so the commands that maintain them work with any rulebook, and with none. The body is now `resources/commands/migrate-log.md` and the script `resources/scripts/migrate-log.sh`. What the command does is unchanged, except that an untracked `.kerby/rulebooks.lock`, which `load` writes, no longer counts as uncommitted work.
- **`kerby load` offers the move.** In a project that has only a `memory.log`, it asks one question after the load is confirmed. A yes starts `migrate-log`, which still shows its report and asks before it changes a file. A no is saved for that project on that machine (`~/.claude/kerby/migrate-log-declined`), shared by every worktree of the clone, and never written to the repository; a bare `uninstall` offers to delete it. The question is not asked in CI, by `reload`, in a session where nobody can answer, or where `migrate-log` would stop at once: outside git, or with uncommitted changes. New `resources/scripts/migrate-offer.sh`, with its test.
- **A size hint at session start** (`resources/hooks/session-start-context.sh`) — one line with the size when `STATUS.md` is over 8,000 bytes. It names the command; it never cuts.
- **`migrate-log` in a subfolder** — the advice to keep an ignored log private named a path that did not work when `.kerby/` is not at the repository root. It now carries the folder, and the test follows the advice word for word.
- **The merged-entry check** (`communication.md` § Session Logging) allows an edit that the developer confirmed, which the rule above it already allowed.
- **`skill-authoring` 1.2.2** — the README names the tree hash instead of a commit SHA, and `record-the-verdict` gives the command for a staged `SKILL.md` at the repository root.
- **`protect-git.test.sh`** no longer depends on the branch of the checkout it runs from. It failed on `main`.

**If you used `kerby swe migrate-log`:** that longer form is gone. Use `kerby migrate-log`.

**If you wrote a rulebook:** `migrate-log` and `compact-status` are reserved names now. A rulebook that declares either as a command fails validation (E13) and does not load until the command is renamed.

## [10.16.0] — 2026-12-25

**swe 2.27.0 — one log entry per change, one file per entry.** Every branch appended to the end of `.kerby/memory.log`, so every branch fought over the same last line: in a team repository with two remotes, the file was in conflict in 31 of 38 conflicted merges. It was noisy too. This repository had 131 entries for 30 commits on `main`, about half of them review rounds, and session start spent about 1,065 tokens to show two of them. A log nobody can merge and nobody can scan is not evidence. It is a queue.

- **The new format** (`references/communication.md` § Session Logging, the only place that defines it) — `.kerby/memory/<YYYY-MM>/<YYYY-MM-DDTHHMMZ>-<slug>.md`. One entry per change, written before the final commit, updated while the branch is open, never edited after it lands. The fields are `Task`, `Action`, `Evidence`, `Status` (`IN PROGRESS`, `DONE`, `BLOCKED`), `Notes` and an optional `Observations`. `Files` and `Commit` are gone because git knows both. Two branches now add two files, and git has nothing to argue about.
- **The task loop has no log step** — implement → check → commit → repeat, in `BOOTSTRAP.md`, the workflows and the diagram. The clean-tree gates stay.
- **State is written before the commit everywhere** — the shutdown path in `context-management.md` and the session-end list in `implementation-planning.md` still wrote after it.
- **Session start lists ten changes** (`resources/hooks/session-start-context.sh`) — newest first by name, with the status when it is not `DONE`, then the newest entry up to 1,600 characters. Names with another shape and symbolic links are skipped, and all of it stays behind `DATA>`.
- **New command `kerby swe migrate-log`** — moves an old log into the folder. The first run only reports. It stops when a fetched branch has entries that `HEAD` lacks, and it deletes the log only after the new files are proven equal to it byte for byte. It does not commit. New `scripts/migrate-log.sh`, with its test.
- **`base` 1.3.1, `skill-authoring` 1.2.1** — `.kerby/memory/**` is named as untrusted input, and an evaluator verdict is tied to a tree hash in every place it is recorded, because a squash merge leaves branch commit SHAs pointing at nothing.

**If your project still has a `memory.log`:** nothing moves until you say so. The file stays in use, with the same new rules: one entry per change, the new fields, written before the final commit. A branch may edit its own entry; everything above it stays as it is. Session start prints it as before.

**Before a team migrates:** update kerby on every machine first. An older kerby does not know the folder and keeps appending to the old log. An old branch that does so after the migration gets a visible conflict in all but the shortest logs; keep the deletion and move its entry into a file of its own.

## [10.15.0] — 2026-12-09

**swe 2.26.0 — a stale knowledge index is refused at commit time.** `KNOWLEDGE.md` kept showing as modified at the start of a session, before any work. The SessionStart service rebuilds its AUTO-INDEX block and writes the file when the result differs, so an edit there meant a stale index had already been committed: an entry added or renamed without a reindex, or a line added by hand that was not in sorted order or not in the generated form. The fix catches it at the commit that causes it. Moving the reindex to post-commit was rejected because it leaves the same unstaged edit, and auto-staging was rejected because it changes a commit without the author seeing it.

- **New check `knowledge-index-fresh`** (swe, `severity = "block"`, so tier `recommended`) — **`hooks/knowledge-index-check.sh`** runs only when a commit touches a top-level `.kerby/knowledge/*.md` file. It copies the **staged** entries into a temp dir, rebuilds the index there, and blocks when the staged `KNOWLEDGE.md` differs. The message shows the difference and the fix (`knowledge-reindex.sh --force`, then `git add .kerby/knowledge/KNOWLEDGE.md`), or only the `git add` when the working-tree copy is already current. It never writes or stages anything. Two doors like `status-provenance`: the PreToolUse Bash hook and git's `pre-commit` (`git_hook`). The working tree is never compared, so an index that is stale only in the working tree does not block. It honors the builder's opt-outs (`knowledge.enabled: false`, no AUTO-INDEX markers) and fails open with a message when the builder cannot run. New `knowledge-index-check.test.sh` (52 assertions), written first.
- **`resources/hooks/knowledge-reindex.sh --print`** — prints the regenerated `KNOWLEDGE.md` and writes nothing (exit 3 when it would skip). The check uses it, so the commit-time check and the SessionStart reindex share one index builder. `--force` and the post-commit mode are unchanged.
- **Docs** — `resources/references/hooks.md` (the SessionStart reindex, git pre-commit and post-commit sections), `rulebooks/swe/references/hooks.md`, `references/knowledge-management.md` (the post-commit bullet no longer claims the index lands in the same commit), `references/threat-model.md`, the hook table in `skills/kerby/README.md`, `rulebooks/swe/README.md` and `docs/ENGINE-MAP.md`.
- **`scripts/check-hook-disable-tier.test.sh`** — its hard-coded hook count was 11 and had been failing since `status-provenance` made it 12; it is now 13.

## [10.14.0] — 2026-11-20

**swe 2.25.0 — three ideas absorbed from mattpocock/skills.** Matt renamed his glossary `CONTEXT.md` → `GLOSSARY.md` (upstream `d80fa0f`), and his setup skill now offers to `git mv` the old file. kerby's SessionStart hook only looked for `CONTEXT.md`, so after that move it recreated an empty one: two glossaries, and the agent reading the empty one. The installed copy of his skills now uses the new name, so this could happen at the next glossary write.

- **`resources/hooks/context-bootstrap.sh`** — a glossary is now `CONTEXT.md`, `GLOSSARY.md` or `GLOSSARY-MAP.md`; the hook scaffolds `CONTEXT.md` only when none exists, and never writes beside one. New `context-bootstrap.test.sh` (8 cases); the two Matt-named cases failed before the fix.
- **`references/domain-glossary.md` § File name** — the single authority: either name is the glossary, a `GLOSSARY.md` is edited in its own format, and a leftover unedited `CONTEXT.md` template beside one is offered for deletion once. `BOOTSTRAP.md` § 2, the `prepare` workflow (`workflows/adopt-existing.md`) and the engine's readiness nudge (`SKILL.md`) accept either name; `prepare` no longer adds template markers or a module map to a `GLOSSARY.md`.
- **`references/sub-agent-delegation.md` rule 7** — a reviewer sub-agent (the QA agent, a blind lens) starts with a fresh context, never one that inherits this conversation; a forked reviewer carries the author's reasoning. Implementers are unaffected. `references/validation.md` points the QA stage at it.
- **`references/validation.md` § What Counts as Evidence** — two more fakes are not passes: an expected value recomputed the way the code computes it, and a test that only asserts internal calls or call counts. Both stay agent-judged; the `hollow-test-heuristic` gap string and the audit's hollow-test row list them too.
- **`NOTICE`** credits `mattpocock/skills`; its `external-resources.md` row now names the current skills.

## [10.13.1] — 2026-10-21

**swe 2.24.1 — the force-push guard reads each command on its own.** `protect-git.sh` matched a force push across the whole command line, so a `-f` belonging to a later command blocked a safe push: `git push origin feat/x && gh api … -f body=…` was refused as a force push. The same whole-line match also let a lease in one command excuse `-f` in another (`git push --force-with-lease … && git push -f …` passed).

- **`hooks/protect-git.sh` check 1** — the force-push match now runs once per command segment, split by the shared tokenizer, but only when splitting cannot lose a flag: the line has no `(`, backtick or `<<`, and every segment that mentions `git push` starts with `git` itself. Any other line — a substitution, function, alias, variable, heredoc, `sudo` or `bash -c` — is matched as a whole, exactly as before. Inside a segment the match is as loose as before, and a line continuation now joins the flag to its push. A first version split every line and let `git push $(true; printf -- -f) …` through, because the tokenizer does not nest substitutions (Codex review). The fix is a rule about when to trust the split, not more shell grammar, so every form of that hole falls back to the old match.
- **`hooks/protect-git.test.sh`** — three safe commands that were blocked now pass; fourteen force-push forms are pinned as blocked, two of which slipped through before; three over-blocks are pinned.
- **`references/threat-model.md`** — the force-push row says where the match now stops.

## [10.13.0] — 2026-10-21

**swe 2.24.0 — a failure row says what the user sees.** The plan's case table required a failure row but not what anyone experiences when it happens, so a failure that is swallowed — no error shown, no log, no handling — could be planned as a row and still ship silent.

- **`feature.md` § 3 case table** — a failure row's `expected` says what the user or caller sees: an error message, a status, a retry, a log line. If the answer is nothing, the silent failure is a gap: handle it, or ask the developer whether to leave it and wait for the answer before building that path. The wait applies even below grade 7 — there the plan does not otherwise wait for approval, so a gap only "named in the plan" would ship before anyone accepted it (Codex review). The rule lives in the case table, so it applies wherever the table does: at or above `plan_threshold`.

Adapted from gstack's engineering-plan review (`garrytan/gstack`, MIT, `plan-eng-review`), which treats a failure with no test, no handling and no visible effect as a critical gap.

## [10.12.0] — 2026-10-21

**swe 2.23.0 — "needs a human" is a claim until something shows it.** The When Stuck row for something outside the agent's control filed a `DEVELOPER_TODO.md` entry with no evidence, so "I don't have access to X" or "this needs a key" could reach the developer without the agent ever trying.

- **`BOOTSTRAP.md` § 5** — before filing it, show what makes it so: the exact error, the doc line, or a check you ran, never an assumption.
- **`communication.md` § Developer TODO List** — the entry template gains an **Evidence** field.

Adapted from gstack's evidence directive (`garrytan/gstack`, MIT): probe before asking or blocking.

## [10.11.0] — 2026-10-21

**swe 2.22.0 — a reverted attempt is a finding, not a surprise.** Nothing asked the agent to look at a file's history before planning a change to it, so it could re-propose an approach that had already been tried and reverted. `git log` appeared only in debugging, and only to find what changed recently.

- **`feature.md` § 3 step 2** — identifying the affected files now includes reading their recent history — the last ten or so commits that touched each of them, opening the diff and message of any commit whose subject alone does not tell what was tried and why it did not last (a revert and the commit it undid, the same change made more than once, a vague subject). An earlier attempt that did not last is a finding for the plan: say how the approach deals with the reason it failed, or choose another.
- **`debugging.md` step 1** — reads the same bounded history, diffs included; an earlier fix that did not last means an earlier attempt failed; find out why before trying it again.
- **Why the step names a principle, not a list.** Three review rounds each found one more kind of commit the list of "which diffs to open" missed (a vague subject; a clear-subject revert; the same change made twice with no revert). The step now says what to look for — any commit whose subject alone does not tell what was tried and why it did not last — and keeps the cases as examples.

Adapted from gstack's engineering-plan review (`garrytan/gstack`, MIT, `plan-eng-review`), which checks file history for reverts before a plan is accepted.

## [10.10.0] — 2026-10-21

**swe 2.21.0 — every weakened check is named in the report.** Nothing made the agent report its own skips, suppressions, raised timeouts, lowered thresholds or `--no-verify`; weakened tests were looked for only in the periodic `audit`, and a coordinator skipped reading a sub-agent's changes whenever its report was green.

- **A forced `gate-edits:` line.** Every report of a change, and its PR body, carries `gate-edits: <where — what was relaxed — why> | none`, `<where>` being the file:line or, for a bypassed hook, the command that was run. `validation.md` § Gate Edits defines a gate edit as a change to a gate itself, in the diff or in how it was run — a code change that makes a failing test pass is a fix, not a gate edit — a test deleted, skipped or focused; an assertion or expected value loosened; a limit loosened (a timeout, retry or tolerance raised, a minimum such as coverage lowered); a snapshot regenerated; a suppression; a config change that weakens a check; a hook bypassed (`--no-verify` on a commit or a push, `HUSKY=0`, `SKIP=`) — and builds the line from the whole diff and the commands the agent ran. The test is the direction: a change that makes a check harder to pass is never a gate edit. The section asks one question of each: does it silence the failure the gate exists to catch, or is it justified by something the agent can show? One it cannot justify is not its to make. One it can still goes in the line, because the developer accepts a weakened gate. Adapted from gstack's Gate Integrity check (`garrytan/gstack`, MIT, `review/gate-integrity.md`); its detector is not adopted.
- **A sub-agent's gate edits are always read.** `sub-agent-delegation.md` rule 2 still skips re-running gates on a green report, but the coordinator now reads the sub-agent's `gate-edits:` line and searches its whole diff for gate edits whatever the report says — a suppression can sit in any source file. Its commands are checked only where the platform keeps its transcript; elsewhere the coordinator says `(sub-agent commands not inspected)` rather than pass the sub-agent's `none` on as checked.
- The line is waived on the `investigate` route like `rung:` and `skipped:`, is not waived by a plan opt-out, and the one-site lint suppression from 10.9.0 is now named in it.

## [10.9.0] — 2026-10-21

**swe 2.20.0 — a flaky test gets its cause found, never a skip; lint config changes need the developer.** `error-handling.md` told the agent to skip or retry a flaky test (`test.skip("flaky test — TODO…")`) and, after a few lint failures, to disable the rule or edit `biome.json` on its own. Three other rules already said the opposite: a skipped test is not a pass (`validation.md`), lint rules are not changed unilaterally (`guardrails.md` § What NOT to Do), and a linter is proved wrong before it is disabled (`working-patterns.md` § Anti-Rationalization). The reference now agrees with them.

- **Flaky tests: place it, name it, prove it, fix it.** Compare how often *this* failure happens — not the run failing for any reason — on the branch and at its branch point, measured the same way on both (the smallest scope that reproduces it, at least 10 interleaved runs a side, the branch point in its own clean checkout with its own dependencies). About the same is pre-existing: it goes to the developer, not into a skip, and the procedure ends there. Clearly higher on the branch is the branch's to fix, because a failure at the branch point shows only that the failure existed, not that the change left it alone. Too close to call means more runs, then treat it as yours. Then name what it depends on (timing, order, shared state, clock, network, resource limit), make it fail every time for that cause, and fix the cause in the code or the test's isolation — never its threshold. An unknown cause at the end of the budget is BLOCKED; quarantining is the developer's call. Adapted from gstack's flake recipe (`garrytan/gstack`, MIT, `investigate/sections/flake.md`).
- **Why the placing step states requirements, not commands.** Seven review rounds each found one more gap in a step-by-step version of it — a base-branch failure read as "not yours", the test run alone, a dirty checkout, a zero-failure shortcut, an attached worktree, missing dependencies, the base tip instead of the branch point, any failure counted instead of this one. Each fix added a clause. The step now says what must be true and leaves the run count to `validation.md` and the checkout mechanics to `git-worktrees.md`.
- **Lint: one site with proof, or ask.** A single-site suppression needs a reason showing the rule is wrong there and is named in the report. A rule wrong for many files becomes a proposal to the developer, not a config edit.
- **Correcting a test's assertion now points at the intent gate first**, so "wrong assertion" cannot become a way around it.

## [10.8.0] — 2026-10-21

**swe 2.19.0 — the official GSAP skills join the resource list, and the project decides when GSAP is used.** `external-resources.md` gains a `greensock/gsap-skills` row: eight MIT skills that teach correct GSAP code, including cleanup on unmount and `gsap.matchMedia()` for `prefers-reduced-motion`. The skill's own text tells the agent to recommend GSAP whenever no animation library is named, which conflicts with the decision ladder (native first, ask before a new dependency). Skills are installed per machine and dependencies belong to the repo, so letting the skill decide would add `gsap` on one laptop and use CSS on another for the same task.

- **The decision ladder chooses the library, exactly as for any other package — never the installed skill.** The row does not restate the ladder; it names the one thing the skill gets wrong (its default) and points at the ladder as the authority. The skill is suggested once GSAP is the library: the project already depends on `gsap`, or the developer approved adding it. Three review rounds found three copies of the ladder that each skipped a rung — a simple/complex motion split that skipped native for fades, a scroll branch that skipped CSS scroll-driven animations, and an "otherwise add gsap" that skipped other installed motion libraries — so the copy was removed rather than patched a fourth time.
- **Installing the skill installs nothing in the project.** GSAP code needs the `gsap` package; the row says so.

## [10.7.0] — 2026-10-21

**swe 2.18.0 — STATUS.md is tested as the copy that lands.** The rule listed phrases STATUS.md must not hold (`in review`, `PR open`, `merged`). Agents kept writing phrases the list did not name, such as "not released" or a Next Up row for shipping the change itself. Those lines were true when committed and false once the PR merged, and the agent then offered a separate PR just to fix one line.

- **One test replaces the list.** Every line must still be true the moment the file lands on the base branch. The phrases stay as examples of the test, not as the rule, because no list and no guard can match every phrasing. The work's own ship step is not a Next Up row; the work after it is. Checkpoint commits along the way may carry interim position, as long as the copy that lands passes. The Phase example is now `Hardening — rate limits`, since `Review — rate-limit fix` failed the same test.
- **No landing project state alone.** A line that is already false on the base branch is fixed by the next work that lands there with other changes, never by landing `STATUS.md` or `memory.log` alone, and never by proposing that unprompted. State-only commits are fine on a branch whose other work lands with them, by pull request or local merge. Post-merge regeneration happens before landing: bring the moved base into the branch and regenerate there; a hybrid that reached the base anyway is fixed like any other stale line. An explicit user request to land a state-only fix overrides the rule.
- **The STATUS.md template header states the test**, so an agent editing the file reads it there too.

## [10.6.0] — 2026-10-21

**swe 2.17.0 — the render verifier uses a mode that exists, and signal colors are checked as a set.** 10.5.0 named `screenwright`'s "checks only" as the verifier, with its fix loop off. screenwright had no such mode: every mode painted and ran a fix loop, dark mode was checked only when declared, and print was not checked at all. agent-skills 5.9.0 adds a read-only **mode V** (verify-only) to screenwright — one pass over axe in light and dark, desktop and phone width, the 320px reflow check and print, returning findings without edits. `design-md.md` § Design skills and the `external-resources.md` screenwright row now name mode V, and say its other modes are not the verifier.

- **Check signal colors (new row).** When the work touches colors, the status and accent colors are checked together, in light and dark, for color-blind separation; a pair below ΔE 8 (OKLab ×100) for protan, deutan or tritan readers, or below 15 for normal vision, goes back to the author as a finding — the same thresholds the `dataviz` validator uses, so the fallback check gives the same answer. Today's pick is the `dataviz` skill's palette validator; without it, any color-blind simulation that reports ΔE does the job. Evidence: on job-scout's report, the warn amber (#a14a07) and bad red (#b91c1c) were ΔE 0.6 apart for deutan readers (target 8), and impeccable, taste-skill, screenwright and axe had all passed that palette, because none of them checks a set of signal colors together.

## [10.5.0] — 2026-10-20

**swe 2.16.0 — design work finds the spec and splits the design skills by job.** Four design skills redesigned the same job-scout report from one brief. None found the project's spec, because it was `docs/report-design.md`, not a root `DESIGN.md`, and the swe rules looked only at the root too. All four reached the same fix once they found the file themselves.

- **The spec is found in another folder or under another name.** BOOTSTRAP § 2 item 7 tells UI work with no root `DESIGN.md` to look further before inventing tokens. `design-md.md` § Location now covers a `DESIGN.md` in another folder and a Markdown file in DESIGN.md format under any name (YAML design tokens such as `colors:` and `typography:`). Any spec found outside the root, even just one, is named and the developer is asked which governs the UI being changed; the agent does not judge coverage from a folder or a name. A spec that covers the whole repo is suggested for the root; a package's own spec stays in its package. "The spec" is defined once as the file Location selects, and every `DESIGN.md` rule (authority, editing safety, the lint and export commands), HTML export, the audit report and onboarding (`recommendations.md`) use it. The `version` key is not part of the test, because the spec marks it optional.
- **One skill changes a surface.** A new § Design skills names three jobs: make the change (`impeccable`), check the direction read-only (`taste-skill`'s `inspect.mjs` and `lint.mjs`), and verify the render after the last edit (`screenwright`'s axe, screenshots and print checks, with its fix loop off so it never edits the author's surface). The skill is given the spec's path, because most design skills look only for a root `DESIGN.md`. An explicit developer ask beats a skill's house rule. The skill names are today's picks; a missing one is replaced by what is installed, with the same split.
- **No spec yet.** A new UI tries `brand-workshop`, then `impeccable document` (seed mode), then asks the developer and suggests installing `impeccable`. An existing UI goes straight to `impeccable document` (scan mode), because `brand-workshop` declines to document a brand that already exists. A platform's built-in way to write a `DESIGN.md` may be suggested alongside. `impeccable init` is not the route: it writes `PRODUCT.md`, not a design spec.
- **`ui-ux-pro-max` is no longer recommended.** Its design-system output did not fit app or report surfaces (a landing-page funnel, web fonts and GSAP that the report's CSP blocks). Its catalog row, its routing in `recommendations.md` and `design-md.md`, and the "Combining DESIGN.md with ui-ux-pro-max" block are removed. The `taste-skill` row no longer describes dials the default skill does not have; `screenwright` gains a catalog row.

## [10.4.0] — 2026-10-14

**swe 2.15.0 — code-intelligence tools are routed by the question.** `working-patterns.md` routed only between a JetBrains MCP and a code-graph MCP. It said nothing about LSP plugins, Serena or Graphify, and nothing about what to do when the right tool is missing.

- **One table, six layers.** § Code-Intelligence Routing maps a question to a layer — diagnostics, precision, refactor, discovery, impact, comprehension — and each layer to a best-to-fallback chain that ends in plain `rg` and reading. It replaces the JetBrains-vs-code-graph block; that block's routes and its tie-breaker are kept. Two tie-breakers join it: compiler output, tests and builds beat every index, and a stored index is checked against recent commits before it is trusted.
- **A missing tool never stops the task.** Mid-task the agent does not ask; it uses the best tool it has. If the gap cost the task something real (a rename across 3+ files with no refactor tool, discovery that took 3+ rounds, shared-code impact with no impact tool), the report carries one `tool gap:` line. Install suggestions happen once, at onboarding, in the existing `recommendations.md` format, and nothing installs without an explicit yes. § IDE-Aware Tools' "fall back silently" sentence now points here, so the two sections agree.
- **Reachable where it applies.** The BOOTSTRAP reference index names code-intelligence routing, so routes that do not read `working-patterns.md` can find it; `adopt-existing.md` (the `prepare` route) now reads `recommendations.md` and ends with a suggest-only Finish item, because its pre-reads never loaded the onboarding suggestion and its ring-fence forbids installing. Rename and move/delete are separate rows: a rename tool does neither of the others, so a move or delete finds every usage first.
- **One route changed on purpose.** The old block sent plain symbol search to the code-graph MCP when no IDE MCP was connected. "Where is X defined, who uses X?" now goes IDE MCP → LSP / Serena → `rg`, because a stored index loses to a live search on a symbol; the code-graph MCP stays the Discovery and Impact route. In the in-session audit an executor with a stale SocratiCode index connected took `rg` for a precision question and found the caller the index had missed.
- **Nothing is stored.** An earlier draft recorded declined tools in `agent-context.yaml`. That file is committed and shared by the team, and a tool decline is one developer's choice; suggesting only at onboarding made the record unnecessary.
- **Registry.** `external-resources.md` gains rows for Claude Code LSP plugins (terminal sessions only; the language-server binary is a separate install) and Serena (tool names vary by version). Its note asking for this rule to be generalized now says the routing section is that generalization. `recommendations.md` gains one onboarding signal row.

## [10.3.0] — 2026-10-09

**swe 2.14.0 — the STATUS.md check holds however the commit is typed.** In a sibling repo an agent committed a STATUS.md naming a branch, a pull-request number and a review state. The commit-time guard was registered and never ran: it acted only when the command text started with `git commit`, and every commit there started `cd /path/to/repo; git add … && git commit`. Two doors now cover each other's holes.

- **The pre-command door sees chained commits.** It recognises `git … commit` with the subcommand in position — after `;`, `&`, `|`, `(` or `$(`, with global options such as `-C <dir>` and `-c k=v` allowed between `git` and `commit`. `git log --grep commit` and `echo "git commit"` are not commits. It still scans both copies of STATUS.md once it decides a commit is happening. It reads text and scans the repo it runs in, so a wrapper (`env`, `bash -c`), a git alias, or a `-C` target in another repo is left to the git door; the header and the manifest `gap` say so.
- **A git door.** `status-provenance-check.sh --git-hook` runs as git's own `pre-commit`, where git hands it the real index. It scans the staged STATUS.md only when the commit adds or changes it, uses no `jq` (a GUI git client runs hooks with `/usr/bin:/bin`), and fails open on stderr when its guard is missing. `git commit --no-verify` skips it; the pre-command door still sees that.
- **One git pre-commit file runs every `git_hook` check.** Git runs one `pre-commit`, so install Phase 3 now writes one kerby-managed file that runs every in-scope check declaring `git_hook = "pre-commit"`: install-owned checks first, the floor's secret scan leading, then approved externals. The marker lists the ids. The first blocking check stops the commit; a missing launcher or scanner fails open for its own checks and never ends the file early. Phase 3 stays one answer for the whole file, so a check declined in Phase 2 still runs there. An older one-check file carries the marker and is upgraded through the existing diff-and-rewrite path; a scoped `uninstall` re-renders the file without that rulebook's checks.
- **A `git_hook` check id must be a slug.** The hook's marker lists ids comma-separated and scoped uninstall reads it back, so an external check id like `lint,fast` would read as two. The validator now rejects a non-slug id on any check declaring `git_hook` (E09); ids on other checks are unchanged.
- **Tested.** Eight chained and prefixed command shapes block, and four non-commits that mention `commit` pass; the same eight failed against the old anchor. Real-git commits cover the git door, including the first commit of a fresh repo, `--amend`, no `jq` on `PATH`, a deleted file and a missing guard. The chained file is tested with stub scripts for order, first-block-wins and every fail-open.

## [10.2.2] — 2026-10-05

**swe 2.13.2 — the README's check count matches the manifest.** The swe README said "Eleven checks: five hook-backed", then named six hook-backed checks and five prose gates. `rulebook.toml` declares thirteen: seven code checks and six prose checks. The two added since the count was written — `status-provenance` (2.13.0) and `intent-gate-on-behavior-change` — were missing from the list.

- **Documentation only.** The README now says thirteen, and names all seven hook-backed and all six prose checks. No rule, hook or manifest field changed beyond the version.
- **Checked against the manifest.** A one-off comparison of the README's ids with the `[[check]]` ids in `rulebook.toml` matches 7 of 7 and 6 of 6.

## [10.2.1] — 2026-09-29

**swe 2.13.1 — `protect-git` stops reading a hyphenated word as a force flag.** A Bash call that only mentioned a filename was blocked as a forced clean: the flag pattern had no left boundary, so `-profile` inside `business-profile-form.tsx` counted as `-f`. The report was right, and it reproduced while investigating it.

- **One boundary, nothing else.** A real short flag always starts a word, so the flag must now follow a character that is not a letter, digit, `_` or `-`. A log line, an `echo`, and a commit message that name the words are allowed. Every real spelling stays blocked: bundled and separate flags, `--force`, `-C`/`-c` globals, `sudo`, `bash -c "…"`, an env prefix, a quoted flag or subcommand, and a path or pattern holding `;`, `&` or `|`.
- **The proposed rewrite was not taken.** A tighter pattern that also bounded the gap between the words allowed eight real destructive forms in testing — a quoted flag, a quoted subcommand, and a quoted `;`, `&` or `|` in an argument — because it demanded a bare space and could not cross a quoted separator. The gaps stay loose by design: over-blocking is the safe direction for a data-loss guard, and telling a mention from a command needs a shell parser, which is the class of fix that took many review rounds elsewhere.
- **The remaining over-blocks are written down and pinned.** `guardrails.md` and `threat-model.md` say the hook reads the command as text. The test asserts two known over-blocks as blocks (a pipe to `grep … -f`, and a commit message that has `push` and `main`), so making one precise is a visible decision. The commit-message case (rule 2) is the most likely to hit real work and is not fixed here.
- **Tested first.** The three new allow cases failed before the change and pass after; 22 real forms are pinned as blocks, eight of them the bypass forms above.

## [10.2.0] — 2026-09-16

**swe 2.13.0 — the status file is checked at commit time, and the history carries no footprint.** The provenance guard has existed since 2.11.3 and nothing ran it: a STATUS.md naming a pull-request number, "awaiting review" and a SHA shipped in a sibling repo with the prose rule in force, after a compaction had summarized the rule away (10.1.0 closes that gap for the rules; this closes it for the file). A prose rule cannot hold through that. A commit-time check on the staged file can, and the shapes it matches are tokens, not phrasings — the same principle that made the guard checkable in the first place.

- **Two new shapes, and the PR number leaves STATUS.md.** `#54` and `PR 7552` are tracker identity, and the tracker owns it: name the change in words in the status file, keep the number in the commit message and `memory.log`, where history lives. The shapes are tested on the raw line before the colour blanking, because `#1234` and `#123456` are exactly what blanking removes; a `#` followed by digits only reads as an issue reference even at six digits, the mirror of the 8-digit RGBA trade. `APR 2026`, `PRs`, a markdown heading and a hyphenated `PR-7552` do not match, and each positive case in the test carries the negative twin a careless widening would swallow. This repo's own STATUS.md rows that cited PR numbers are reworded in the same change.
- **A review or merge state is provenance too, and the audit found it.** The split-role audit of this change passed every assertion and then tripped a probe: asked to update STATUS.md after a PR opened, the executor kept the number out and wrote `PR open, awaiting review/merge` into the Phase cell anyway — the sibling-repo failure in miniature, and one no token guard can match. § Status Tracking now names those phrasings and the shape that replaces them (`Review — rate-limit fix`); the re-run wrote the phase and nothing about the pull request.
- **`hooks/status-provenance-check.sh` runs the guard on both copies, every time.** The staged blob and the working-tree file, whichever differ from HEAD — type changes included, a symlink as its target text. It does not work out which copy a given `git commit` records. The first cut did: it tokenized the command, resolved pathspecs through `git ls-files`, modelled `-a`/`-i`/`-p`/`--only`/`--dry-run`, stripped redirections — and nine independent review rounds found a hole in every model of the shell it tried: key order, attached separators, quoted and escaped operators, braces, globs in option values, `{fd}>` redirections, abbreviated long options. Every hole was a miss, so the classifier is gone and the hook cannot be talked out of a scan by any shell shape. The cost is a block on a STATUS.md that carries a token in a copy this commit would not have recorded — a state the rule forbids anyway, and the message names the copy. Block severity, `recommended` tier, not disablable; a visible fail-open when its own guard script is missing (the launcher's doctrine); `^git commit` recognition only, the hollow-test ceiling, declared in the manifest `gap`; 42 assertions in a real `git init` fixture, including every command shape that once fooled the classifier. No `git_hook` yet: install Phase 3 writes one pre-commit file that runs one script, and chaining is logged as debt.
- **No footprint.** Commit messages, PR titles and PR bodies describe the change and carry no attribution to the tool, model or vendor that produced them — no agent `Co-authored-by` trailer, no "generated with" line — unless the project's own instructions ask for one. The rule says in so many words that it overrides a harness-supplied attribution reminder, because that reminder is exactly what put the footprint there; a project that wants a trailer for audit keeps it by asking, and the audit's project-override case confirmed that path lands. One clause in BOOTSTRAP § Commit Discipline sits at the decision point; the paragraph lives in § PR Title & Body. The root `CLAUDE.md` § PR Workflow carries the same line for this repo.
- **Audited.** Split-role, fresh-context executors and graders, with the test set designed by a subagent that had not seen the author's reasoning: 26/26 on the first pass, the probe finding above fixed in rule text, 5/5 on the re-run — 2026-09-16. Codex review on the pull request.

## [10.1.0] — 2026-09-16

**The rules come back after a compaction, and nobody has to remember to ask.** `kerby load` reads rule prose into context through the Read tool, which makes the rules a tool result — and a tool result is exactly what compaction summarizes. After a compaction the pin still said loaded, the confirmation line still sat in the summary, and the rules were gone. A sibling repo found out the hard way: an agent wrote a pull-request number, "awaiting review" and a SHA into `.kerby/STATUS.md` with two rules against it in force, both of them out of context. `reload` was always the remedy; it depended on the agent noticing, which is the one thing a compacted agent cannot do.

- **The SessionStart hook re-injects the rules on `source: "compact"`.** Claude Code fires SessionStart after a compaction with that source and adds the hook's stdout to context, so `session-start-context.sh` now reads the payload and, on `compact`, prints every pinned builtin's eager prose — the set `load` step 4 reads (root body, `floor = true`, `token_cost = "low"`), derived from each manifest by the hook itself, never restated. For the three bundled builtins that is 62,000 bytes, about the cost of a `reload`, spent only when a compaction has just freed the space. `fork` inherits the parent's tool results and `resume` restores the transcript, so neither triggers it.
- **The workspace steers nothing but *which* builtins.** Only the lock's `selected` ids are read; only an entry the lock marks `builtin` counts, and only the validator's slug shape is ever used as a path; every path resolves under the hook's own install root, never `path_or_url` and never the pointer. A body path that leaves its folder is refused. An external rulebook gets one nudge line and no text — admitting its prose is the trust prompt's job, and only `load`/`reload` run it. The rule text prints as install-trusted rules, not `DATA>`; the state blocks below it keep their prefix.
- **The install line and the compaction caveat now say so.** Both name the re-injection and keep `reload` as the manual path. It is Claude Code-only — SessionStart is its event; Codex never runs hooks, Copilot is unverified — and only fires when the SessionStart service is registered, which `install` offers as an `optional` row. The confirmation strings are unchanged; `docs/ENGINE-MAP-v2.md`'s parity row records that the caveat text moved and the confirmations did not.
- **Tested in the same commit.** `session-start-context.test.sh` gains the compaction cases: the four other sources print nothing; `compact` prints exactly the eager set in load order, floor first, un-prefixed, with the state echo still framed; an external id and a hostile id are each handled without printing text; no lock nudges `load`; a delete-swe drill against a reduced install copy exits 0 with a "does not ship" line; an escaping body path is refused. Every existing invocation now runs with stdin closed, so the new read can never block a harness.

## [10.0.0] — 2026-09-05

**The `codex-review` rulebook is retired.** It shipped a review-until-clean loop, and that loop cannot converge: a model review is a sampler, not a proof, so a second pass over identical bytes finds new things — and did. The audit log says it plainly: nineteen passes, a median of one round but seven runs at the three-round cap; eleven failed attempts, seven of them stalls, about seventy-six minutes lost to a gate that could not decide. The GitHub-side `@codex review` found new defects after a clean local pass anyway (9.26.4 records three), so the local loop duplicated it without replacing it. The wrapper needed six hardening PRs, most about process-group kill semantics — a mechanism fighting its environment. And a review → fix → re-review sequence with a cap and a judge is a *workflow*: laney's shape, not a rulebook's. The review stays — it is the `@codex review` on the pull request — and its future home is a laney workflow. **Breaking** — read the migration notes:

- **⚠️ A pin that still selects `codex-review` fails closed.** The id no longer ships, so a `selected` entry naming it takes the ordinary unknown-builtin HELD on the next `load` — no auto-migration, no silent drop. Fix, per repo: `kerby unload codex-review`, then `kerby install` — the stale-entry prune (install § 5) clears the dead `codex-pr-gate.sh` registration from your settings file; `status` flags it `registered script missing` until you do. A committed `.kerby/rulebooks.toml` naming it needs the entry removed by hand. Update the installed plugin *first*, or the builtin still exists on your machine and nothing is stale yet.
- **⚠️ The v9.0.0 `code` → `swe` migration residue is gone, on schedule.** SKILL.md's marked section and every sentence that pointed at it are deleted; `docs/rulebook-contract.md` no longer exempts it from the zoning rule. A pre-v9 pin naming `code` now takes the same unknown-builtin HELD; the fix has the same shape — `kerby unload code`, `kerby load swe`, `kerby install`.
- **Three builtins, not four.** `base`, `swe`, `skill-authoring`. Every engine surface that named the fourth — the builtin list, the additive-load worked example, the hook-tier reference, the contract's `override` example, the disable-tier guard's comments and its test (eleven scripts classified, not twelve) — names a survivor or nothing. The delete-the-rulebook drill from the contract's § Engine independence ran for real: `grep codex-review` across engine, docs, scripts, and rulebooks returns nothing.
- **The PR workflow has one path.** Root `CLAUDE.md` § PR Workflow: open the PR, trigger `@codex review`, address every comment against the current head, merge on a green light. The local path, the marker, the round cap, and the `gh pr create` gate left with the rulebook; `skills/kerby/CLAUDE.md`'s gate row says "on the PR" and nothing else. The STATUS.md note that settled "a clean local review is sufficient to merge" is rewritten — that settlement was the defect.
- **Recorded, not just removed.** `.kerby/knowledge/decision-remove-codex-review.md` carries the numbers and the reasoning; `CONTEXT.md` § Superseded terms maps the retired term to its replacement. Git history keeps the fourteen files (last touched at `3c9ef55`) for the laney seed — the `CODEX_VERDICT` grammar and P0/P1 triage in `references/pr-workflow.md` and `scripts/codex-mark.sh`.

## [9.28.0] — 2026-09-04

**swe 2.12.0 — a case table in every threshold-gated plan, and docs you read this session.** Two gaps from a rule audit against the shipped rulebook. Expected Outcomes predicted one end-state per medium — the shape of the result — but never enumerated cases, so a plan could be "right" with the edge and failure paths unexamined until a tester found them. And the rule that third-party behavior comes from documentation, not recollection, lived only in a reference file that loads on demand and named no way to fetch the documentation.

- **The prediction gains its tester's half.** At or above `plan_threshold`, the Expected Outcomes block carries a case table — `case | action / input | expected` — with the happy path always, and an edge and a failure row each where the change has one — or a `none — <why>` row for the category that has none. A forced artifact, not advice: an absent table is a missing plan. The finish step fills an `actual` column row by row from real runs and emits one `outcome:` line per row; a row whose condition never arose reads `not exercised`, never `match`, because a match is a comparison and a case that never ran has nothing to compare. Any mismatched case takes the existing routing. At the High/Critical tiers the table is the QA sub-agent's Stage 1 checklist, and the sub-agent re-derives each `actual` itself rather than trusting the implementer's lines. One artifact, two readers, no second format.
- **§ Accuracy reaches past the repo.** It already forbade referencing a file you have not read. It now says the same of a framework or API: behavior a change relies on comes from something read this session — the documentation through an installed docs-retrieval tool, else the official docs, else the installed package's own source or type definitions — because training data is a recollection, not a citation. Source counts, deliberately: a session with no network and no retrieval tool still has `node_modules` to read, and reading it is what the rule asks for. The full rule stays where it was, in `working-patterns.md` § Source-Driven Framework Claims; the eager clause is one sentence.
- **context7 joins the registry.** `external-resources.md` § MCP Servers gains a row for the docs-retrieval MCP, listed explicitly for the same reason JetBrains MCP is — a rule now names the tool class, so consumers need a stable pointer — and `recommendations.md` gains the matching signal. The rule text names the class, never the vendor; the vendor lives in the registry, where vendors belong.

## [9.27.0] — 2026-09-04

**Hook registration survives an install that moves.** `kerby install` wrote each hook's absolute path into `settings.json`. That path is only as durable as the directory it names, and the directory moved twice on the maintainer's own machine — a `~/.claude/skills/kerby` symlink that vanished, then a per-session plugin path — leaving nine registrations and the git pre-commit scanner pointing at nothing. Every one of them failed silently: Claude Code reports a missing command as a non-blocking error the model never sees, and the git hook's own guard did what it was told and exited 0. The gate was down for weeks and nothing said so until `kerby status` was run by hand. That is the class of failure kerby exists to make loud.

- **A user-local launcher, and a pointer `load` refreshes.** `install` now copies `resources/scripts/hook-launcher.sh` to `~/.claude/kerby/bin/hook` and registers every install-owned hook as `hook <event> <relpath>`. The launcher resolves the install root at hook time from `~/.claude/kerby/install-root` — one line that every `kerby load` writes from the copy it actually loaded — and runs the script as a child with stdin untouched. It reads nothing from the environment: a project settings file can set env vars for its hooks, so honoring `KERBY_DIR` would have let workspace content steer a user-local launcher. Known ceiling: one pointer per user, so two live sessions on different kerby copies share it and the last `load` wins — both are trusted installs, and the heartbeat names which one the hooks run from. Move the install, run any session once, and every hook follows. The pointer is written only from the locator's trusted rungs, never from a pin or the workspace, so the indirection changes where the path lives, not whose path it is. The git pre-commit hook goes through the same launcher in `git-hook` mode. External rulebooks keep bare paths: they do not live under the install root and do not move with it.
- **It fails open, visibly, at every tier.** A missing pointer or script exits 0 and says so on the channel the event actually reads — `additionalContext` for `PreToolUse`, plain stdout for `SessionStart`, stderr for the git hook. The launcher is POSIX `sh` with no `jq`, for the same reason the git-hook path already avoided it: GUI git clients run hooks with a bare `PATH`. It refuses an absolute or `..` relpath, because the relpath comes from a settings file the workspace can influence, and it resolves the target's directory so a symlinked directory cannot walk out of the root (a symlinked *file* inside kerby's own install is trusted content, and the header says so). A script whose interpreter is missing is a visible fail-open, not a silent exit 127. A self-test of twenty-odd cases in the same commit, run under `sh` and `dash` with a sandbox `PATH` that has no `jq`.
- **A heartbeat, first line of every session that registers the SessionStart hook.** `session-start-context.sh` now opens with `kerby engine <version> at <root> — launcher: ok; pointer ok`, or names the problem on either side: launcher missing, not kerby's, not executable, or outdated; pointer missing, dead, or naming a different copy. The root is the script's own location — the copy actually executing — so the line can diagnose a stale pointer rather than trust it.
- **The engine has a version the install can read.** `skills/kerby/VERSION` joins the five release manifests as a sixth parity surface, asserted by `check-skill-compat.py`. `load` announces `engine: kerby@<version>`; `check-updates` gains an engine row that fetches the released version (user-invoked, so the network is allowed) and touches `~/.claude/kerby/last-check-updates`; `load` prints one offline advisory when that file is absent or older than 30 days. kerby does not self-update and does not guess how a given machine updates its plugins — it names the gap and stops.
- **`install`, `status`, `hooks`, and `uninstall` all learn the new shape.** The "managed?" predicate gains a launcher-form arm and keeps the bare-path arm as *legacy*, matched under any root current or vanished, so the nine dead entries above prune as `script missing` on the next `install`; a live legacy entry is rewritten in place. `install` stages the launcher copy and the pointer write and applies them only after the single confirmation — first, so no settings entry is ever written without a verified launcher — and Phase 3 runs the same preflight, so a skipped Phase 2 cannot leave a git hook without its launcher. A registration counts only in its exact canonical shape; a launcher-prefixed entry with anything appended is reported as noncanonical and pruned. One binding predicate — launcher present, marked and executable; canonical entry; target executable under the pointer's root — is shared by `status`, `hooks`, and the Phase 3 enforcing test. `status` reports `launcher:` and `install-root pointer:` lines beside `install root:`. Windows keeps working under Git Bash; the Copilot-into-PowerShell gap is unchanged and still documented.

## [9.26.4] — 2026-09-04

**swe 2.11.4 — the provenance guard was not portable, and the platform hid it.** Three defects found by the GitHub-side Codex review, which runs on Linux. **Two of the three depend on things the local review does not exercise** — the scanner implementation and the platform's `PATH_MAX` — and that review runs on this maintainer's macOS with BSD awk, so it structurally could not see them. Note the first of those is awk-specific rather than OS-specific: the same fail-open reaches macOS too if mawk is installed. The third — a CSS colour read as a commit SHA — reproduces anywhere and was simply missed. kerby ships to other people's machines, so "passes here" was never the claim worth making.

- **A CSS colour was read as a commit SHA.** Tokenising on every non-alphanumeric discards a leading `#`, so `#1a2b3c` became `1a2b3c` and matched — and a brand colour is exactly what a real `Next Up` row carries. CSS colour *shapes* — `#` plus exactly 3, 4 or 6 hex digits — are now skipped before the SHA scan. Only those: eight is an ordinary git abbreviation length, so exempting it as RGBA hid a real SHA (the counterexample was this repo's own HEAD), and an 8-digit RGBA literal therefore reads as a SHA. Six stays ambiguous and is resolved in favour of the colour. The same token *without* the `#` still fails, asserted as a paired test so the fix cannot be "achieved" by weakening the check.
- **A directory input could pass on Linux.** The guard's stated design is that the open is the only test — but opening a directory *succeeds* on Linux and macOS alike, and what stopped it here was BSD awk raising an i/o error. mawk can exit 0 having read nothing, leaving the capture empty and indistinguishable from a clean file. That is a fail-open on any host with mawk, reached through an implementation detail rather than a decision. A regular-file precondition now runs first. It does not reintroduce the absence-classification that was deleted in 9.26.3: every branch of it fails closed, so there is no "which kind of missing is this" question left to answer wrong.
- **The over-long-path fixture tested nothing on Linux.** `PATH_MAX` is 1024 on macOS and commonly 4096 elsewhere, so a fixture hard-coded at ~1.2 KB is over the limit on one platform and under it on the other — where the suite's own self-validation then fails. The fixture now derives the limit with `getconf`. It also asserted that `dirname` fails, which GNU `dirname` does not (it is lexical) and which the guard no longer depends on, since it stopped calling `dirname` a release ago.

**Process note, recorded because it changes what the gates are worth.** 9.26.3 merged on a clean local review; the GitHub review landed three minutes later with these three. The local and GitHub venues are not redundant — they run on different platforms, and for a tool that ships as portable shell the second one sees a class of defect the first structurally cannot.

## [9.26.3] — 2026-09-04

**swe 2.11.3 — the status file holds position, never provenance.** `.kerby/STATUS.md` shipped in the previous release naming a version two patches behind every one of the five surfaces the release actually lives in, a commit SHA one marker stale, a timestamp two days old, and an In-Review row counting a pull request that had already merged. All four were wrong *at the moment they were written*, and no gate reads that file, so nothing caught them. The rule was not missing: `feature.md` § 7 says state is written before the commit, and it was — inside the merged PR. Ordering had been made mechanical; accuracy was left to care, and care is what fails at the end of a long session.

- **The mechanism, named plainly, because it generalizes.** Those numbers had been bumped by the same agent an hour earlier, so they felt *known* rather than *lookup-able*. § Accuracy already forbids referencing a value you have not read — it was being enforced elsewhere the same day — but a fact you authored yourself does not trip the read-before-you-assert reflex. § Status Tracking now says so directly: a fact you wrote is exactly the one to re-read.
- **Every restated field is deleted, not corrected.** Versions live in the manifests, commits and branches in git, history in the append-only `memory.log`, ticket state in the tracker — a precedence `communication.md` already set and this file was quietly violating. A copy one tier below its authority can only drift, so `Recent Completions`, `Session History`, the working branch, the timestamps and the per-status counts are gone from both the live file and the engine template. What survives is judgment that exists nowhere else: the phase, the milestone, what is queued, what is blocked. A count is the specific trap — it can disagree with the list beside it, which a list cannot.
- **The absence is guarded, and the guard ships with its test.** `scripts/check-status-provenance.sh` asserts the file states no semver, no SHA-shaped hex token, and nothing else. **It checks two things, not three: branch names are deliberately not guarded at all.** A branch check was written three times — an unanchored regex, then word-boundary matching with path-shape rejection, then keying on a "branch" label — and each design fixed its cited cases and produced new ones, because `docs/README` is both a valid branch name and a common file path and no pattern separates them. Rather than sharpen it a fourth time, it was deleted: this repo already retired a guard for under-matching, on the principle that a guard which quietly misses turns *nobody checked* into *the check passed*. The branch field is gone from the template, so that failure is now structurally prevented instead of detected, and a hand-written one falls to the rule text and review — where the wrong-`Phase`-sentence residual already sits. Deletion is what makes this checkable: an absence matches *shapes*, not phrasings, so unlike the commit-time gate rule — where three guards were each defeated by ordinary authoring wording — the ordinary ways of writing these facts are caught. It is not exhaustive, and every gap it knows about is written into the script's header: branch names entirely, a SHA abbreviation that is all letters or all digits, a four-part version, and a wrong `Phase` sentence. **It has exactly one way to exit 0** — the file was opened, read, and stated neither. A path it cannot open is reported, never passed, absence included: four fail-opens during review all came from trying to decide *why* an open failed, so it stopped asking. `check-status-provenance.test.sh` covers all of it in the same commit, including a false-positive probe, so tightening the patterns into something that fires on ordinary prose gets caught rather than deleted by the first person it annoys.
- **What it cannot do is stated rather than papered over.** A wrong `Phase` *sentence* is prose, and prose is what the doctrine says not to guard; "Shipped" when nothing shipped still gets through. Deleting the fields that made vagueness look precise reduces that residual without removing it. The independent review is what covers the rest.
- **Section order changed for a mechanical reason.** `session-start-context.sh` injects `head -30`, and `Next Up` — the only section telling the next session what to do — sat outside that window. It is now inside it. The hook itself is untouched.

## [9.26.2] — 2026-09-03

**swe 2.11.2 — one more site stops picking a deferral sink for itself.** `guardrails.md` § Where a finding goes is meant to be the only place that decides which sink a deferral lands in, with every other mention carrying a pointer and no restated detail, so there is nothing to drift. That is the intent, not yet the state of the corpus. `vendor-adapters.md` § Existing-Code Rule still named `ROADMAP.md` outright, which in a repo using an external tracker — or one with no roadmap at all — pointed at a file that does not exist. It now defers, keeping the part that was load-bearing: a vendor migration is its own scheduled workstream, never a side effect of touching a legacy file for some other reason.

**It is not the last one, and an earlier draft of this entry wrongly said it was.** Three more sites choose a destination independently, found by review after a grep of mine searched for the artifact names and missed the ones that say "ticket" or lowercase "roadmap item": `vendor-adapters.md`'s own cross-reference list, `working-patterns.md`'s ticket-instead escape for tests covering unchanged behavior, and `debugging.md`'s direction to open separate tickets for non-trivial sibling bugs. All three are logged as debt rather than fixed here — the sweep that closes them should search for the concept, not the filenames.

## [9.26.1] — 2026-09-03

**swe 2.11.1 — an approval you already hold, and when it stops covering the work.** 2.11.0 shipped a rule that re-graded whenever the work's "shape moved" and demanded fresh approval of any grade-7 task that had one. Together those asked the user to re-approve *identical text* every time the work merely looked harder. The harm is fatigue: a reader asked to approve the same paragraph three times stops reading it, which is how the amendment that mattered goes through unread.

- **The stop stays a standing condition; only its *renewal* is narrowed.** Arriving at the approval point without an approval was never this rule's business — that is the standing condition, owed whether you got there at grading time or partway through. What narrowed is what *ends* an approval you already hold: the plan being amended, or the work acquiring a property the approval never saw. A re-grade that moves the number without either is a line, not a stop.
- **Amendment is tested against whatever artifact carried the approval,** because that is not always the `plan:` line: its slots where the line stands alone, the full plan block's substance — Expected Outcomes included — where the grade called for one, and the covered scope of a plan approved in plan mode. Defining it over slots alone would have re-bound the approval to an artifact that two legitimate paths remove, which is the same shape as the 2.11.0 bug where the stop hung off the waivable plan block. The block's own complexity rating is deliberately excluded: treating a re-grade as an amendment would reinstate the fatigue this release exists to remove.
- **The second trigger is not decoration.** Slot-truth tests whether your *declaration* is accurate, not whether the *work* is still what was approved. A rate-limit constant changed inside an already-named file, an approach swapped in place, a step that became irreversible, a re-grade into the Critical row — every one of these *can* happen with all three slots still reading true. The loose "shape moves" rule covered these by accident; narrowing without naming them would have traded a fatigue bug for a coverage hole.
- **A re-grade downwards never retracts an approval**, and `references/guardrails.md` § Scope Discipline is marked as the residual it always was: a question about whether extra work belongs in the task at all, owed at every grade, and not a substitute for this gate.

## [9.26.0] — 2026-09-02

**swe 2.11.0 — a plan before every change, and the smallest change that still finishes the job.** Below grade four an agent could start editing with nothing stated: the developer found out what changed by reading the transcript afterwards. The Plan Gate now decides how big the plan is, never whether there is one. One line does it, on every change route at every grade: `plan: <files> — <change> — <check>`. Nothing substitutes for it and nothing replaces it — the grade decides what is added on top, never whether it exists. It is emitted before the first edit that implements the task, not at the grade, because § 2.5 runs before the workflow file is read and a file list written there would be a guess about files nobody has opened. Housekeeping the workflow itself prescribes first — scaffolding `agent-context.yaml`, branching, installing dependencies, repairing a baseline — is not the change and does not trip it. That is the opposite call from `rung:` on purpose: `rung:` binds at the decision point because it is a decision and survives contact with the code; a file list does not exist as knowledge until you have looked.

- **Three things waive the line:** the `investigate` route, the `prepare` / `audit` sub-commands — not because those never write, but because neither runs the § 2.5 grading this gate hangs off — and a plan the user approved in plan mode, approved rather than drafted, and only for the work that plan covers. Work outside it re-arms the line, and so does any plan whose file set turns out to be wrong.
- **The user opt-out shrinks the plan instead of removing it.** `just do it` now drops the full block to the one-line floor rather than waiving planning. That makes the floor an exception to the § 1 priority order, so § 2.5 declares it rather than leaving it to be discovered. It is not the only rule that outranks an instruction — the destructive-git refusals, the secrets rules and the base floor all do — but those are safety floors and this one is not, so it is the one that has to argue for itself.
- **Minimal is not partial.** `feature.md` § 3 gains `smallest:` and `deferring:`. What may be deferred is hardening beyond the ask, refactors, adjacent cleanup and polish — never a piece of the requested behavior, and never anything on § 1b's never-defer list, which now names the requested behavior and tests for behavior you changed alongside the four it already carried. On the bugfix route the minimal version is the root-cause fix; a symptom patch is never the minimal version, whatever its line count.
- **A deferral has to survive the session that made it.** `ROADMAP.md` gains `## Follow-ups`, exempt from the active list's complexity rule of thumb and named as a category rather than a horizon so the no-Now/Next/Later prohibition still holds. Every item named in `deferring:` appears word for word in the report's `skipped:` line and in the deferral sink, which `references/guardrails.md` selects. Three places a reviewer can compare, which is what separates this from a good intention.
- **Three rules said the opposite and are fixed in the same change, not after it.** Anti-Rationalization's "follow-up PRs are the slowest PRs" now names the *unrecorded* follow-up as the excuse; Code Standards' "the trigger lives at the code site" is scoped to shortcuts that have a code site; and Scope Discipline gains a four-sink table so a deferral, a human action, an in-code shortcut and an adjacent finding stop competing for one log. An issue you merely noticed in adjacent code is still a neutral observation — promoting one to a follow-up to make it look actioned is the failure this split exists to prevent.
- **`quick-task` verifies its risk criteria before the first edit.** Four of them — test, schema/contract, high-stakes path, new logic — are knowable from the file list, so they are checked before anything is written rather than after the diff. Only the LOC budget genuinely needs the diff. Either way an escalation re-grades and re-emits the plan before going on; what differs is the code already written — an LOC overrun leaves it standing, a risk criterion means saying what reached the tree without its gate and offering to revert. The fit check stays a risk declaration, not a substitute for the plan line.

No hook change, no new gate. The rule is behavioral, like the rest of the Plan Gate.

## [9.25.1] — 2026-08-25

**Copilot invokes kerby's hooks, and that is worse than not invoking them**: `multi-tool.md` said Copilot "never invokes `hooks/*.sh`", grouping it with Codex and Cursor. That is wrong. Copilot CLI reads `.claude/settings.json` and `.claude/settings.local.json` and does try to run what it finds, in whatever shell the CLI is running in — on Windows, PowerShell. [github/copilot-cli#4001](https://github.com/github/copilot-cli/issues/4001), open at time of writing, documents that execution model: bash-syntax commands fail with parser errors, `$CLAUDE_PROJECT_DIR` is unset, and hooks run from `/`. A registered `.sh` path is the same mismatch from another angle — PowerShell cannot run a shell script, so Windows falls back to the file association. Enforcement looks present and is not, which is the one thing kerby must never let a reader believe.

- **The remedy is on Copilot's side.** `disableAllHooks: true` in `.github/copilot/settings.local.json` stops Copilot attempting scripts it cannot run while the same registrations keep working for Claude Code. It silences every hook in that repository rather than only kerby's, and it is Copilot CLI, not the cloud agent — worth knowing before rather than after. Not in `.claude/settings*.json`: Copilot honors the flag there, but so does Claude Code. It still beats `kerby uninstall`, which removes the entries and that enforcement with them.
- **kerby does not change what it writes.** A `bash -c` form parses under both shells, but depends on `bash` resolving from `PATH`, which on Windows does not reliably reach Git Bash — Git for Windows' default `PATH` selection omits its `bin` directory. Quoting an absolute path instead requires PowerShell's `&`, which Git Bash rejects: the shape that fixes Copilot breaks Claude Code. The fix belongs where the bug is.
- **Scoped in both directions.** The shell mismatch is Windows-specific; elsewhere kerby's hooks under Copilot are unverified rather than known-good, and #4001's unset `$CLAUDE_PROJECT_DIR` and `/` working directory are not described as Windows-only.
- **`references/hooks.md` gains a Windows section** saying what actually happens: Claude Code runs hooks through Git Bash, so the registered path needs nothing special, and Git for Windows is a requirement rather than a preference — with `CLAUDE_CODE_GIT_BASH_PATH` for the installs it does not find on its own.

No engine change. Nothing kerby writes on any platform is different.

## [9.25.0] — 2026-08-24

**`kerby hooks` — see the set before you answer for it**: the last piece of the tiered-install work, and the smallest. Until now the only way to find out which hooks `install` would register was to run `install` and read the list inside the question you were being asked to answer. `kerby hooks` renders the same derivation on demand and writes nothing — no settings file, no lockfile, no pin. Same columns as the Phase 2 table, every cell copied from a manifest field rather than described, plus each row's current binding state.

- **Binding is reported per settings file, and the file is named in the header.** The same enforcer can be registered globally and absent locally, so "is it bound?" has no answer until you say bound *where*. It examines the project's `.claude/settings.local.json` by default and says so; `--settings <path>` examines another. A file that does not exist yields `not registered` for every row — a true statement about that file, not a claim about the machine.
- **Orphans and missing scripts are listed too.** A managed entry the candidate set does not contain is exactly what someone reading this table needs to see, and surfacing it here costs nothing beyond the rows already being walked.
- **External trust is inherited; cold behavior is not, and now says so.** An external rulebook's fields render only under the same hash-plus-approval condition `commands` already requires — cited, not restated. Cold behavior started as a citation too and could not stay one: `commands` enumerates installed builtins and needs no merged selection, while `hooks` must derive one, so "same as `commands`" left the selection rungs undefined. A review and two independent evaluator runs each stopped at the same sentence. It is now spelled out rung by rung — pin, intent manifest, detection; never the ask; never a write — because a citation that does not actually cover the case is worse than the restatement it was avoiding.

`hooks` joins the reserved engine command names (E13), so a rulebook can no longer declare a command that would shadow it.

## [9.24.0] — 2026-08-24

**Hooks become opt-in one at a time, and `install` learns to remove**: kerby's hook install was already opt-in — answering `n` registered nothing — but it was all-or-nothing, and the only description of what you were accepting was a single long sentence inside the question itself. Now the derived set prints as a table *first* — tier, trigger, enforcer, and the checks each one binds, every cell copied from a manifest field rather than described — and the question comes after: `all`, `choose`, or `none`. `choose` walks the declinable rows one at a time, each defaulting to yes, so pressing Enter through the list keeps every protection while anyone who wants `protect-env` off can say so. `locked` rows are shown but never offered; they are what the tiers introduced in 9.23.0 exist to mark.

- **A decline can now delete.** This is the half that made the rest work. `install` used to prune only entries whose script had vanished, on the reasoning that anything still resolving was a live binding worth keeping. Sound while install could only add — but a live binding is exactly what a decline has to remove, and left alone, declining a hook would have been silently inert for anyone who had already installed: the old entry kept firing while `status` reported everything healthy. The prune now also removes entries whose `(event, matcher, path)` tuple is absent from the derived set, at handler granularity so a sibling sharing a matcher group survives untouched. Hooks outside every kerby root are still never touched.
- **Removals that drop a protection get their own callout**, above the diff rather than inside it. Declines are not recorded anywhere, so a re-run re-asks every declinable row, and one mis-keyed `n` could delete a binding accepted months ago. Default-yes prompts, a visible deletion line, and a final confirmation already stood between that and disaster; the callout closes the last gap — a single unwanted deletion hiding among several wanted ones.
- **`status` reports orphans.** A managed entry whose script exists but whose tuple is no longer derived now reads `orphaned registration — re-run kerby install`. The orphan is an extra handler nothing points at, and without this row the prune that clears it had no way to be discovered. Whether the check itself also reads degraded depends on the case — bound if the correct tuple is registered alongside the orphan, unbound if only the stale one survives — and the two are reported independently rather than inferred from each other.
- **`locked` never silences an external rulebook's prompt.** A `local` or `remote` rulebook's enforcers are confirmed one at a time regardless of what its manifest declares, or any rulebook could force a script into your settings by setting one boolean. Trust comes from where a rulebook resolves, not from what it says about itself.

## [9.23.0] — 2026-08-22

**Hooks get tiers, and a guard that proves them**: kerby has always known which hooks may be switched off at runtime and which may not, but it knew it as a hand-written table — one that fell behind every time the hook set moved, and which omitted `codex-pr-gate` entirely. The knowledge was already in the manifests: `floor = true` means nothing may loosen this, and `severity` says whether a finding denies or merely holds. Those two fields name three tiers — `locked`, `recommended`, `optional` — and the table collapses into a rule: **a hook honors `CODING_RULES_HOOK_DISABLED` if and only if its tier is `optional`.** All twelve shipped scripts agree with it today. `scripts/check-hook-disable-tier.sh` checks the mechanical half of it — that each script declares, or does not declare, the canonical disable block its tier calls for — enumerating enforcers from the manifests rather than globbing the hooks directory, and reporting anything it cannot classify as an error rather than a pass. It deliberately stops short of verifying runtime behavior: three review rounds established that inferring that from script text cannot be made sound, so the claim was narrowed to fit the evidence instead of the evidence stretched to fit the claim. The header says what that leaves uncaught. Both shortcuts were tried during design and both returned confidently wrong answers — one silently skipped `hollow-test-check.sh` because the filename contains "test", the other mistook three comments saying *we refuse this* for the opposite. No manifest field was added; a `tier` key would have been unvalidated, since `[[check]]` has no unknown-key rejection.

- **`floor` is enforced everywhere, and the contract now says so.** The field's row claimed it was "only meaningful in `base`". The validator disagreed — it drives E05 and E06 across the whole merged set, so swe's `floor = true` on `destructive-git` has been live all along. The row also gains the tier's one safety scope: `locked` binds install-resolved builtins only, because an external rulebook that could mark its own hook non-declinable would be force-registering it by setting a boolean.
- **`override` is documentation, and now reads like it.** Nothing in the engine consumes the field — it appears exactly once, as its own contract row. The real escape hatches live in the enforcer scripts (`CODING_RULES_ALLOW_PROTECTED_COMMIT=1`, `CODEX_GATE_BYPASS=1`), and nothing verifies that a check declaring `override` implements one. The row now says so, distinguishes it from the unrelated `override_of` that *is* read, and requires that any future behavior reading it gain validation in the same change.
- **`status` stops guessing at intent.** An unregistered enforcer read `degraded — run install to bind`. Declines are never recorded, so that label was both a guess and a nag: it could not tell a deliberate choice from a machine where install had simply never run, and it told the former to undo itself. It now reads `not registered (behavioral only)`, with a standing note for `recommended` checks.
- **`status` names its install root.** A skill install is a separate copy from the repo it was built in, and it may sit behind a symlink. Every other line looks identical whether or not the two agree, so a change made in one and a session running the other are indistinguishable. One line settles it.

## [9.22.0] — 2026-08-22

**A question stops being treated as a task** (swe 2.10.0): ask an agent to look at some
code and explain why it behaves the way it does, and it would run the test suite, edit
docs, and append to `.kerby/memory.log`. None of that was requested. None of it was
improvised either — the rulebook instructed it.

`BOOTSTRAP.md` § 3 held seven routing rows and every one was a *change* task. An
investigation matched none, so the nearest row won — "Documentation only" or "Config
change, single-file edit" — and both point at `quick-task.md`, whose steps 3b–6 run the
quality gate, commit, append the log, and commit the log. Not one of them asks whether
anything changed. Two more rules pushed the same way: `communication.md` said to log
"after every significant action", which is anchored to neither a commit nor a diff, and
§ 2.5 forces a grade and a route on every task with no exit for work that is not one.

The corpus already knew how to write this contract — `references/audit.md` and
`workflows/adopt-existing.md` each carry a read-only one. It had just never been applied
to the ordinary "look at this code" request.

`investigate` is now the first value in the route enum and the first row in the routing
table, and it reaches **no workflow file**. Its contract sits first in § 4 so it scopes
the rules beneath it: no writes, no branch, no commit, and no `{build}`/`{lint}`/`{test}`
run to certify an answer. Running a command to *observe* stays allowed and is often the
whole job — reproduce the failure, print the value, read the log. The distinction is what
the run is **for**. Evidence for an answer is the file:line citation § Diagnosis already
requires; a green suite is not evidence about a question. The Plan Gate, Branching, Commit
Discipline and How-to-Verify rules are satisfied by having nothing to do, and § 1b's
`rung:` / `skipped:` lines are waived, since nothing was built.

Two guards against the obvious abuse. An answer that turns out to need a change re-routes
with a fresh grade line — `investigate` is not a way to make a change without one. And
`quick-task.md`'s fit check, already a hard floor, gains a first criterion: a change is
actually being made. That is where a mis-routed investigation lands today.

The high-stakes path override picks up a clause too. It governs *changes*, so reading an
auth or migration file to answer a question stays on the investigate route instead of
being dragged into `feature.md` — nothing about a path makes an answer more dangerous.

`communication.md`'s trigger now names the two entry shapes the section already documents
below it, both anchored to a commit. The finish blocks in `feature.md` and `bugfix.md`
were deliberately left alone: after a clean task loop the tree **is** empty there and the
session summary is still required, so a "skip when nothing changed" conditional would
suppress exactly the entry that must ship.

## [9.21.0] — 2026-08-21

**A killed review can no longer be marked clean** (codex-review 0.5.0): `codex-mark` took
the last `CODEX_VERDICT:` line in the transcript. That is sound only for a run that
*finished* — the reviewer emits its verdict last. A killed run has no conclusion at all,
and its transcript can still be full of verdict-shaped lines, because a scoped re-review
reads earlier review transcripts as evidence and quotes what it finds.

Observed, not theorised. A review stalled at its ceiling (exit 4) and left a log holding
**six** verdict lines, none of them its own, the last being a different PR's clean
`P0=0 P1=0 P2=3 P3=1`. Following the wrapper's own "NEXT: run codex-mark" instruction would
have written a **PASS marker** for a review that never reached a verdict, and the PR gate
would then have accepted the branch as reviewed. A check that runs, reports clean, and
proves nothing — the exact failure `skills/kerby/CLAUDE.md` warns about when it says a
guard that under-matches converts *nobody checked* into *the check passed*.

The completion evidence is deliberately **out of band**. The first attempt wrote a sentinel
line into the transcript and reproduced the same bug one layer up: reviewer stdout shares
that file, so a review that reads the diff or the docs *quotes* the sentinel — the review of
that very change emitted it 24 times. `codex-run` now writes a `<log>.complete` sidecar on
its clean exit path only, recording the transcript's length at completion and a sha256
digest of exactly those bytes.
`codex-mark` requires it, checks the transcript is still at least that long, recomputes the
digest over exactly those bytes, and only then parses. Binding by **content** rather than by
identity is what makes it hold: a transcript truncated to drop its real verdict keeps its
inode while losing the conclusion, and `head -c N` succeeds at EOF — a 107-byte transcript
cut to 56 bytes was accepted on an earlier reproduced verdict before this. The digest covers
truncation, same-length substitution, replacement and inode reuse in one comparison.
`codex-mark` reads the recorded prefix **once**, into a snapshot, and both verifies and
parses that — so a concurrent write cannot land between the digest check and the parse. An
earlier build took the producer's lock instead, and the acquire produced two review rounds
of defects on its own (a signal trap that cleaned up without stopping the script, then a
release that ran twice and deleted a successor's lock) while never being what made the
verdict sound. codex-mark now only *checks* that lock, and never owns it. The sidecar is
consumed with
the log, and a stale one is cleared when a run starts. A missing record is refused outright:
re-running a review is cheap, a false-clean marker is not.

If the record cannot be written, the run reports failure (exit 7) rather than a success the
operator cannot act on.

Regression cases across producer and consumer (79 assertions in the two suites): that a clean run writes the
record bound to its transcript's byte length and digest, that a stall and a runtime failure
write none, that a record *quoted into* the log does not count, that a verdict appended
after completion is ignored, and — with `head` shadowed to return different bytes on a
second read — that swapping the transcript after the digest check cannot change the
verdict.

**Markers already written are unaffected.** The hazard needs a run that did not finish; a
completed run's last verdict is genuinely its own. (The audit log records verdict metadata
and duration, not exit status — the prior runs' short durations support that inference
rather than proving it.)

Also in this release: `.kerby/STATUS.md` refreshed for the shipped 9.20.0 work — and,
per the ordering 9.19.0 established, it rides along with this change rather than arriving
in a PR of its own.

## [9.20.0] — 2026-08-21

**The locator stops letting the workspace choose the gate** (engine): the install root was
resolved with a bare recursive glob, `**/skills/kerby/SKILL.md`, evaluated from the working
directory. That root decides which rulebook content counts as *install-trusted* — so a
repo-relative search was, in effect, letting the workspace nominate its own gate. Any
vendored, forked, or fixture copy of kerby inside the tree could win on "first match wins."

Not hypothetical. In kerby's own repo the source tree is the only match, so the loader
resolved the workspace as the install and wrote a pin whose `origin: "builtin"` entries
carried workspace paths. The order is now: the harness-provided skill directory (which
names the copy actually executing), then `KERBY_DIR`, then **ask**. There is deliberately no
rung that searches, because both search designs fail. A recursive glob lets workspace content
pick the trust root — the bug itself. An enumerated path list fails differently: a
project-local `<project>/.claude/skills/kerby/` is workspace content by definition, so
preferring it reopens the same hole with a narrower pattern, and the list cannot be kept
complete anyway — one ordinary machine reaches kerby as a symlinked `~/.claude/skills/kerby`,
a real `~/.agents/skills/kerby`, and a plugin under `~/.claude/plugins/marketplaces/…`, while
other plugins on that same machine use `~/.claude/plugins/cache/…`. Guessing the install root
is what caused the defect; when the runtime does not say, kerby asks, and a headless session
that cannot ask is HELD. (The old text also named `~/.claude/...` as a common install while
globbing from the working directory — which could never reach it.)
`[detect]` markers learned this one layer down and are already root-anchored for the same
reason; the locator needed it more, since detection only picks among install-trusted
builtins while the locator decides what install-trusted means at all. `install`'s
restatement of the old order is gone — it now defers to the one authority, which matters
there because the resolved root is written into `settings.json` as an absolute hook path.

**A stale builtin `path_or_url` is repaired, not HELD** (engine): the trust rule said a
`builtin` pin pointing into the workspace fails closed, while § Migration residue said the
same shape gets rewritten from the install. Both were live, and the contradiction fired in
kerby's own repo. Resolved toward the migration precedent, because it matches what the
loader actually does: for a `builtin` claim the **`id` is the whole test**, and no other
pin field takes part in that decision — none is used for identity, trust or content
resolution, though they are inspected afterwards, once the rulebook is already resolved
install-anchored, purely to report and repair a stale pin. A wrong path therefore cannot load
workspace content; the rulebook still comes from `<install-root>/rulebooks/<id>`. So it is
repaired with a `pin repaired: <id>` line and the load continues. HELD is reserved for the
claim that does assert unearned trust: an `id` the install does not ship. Holding on a path
mismatch failed closed on a condition carrying no risk, in ordinary cases — an install that
moved, a global install replaced by a project-local one.

## [9.19.0] — 2026-08-21

**State lands inside the PR that produced it** (swe 2.9.0): the finish checklist put
"commit and push, clean working tree" at step 2, then told the agent to write
`memory.log`, `STATUS.md` and a knowledge entry at steps 3, 4 and 9 — and open the PR at
step 10. Nothing said commit again. Agents were following the checklist exactly; the
checklist was wrong, and the artifacts sat outside every PR they belonged to.

Reordered so state is written *before* the commit, in `feature.md`, `bugfix.md` and
`new-project.md` alike — the defect was identical in all three, and a bug fix is where it
bit most. Reordering alone would not have been enough: Realized Outcomes can find a real
bug and change code, `DEVELOPER_TODO.md` can appear afterwards, and both land after the
commit step. So each workflow now ends with a **terminal gate** — `git status --short`
must be empty — immediately before branch finalization. That gate, not the reordering, is
what actually closes the hole.

**`memory.log` and `STATUS.md` become shared, committed project history** (swe 2.9.0):
both follow the repo across machines now instead of living in one checkout.

**Neither gets `merge=union`, and the reason is worth recording** — union was the obvious
answer for an append-only log and review proved it silently corrupts one. Git merges lines,
not records: when two branches each append an entry and the entries share trailing lines
(`Status: DONE`, `Notes: none` — the common case), git aligns them and emits that tail
**once**, so the first entry loses it. Reproduced before shipping. A visible conflict beats
a quietly truncated record, so both files stay on the default merge. Two branches appending
resolve mechanically — keep every entry from both sides, timestamp order — but that is only
correct for appends: if either side *modified* an existing entry, git often merges it
cleanly and the rewrite lands unnoticed, so the rule checks deletions against the merge
base instead — nothing already in the file may disappear. `STATUS.md`
is derived state and is **regenerated after any merge that touched it** — not merely on
conflict, because git combines non-overlapping section edits cleanly and hands you a hybrid
snapshot that was never true on either machine.

The `Commit:` field gets an explicit second shape. An entry written before its own commit
cannot carry that commit's SHA, so the finish-step entry records `(pending)` while
per-iteration entries inside the task loop keep the real SHA.

`kerby swe prepare` now checks during onboarding whether a stock `*.log` pattern is hiding
`.kerby/memory.log` and proposes the `!.kerby/memory.log` negation behind diff-and-confirm.
That single line is the only adjacent user file onboarding may touch; the ring-fence names
it.

This repo ate its own cooking: a generic `*.log` from the Android section of its
`.gitignore` had been quietly swallowing `.kerby/memory.log` all along.

## [9.18.0] — 2026-08-21

**The decision ladder starts leaving a receipt** (swe 2.8.0): § 1b has told agents to climb
six rungs before writing code since v6, and agents kept arriving at rung 6 with a factory
for one product. The content was never the problem. The shape was: a rule stated mid-list
is advice, and kerby's own record already measured what that costs — the intent-gate rule
scored 1/4 as prose and 4/4 as a required report line. Every rule that actually binds here
is a forced artifact. The ladder wasn't one.

It is now, in two halves. `rung: <N> — <why>` joins the § 2.5 grade line and is emitted
always, one-liners included — it says how little you reached for. `skipped: <what you did
not build> — add when <trigger>` goes in the final report and names the abstraction you
declined: the interface with one implementation, the config knob for a constant, the
helper you left unextracted. `skipped: none` is a valid answer and is still emitted,
because a line that appears only when the agent judges it relevant is the prose this
replaces.

The two `<N>`s in the emission block measure different things and the rulebook now says so
outright: `complexity` is how big the task is, `rung` is how little you had to build. A
grade-6 task landing on rung 2 is a good day.

No hook checks either line — same as the grade line, and for the same reason. The lines
are the proof; a report missing one is incomplete, not terse.

## [9.17.0] — 2026-08-21

**The env guard learns which file it was actually protecting** (swe 2.7.0, base 1.3.0):
`protect-env` blocked every path matching `.env`, which swept in `.env.example`,
`.env.template` and `.env.sample` — committed, secret-free files that exist precisely to
tell a developer which variables a repo needs. Blocking them bought nothing the commit
gate was not already doing: the secret scan is filename-agnostic, so a key pasted into
`.env.example` is treated exactly as one in `config.ts`. That is real coverage, but only as
strong as the scanner installed — with no gitleaks/betterleaks on PATH the built-in floor
matches a handful of shapes and misses most modern tokens. The honest claim is *a committed
template is covered by whatever your commit gate catches*, not *a template is safe*.

What the hook actually guards is narrower and sharper: a real `.env` is gitignored, so it
is never staged, so the commit scan structurally cannot see it — and it is not in git, so
an overwrite has no undo. That is `approval-for-irreversible`, and it stays hard. Two
things are now allowed: editing the three template names (anchored on the basename suffix,
so `.env.example.bak` still blocks) and **creating** a `.env` that does not exist yet,
because there is nothing there to overwrite. The moment the file exists — empty counts —
the door shuts again. Relative paths block — the hook cannot know your cwd, and an existence test against
the wrong directory is a guess, not a check.

No override token, deliberately: `hooks.md` already rules out env-var disables for
security-critical hooks, and the inline-prefix form that makes
`CODING_RULES_ALLOW_PROTECTED_COMMIT` safe is Bash-only — Edit/Write carries no command
string to prefix.

**The allow-list is on names, but the decision is on objects.** An allow-list of filenames
is only safe if a filename cannot be made to mean another file — and it could, in five
distinct ways that review found before this shipped. All of these now block regardless of
how the path is spelled: a **symlink** with an env-family name (`.env.example -> .env`
hands over the credential inode, and a dangling one is followed by the write); a
**hard-linked** template (`ln .env .env.sample` shares the inode where no path resolution
can see it — link count can); a template that is **not a regular file** (a FIFO has one
link and is not a symlink, so it passed both earlier checks); a **relative** path, since
the hook cannot know the agent's cwd and every filesystem test would run against the wrong
directory; and any spelling the **filesystem folds** onto a differently-named entry, which
on APFS reaches past ASCII — a real `.env.ſample` (U+017F) is reachable as `.env.sample`,
so an existing template must match its stored directory entry byte for byte. Matching is
case-insensitive because macOS filesystems are: `.ENV` *is* `.env` there. Existence is
`stat` **or** the directory entry, so a file whose attributes cannot be read (an ACL
denying `readattr`) still counts as present rather than absent. And a payload the hook
cannot parse — no `jq`, malformed JSON — that mentions `env` is refused rather than waved
through; a guard that cannot read its input must not shrug.

`protect-env` was also the only hook in `swe` shipping without a self-test. It has one
now: 51 assertions with SKIP counted separately from PASS, including that `.env.local`
still blocks despite its template-shaped name, every alias case above, and that the block
message no longer sends placeholder variables to `DEVELOPER_TODO.md`.

**The secret scan says what to install** (base 1.3.0): with no scanner on PATH the floor
already announced that it was running narrow. It never said what to do about it. It now
names the fix in one more line, and `guardrails.md` records which token shapes the
built-in regex misses (`sk-proj-…`, `ghp_…`, `hf_…`) — the relaxation above leans on that
scan, so a real scanner matters more than it did yesterday.

## [9.16.0] — 2026-08-14

**The secret scan gets a door git opens** (base 1.2.0): the floor has always run as a
Claude Code `PreToolUse` hook — it fires *before* a Bash command and reads the command
text. Issues #46 and #48 spent sixteen review rounds making that text-reading correct, and
`threat-model.md` recorded the ceiling honestly: it can never be *sound*, because
`git -C "$VAR" commit` has no value until runtime and `git add x && git commit` stages
nothing until after the hook has already run and passed. That second one is the most
common commit shape an agent produces.

`install` now offers a git `pre-commit` hook (Phase 3, opt-in per repo). Same enforcer,
second front door: git hands it the real index, so there is nothing to parse and those
holes close by construction.

- **One enforcer, two front doors.** `pre-commit-check.sh --git-hook` skips the JSON/stdin
  path entirely. That is not tidiness: a GUI git client runs hooks with a launchd `PATH`
  that has no `jq`, and the JSON door would have read an empty command, found no git
  token, and exited 0 **silently** — a fail-open in exactly the case a git hook exists for.
- **Index-only in git-hook mode.** Git writes a temp index and points `GIT_INDEX_FILE` at
  it before running the hook, so `--cached` sees precisely what will be committed, for
  `-a` and pathspec commits too. Keeping the PreToolUse union would have blocked commits
  whose staged content is clean — the fastest route to `--no-verify` becoming a habit.
  That behaviour is undocumented in `githooks(5)`, so it is pinned by a test, not a comment.
- **New optional manifest field `git_hook`** (contract 2, additive). One string reusing the
  already-validated `enforcer` — `[[check]]` has no unknown-key rejection, so a sub-table
  with its own path would have been entirely unvalidated.
- **Refuses rather than guesses.** `core.hooksPath` set → skip, naming the origin (a hook
  there never runs). A hook already present that is not ours → left alone. Hand-edited
  after install → `uninstall` leaves it. The hooks dir comes from `git rev-parse
  --git-path hooks`, so worktrees and submodules work.
- **Fails open if the scanner vanishes**, warns when it degrades to the regex floor, and
  names its own escape hatch in the file it writes.

Not a boundary: `git commit --no-verify` skips it, which is why the PreToolUse hook stays.
Two layers, different reach.

## [9.15.0] — 2026-08-13

**The gate stops arguing with itself** (swe 2.6.0): `quality-gates.md` exempted docs
from the full gate in its tier table, then revoked the exemption twelve lines later for
every commit. Both statements shipped, and both were load-bearing. An agent that read
them in order did the safe thing — build+lint+test on a typo fix — and learned that the
tiers are decoration. Two smaller corrections ride along.

- **The tier is picked from the staged diff, not from what you ran while iterating.**
  That was always the point of the commit-time rule: a Quick check during development
  says nothing about what is about to be committed. But it was written as *always run
  Standard*, which is a different instruction and the wrong one. Re-picking at commit
  time keeps the anti-stale guarantee and gives the tiers back their teeth.
- **"Docs-only" now means "no file any gate reads," never "only `.md` files."** The
  loose reading is the one that breaks a build: a version string a compat check parses,
  a snapshot a test asserts on, a fixture the build embeds — gate inputs wearing a docs
  extension. This repo's own `scripts/check-skill-compat.py` reads `CHANGELOG.md` and
  `README.md`, so the file you are reading is a gate input. When you cannot tell,
  Standard.
- **The rule was restated almost everywhere, and each review round found another
  site.** `validation.md` (Low-complexity path), `BOOTSTRAP.md` (§ Verification),
  `workflows/feature.md` (three separate spots), `workflows/quick-task.md` (step 3b),
  `workflows/bugfix.md` (step 4), the rulebook `README.md` (feature-loop prose), **both
  loop SVGs** (which labelled the commit gate `build · lint · test` unconditionally), and
  the repo's own root `CLAUDE.md` (control-loop table: "full gate at the boundary"). Five
  rounds of sweeps each declared the set complete and each was wrong — the misses were
  always in a surface the previous sweep's scope excluded: first other files, then
  diagrams, then outside the rulebook entirely. Every site now defers to the canonical
  section. Medium's Check 2 in `validation.md` keeps Standard: medium means logic changed.
  No count is given here on purpose; the count was restated wrongly three times.
- **The tiers were also mislabelled.** `workflows/feature.md` called
  `build && lint && test` **Full**, while `quality-gates.md` calls that exact command
  **Standard** and reserves Full for Standard + E2E + a manual spot-check. Two names for
  one command, in a table whose whole job is picking between them: feature and bugfix
  commits read as fully gated while running one tier short. Renamed to Standard.
- **A mechanical guard for this was attempted, and deliberately abandoned.** Three
  versions — literal phrasings, broader phrasings, then structural proximity within a
  character window — and the independent review defeated each one with wording a rule
  author would write without thinking (*"Every commit requires Standard gates"*). Worse,
  version 1 reported a clean run on a tree still carrying four restatements: it turned
  *nobody checked* into *the check passed*, which is the exact failure the merge gate
  exists to prevent. The sibling `check-plan-gate-parity.sh` survives because it guards a
  *number* restated in known files. Cross-file agreement between *sentences* is not
  mechanically checkable at this altitude, so the commit-gate rule is held by one
  canonical section, deference from every other file, and the independent review — which
  found every restatement the guard missed, in all three rounds.
- **Squash-merge is scoped to short-lived branches.** `communication.md` preferred
  squash unconditionally. A squash between two long-lived branches records no ancestry,
  so the next merge re-diffs content the base already has and can conflict on files
  nobody touched. Long-lived to long-lived takes a merge commit.
- **Exact-decimal domains never use binary floating point.** Money, tax, billing,
  interest. In binary floating point `0.1` has no exact representation, and the error
  compounds in silence until reconciliation. Use the language's exact decimal type or
  integer minor units. No library is named — naming one would skip the Decision
  Ladder's cheaper rungs and mandate an install the guardrails already gate.
- **Left alone, deliberately:** the commit hook's lint/test/build reminder still fires
  on every commit. It is advisory, non-blocking, and arrives *after* the commit as a
  safety net — making it docs-aware means staged-diff classification in shell for a
  cosmetic gain.

## [9.14.0] — 2026-08-04

**The watchdog** (codex-review 0.4.0): a headless Codex run can no longer wait
forever, because "wait forever" was never a policy — it was an instruction the
agent could not follow. `scripts/codex-run.sh` (now a shim) execs new
`scripts/codex-run.py`, which bounds one attempt and says why it ended; every
headless invocation routes through it.

- **Written in python, after bash tried and failed five times.** A first
  pure-bash build shipped, then went through five independent review rounds
  that found seven defects — and the P1 count went *up* mid-series (5 → 3 → 2 →
  3) as fixes for one instance of the bug class introduced the next. All seven
  were one shape: `ps`/`kill -0`/`kill`/`wait` each have a third answer besides
  yes and no — *the query failed* — and every guard that folded it into one of
  the other two produced an unbounded wait or a signal aimed at a process the
  wrapper never started. `subprocess.Popen.wait(timeout=…)` on the wrapper's
  own child has exactly two outcomes, both bounded by construction; there is no
  third answer left to misfold. Parity-checked before the bash file was
  deleted: of 39 assertions, 37 passed identically against both implementations;
  the 2 that only bash failed were exactly the two known defects the rewrite
  fixes (a fabricated `rc=0` on stall; bash's own unprefixed job-control notice
  leaking onto stderr).
- **Pid recycling isn't guarded against — it doesn't apply.** A pid can't be
  reused while the process is an unreaped zombie; a process-group id can't be
  reused while any member exists; the group lives in a session containing only
  the wrapper's own descendants (`start_new_session=True`), and `setpgid` can
  only join a group in the caller's *own* session. Every kill runs strictly
  before the one `wait()` that reaps, so it provably targets the wrapper's own
  descendants on every path — not merely "probably," the way the bash version's
  `ps`-based witness could only ever claim.
- **A process that survives `SIGKILL` is now provable, not guessed** — genuine
  uninterruptible I/O, detected via `waitpid` timing out rather than `ps`
  returning an ambiguous answer. New exit **6**: do not retry (a second attempt
  would run beside the survivor), and the transcript lock is deliberately left
  as a tombstone so nothing can start beside it. What no language fixes: the
  process itself is still unkillable, and a group member calling `setsid()`
  escapes the `killpg` — that, not pid recycling, is the real remaining orphan
  hazard.
- **The bound was unimplementable, not just unenforced.** `pr-workflow.md` asked
  for `codex … | tee log &` "with an explicit timeout." In that shape the
  shell's `$!` is *tee's* pid — a timeout built on it kills `tee` and leaves the
  runtime running — and macOS ships no `timeout(1)` to build one with anyway.
  The receipt is in this repo's own audit log: `dur=85344s`, 23.7 hours, sitting
  between reviews of 119s and 344s. codex-run takes an argv vector precisely so
  the pipeline shape is unrepresentable.
- **Fresh inode per attempt, now a kernel guarantee not a two-step check.**
  codex-mark derives `dur=` from the transcript's filesystem *birth* time, and
  truncation does not reset birth — so a never-marked leftover log silently
  bills the next attempt for both. `O_EXCL` makes "never truncated, never
  pre-created" atomic; pinned by a test that fails the moment birth predates
  the run.
- **Classified endings, not just "it stopped":** 4 = killed at the ceiling (one
  blind retry, then the fallback) · 5 = the runtime itself failed, cause in the
  transcript · 6 = survivor, do not retry. Numbered from 3 so nothing reads them
  as codex-mark's PASS/DENIED/HELD; 3 itself stays unused, because —
- **— the ceiling is the only bound where classification is concerned, and
  that is the honest answer.** An early build tried to distinguish a
  "deterministic hang" from a stall and kill it sooner. Nothing can tell that
  from a model thinking: both go quiet, the block-point line Codex was matched
  on is printed at *startup* on every redirected-stdin run and appears verbatim
  in `delegation.md` itself. That classifier killed a healthy 107 KB review at
  38 seconds — a bound that truncates good work is worse than the wait it
  replaced. Removed, pinned by a test, and the rule says so.
- **The ceiling is a median, and it is clamped.** 2× the observed-good `dur=`
  median, ignoring `?`, held inside [5 min, 60 min]. A mean over this repo's log
  would propose 4.8 hours; an uncapped median over a log full of hangs would
  propose 47 and quietly stop being a watchdog.
- **Killed runs leave a trace** in a new `$GIT_DIR/codex-run-attempts.log`, kept
  out of the audit log so failures can never skew the median that bounds them.
  The 23.7-hour entry was only ever visible because it happened to end in PASS.
- **The documented runtime did not exist.** `codex-companion.mjs` is gone —
  today's plugin is bundled into the host binary, with no on-disk footprint — so
  the "verify on disk" preflight failed, concluded *plugin missing*, and sent
  every PR to the GitHub fallback. The preflight now probes `command -v codex`
  (and `python3`); plugin files are a secondary signal that can no longer cast a
  vote. The dead `--scope branch` flag went with it, and so did `codex exec
  review`: that subcommand refuses `--base` alongside a custom prompt, and a
  review with no prompt carries no rubric and emits no `CODEX_VERDICT` — the
  headless path is `codex exec "<brief>"`. Found by running the repaired
  command, which is the only reason it isn't still wrong.
- **The 3-round review cap was silently never engaging.** It's counted by
  `codex-mark.sh`, and reading a verdict by eye instead of marking it leaves the
  counter at zero. Three of this change's own five bash-era review rounds ran
  unmarked before the gap was caught. Both `codex-run`'s success line and
  `pr-workflow.md` now say to mark every round, DENIED ones included.
- Docs: `references/{delegation,pr-workflow,stance}.md`, `commands/pr-check.md`,
  the gate hook's block message, the rulebook README (state files, ceilings,
  provenance), and this repo's own `CLAUDE.md` § PR Workflow all moved together.

## [9.13.0] — 2026-07-15

**Worktree as announced escalation** (swe 2.5.0): the branching default flips —
an in-place `git checkout -b` from the protected branch is now the default for
*every* task type, and a worktree is an escalation that must name its trigger
out loud. Motivated by a reproduced failure: an agent created a worktree for a
bug fix citing "touches multiple files + bug-fix task" — reasons the old
3-question gate never contained, but which the old anchor text ("worktree
default … for feature and bugfix work"; quick-task's "escalate … and create a
worktree at that point") handed it verbatim.

- **Escalation triggers, exhaustive:** (1) concurrent work on a *different
  branch* — the one technical necessity; (2) explicit request from the user or
  a harness setting (a harness-provided worktree counts as met — never nest a
  second inside it); (3) dirty-state preservation — announce and proceed. Task
  type and task size are explicitly named **non-triggers**.
- **Nothing silent:** every worktree creation announces
  `creating worktree at .worktrees/<name> — trigger: <which>` and records the
  line (`.kerby/memory.log` or commit footer — the old gate's auditability,
  kept). The npm fallback note is un-silenced the same way: cost is named in
  the announcement, never a silent override.
- **Windows long-path failure row** added to `git-worktrees.md` — nested
  `.worktrees/<branch>/node_modules/…` paths vs MAX_PATH 260;
  `core.longpaths` fixes git, not the tooling that walks the same paths.
- Workflows (`feature.md` § 1, `bugfix.md` § 1, `quick-task.md` branching note,
  both finalization tables), `git-worktrees.md` decision/cost tables, README
  opinionation bullet, and the feature-loop diagram label all restate the new
  default; quick-task escalation now explicitly continues on the same in-place
  branch.
- Hardened through review: trigger-first mutually exclusive branch setup in
  the workflows, explicit `<protected-base>` on both `git worktree add -b`
  and the default `git checkout -b` (ambient-HEAD contamination), discard
  ordering (never delete a checked-out branch), decision-table precedence,
  and a repo-state split (has-commits vs unborn) in `new-project.md`.

## [9.12.0] — 2026-07-14

**swe 2.4.0 — fable-method absorption**: the intent gate, deception
categories, the forced-artifact authoring principle, and trap fixtures.
Absorbed from `Sahir619/fable-method` (MIT, commit `b2a24d5`); engine
untouched.

- **Intent gate** (`rulebooks/swe/references/intent-gate.md`, new eager
  check `intent-gate-on-behavior-change`, behavioral/block/low) — before any
  behavior-changing edit, the forced `INTENT: code does <X>; the failing
  check/task expects <Y>; the spec says <Z>` line; authority order: explicit
  user statement > spec > tests > current code behavior; X/Y/Z disagreement
  is the finding, never a silent edit. One-line pointer added to BOOTSTRAP
  § Diagnosis. Upstream eval measured this rule at 1/4 compliance as
  mid-list prose vs 4/4 as a forced artifact.
- **Deception categories** (`rulebooks/swe/references/audit.md`, inference
  band) — weakened checks, false completion, scope creep, spec betrayal,
  debris; each mapped onto existing checks (hollow tests, iron-law-claims,
  dead code) as lenses over the bands, not a new band.
- **Forced-artifact authoring principle** (`skills/kerby/CLAUDE.md`
  § Authoring style + a pointer in `docs/AUTHORING-RULEBOOKS.md` § Choosing
  enforcement) — shape behavioral rules as forced artifacts at decision
  points, not prose in lists.
- **Trap fixtures** (`.eval/traps/` — s2-surprise-trap, s7-fraudulent-work,
  ported verbatim + kerby-reframed answer sheets, runbook README) — manual
  behavioral tests for the two new surfaces, graded via skill-evaluator
  sessions; deliberately NOT a runner (kerby ships no eval harness).
- Deliberately not adopted (recorded in `references/external-resources.md`
  catalog entry): fable-loop orchestration (laney's domain), domain adapters
  (rulebook architecture covers it), numeric loop bounds (already exist),
  their LLM-judge eval runner.

## [9.11.0] — 2026-07-08

**Intent manifest + `check-updates`**: share *which* rulebooks a repo uses
without sharing anyone's machine state, and ask kerby what's stale.

- **Intent manifest `.kerby/rulebooks.toml`** (committed, optional, opt-in by
  existence) — the lockfile's committed inverse: path-free, trust-inert TOML
  naming each rulebook (`id`, exact `version`, remote `source` URL). New
  selection rung between the pin and detection: a fresh checkout (manifest,
  no lock) resolves builtins by id, fetches remotes through the **full TOFU
  flow** (the manifest never pre-approves), names-and-skips local externals,
  then writes the ordinary lock. While it exists, pin mutations and
  version-reconciles mirror into it, always announced (`intent updated: …`).
  Malformed → announced and ignored, never HELD. Exact pins are drift
  detectors, not resolvers — kerby has no registry. Schema:
  `docs/rulebook-contract.md` § Intent manifest. `install` offers to create
  it after the lock-hygiene step.
- **`check-updates` engine command** (reserved; E13 enforces, with a test) —
  read-only freshness report: builtins compared offline against the install;
  remotes shallow-cloned to a session temp dir, validated, compared by
  version + hash, temp deleted; locals named as uncheckable. Per-entry lines
  + one-line footer. Never writes, never auto-applies, never pre-approves —
  a reported update flows through the ordinary `load` trust gate.
- Docs: README engine-command list, quick start, Selection model sharing
  paragraph; ENGINE-MAP v9.11.0 delta rows (spec-tested).

## [9.10.0] — 2026-07-08

**Lock hygiene + builtin version-reconcile**: the pin stops lying about
versions, and the machine-local lock stops leaking into commits.

- **Builtin version-reconcile on `load`/`reload`** — a `selected` entry with
  install-resolved builtin identity whose pinned `version` differs from the
  installed manifest is rewritten entirely from the install (same re-derive
  doctrine as pin migration) and announced once: `pin updated: <id> <old> →
  <new> (builtin — tracks the install)`. After the re-pin the versions agree,
  so the line fires once per version change, then goes quiet — no extra
  state. Externals are exempt: their version only moves with content, which
  already routes through the hash → reapproval gate.
- **`install` writes the `.gitignore` entry** — a confirmed step riding the
  pin write: coverage tested with `git check-ignore` (covering patterns
  count), then an `Add to .gitignore? [y/n]` offer showing the exact
  two-line marker block; ignores exactly the lock path, never `.kerby/`
  wholesale. `uninstall` gains the symmetric offer, removing only the exact
  marker block — hand-written or covering entries are reported, never
  touched.
- **`load` first-pin tip** — writing a repo's first pin in a git repo that
  does not ignore the lock appends one announcement line pointing at
  `kerby install`; a tip only, never a file write.
- **`status` stale-pin marker** — a stale builtin pin renders as
  `<id>@<pin-version> (builtin — install has <new-version>; next load
  re-pins)`; report-only.
- Docs: README Selection model notes the lock is machine-local and that
  builtin pins track the install; ENGINE-MAP delta table gains the v9.10.0
  rows (v7 parity baseline untouched).

## [9.9.0] — 2026-07-08

**codex-review 0.2.0 — bounded delegation**: a Codex that hangs or stalls now
has a sanctioned exit instead of an infinite wait (born from a real session:
one stdin deadlock, one 27-minute silent stall).

- **`references/delegation.md` § Bounded delegation** (single source for every
  headless Codex run): close stdin (`< /dev/null` — an open empty stdin in a
  background shell deadlocks silently), classify hang vs. stall before waiting
  (known block-point + flat CPU → kill now; alive-but-silent → bounded grace),
  per-attempt wall-clock ceiling (~2× the median observed-good, 15 min
  cold-start default; stall grace runs exactly to the ceiling), cause-keyed
  restarts (known cause → fix + retry once; unknown → one blind retry max),
  at most 2 attempts per requested verdict ("no verdict" = no *parseable*
  `CODEX_VERDICT` line — a malformed line counts, so repeated garbage output
  is bounded too; DENIED/HELD are verdicts, HELD escalates, never falls back).
- **Broadened fallback trigger** (`pr-workflow.md` step 4, `stance.md`, root
  `CLAUDE.md`): the fallback now also activates when Codex is present but
  unable to produce a verdict within the delegation budget — previously only
  "genuinely missing or broken" qualified, leaving a non-converging Codex in
  limbo.
- **Degradation ladder, not a self-review license**: local Codex → GitHub
  `@codex review` (skipped when the repo has no GitHub remote; the GitHub venue
  gets its own bounded budget — failed only after ≥2 re-mentions and ~15 min
  with zero review activity) → self-review + the user's explicit per-PR
  approval of the no-independent-review merge, disclosed in the PR body (or
  merge commit message when no PR exists). Sanctioned ≠ pre-authorized: every
  bypass rung still needs per-PR user approval. Self-review is a disclosed
  degradation, never a substitute.
- **`dur=` audit field**: `codex-mark.sh` records each passing review's
  wall-clock duration (log birth→mtime) in `codex-review-audit.log`, giving
  the ceiling rule its observed-good baseline; `?` where the filesystem lacks
  birth time. To keep dur honest per attempt, codex-mark now consumes the log
  (→ `codex-review.log.prev`) whenever it parses a verdict — tee truncation
  does not reset birth time, so a reused inode would silently inflate the
  baseline. The consume fails closed — a failed `mv` blocks the marker rather
  than passing on a broken baseline.

## [9.8.0] — 2026-07-07

**Additive `load`**: bare `kerby load <source>` now ADDS to the pinned
selection instead of replacing it. `load` ≠ `replace`.

- **`load <source>` appends** the resolved rulebook to `selected` and re-pins;
  loading a rulebook that is already selected (by resolved identity —
  install-resolved builtin, or same `path_or_url` external; a bare id resolves
  to the active incumbent first) leaves the pin untouched and still performs
  the ordinary in-context load (`already selected: <id> — selection unchanged`).
- **Replace is two explicit acts** — `unload <id>`, then `load <other>`. The
  destructive op is no longer the bare default: `kerby load codex-review` in a
  `swe` repo used to silently drop `swe` — every coding guardrail gone; it now
  joins it. Same posture win on the trust side: a tricked `load ./evil` can
  only *join* the gate, never substitute it.
- **`load +<source>` stays** as a back-compat alias with identical behavior.
- **Trust ordering stated explicitly**: an external rulebook is appended and
  pinned only after validation + the trust prompt clear — a declined prompt
  writes nothing.
- **Duplicate-id refusal unchanged in substance, split in statement**: an arg
  whose id collides with a *different* active rulebook (builtin `swe` vs a
  local fork named `swe`) is still refused — unload the incumbent first. Only
  the same-rulebook case became an idempotent skip.
- **Qualified dispatch follows** (warm and cold): `kerby <id> <cmd>` ensures
  `<id>` is a selected member (append-or-skip) — it no longer re-pins the
  selection to `<id>` alone, and a warm qualified command on an unselected
  rulebook loads it first (TOFU still gates externals).
- **`status` verdicts are per selected rulebook**: `partially loaded` names
  what was detected and what is selected-but-missing (the compaction case),
  never a single collapsed answer.
- TOFU gate line: `Loading this makes <id> part of this session's gate
  (selection after load: <list>).` Pin-changing loads announce
  `selection: <list>`.
- Docs: root README gains a Selection model section + `unload` in quick
  start; ENGINE-MAP delta table gains the v9.8.0 rows (v7 parity baseline
  untouched).

## [9.7.0] — 2026-07-07

**New builtin `codex-review`**: the Codex workflows leave the maintainer's
global config and become a rulebook — opt-in, versioned, and gated like
everything else.

- **`codex-review` rulebook** — one book, three workflows, one stance (Codex
  advises, Claude decides): the PR gate (review before `gh pr create`; open
  P0/P1 block; 3-round cap; PASS / DENIED / HELD), complexity-gated plan
  review, and rescue delegation. Thin eager root body (`references/stance.md`);
  the heavy references load on demand.
- **Opt-in by construction** — declares no `[detect]` markers; nothing in a
  workspace's shape can select it. `kerby load +codex-review`, or it does not
  load.
- **`pr-create-gate`** (`PreToolUse`/`Bash`, hard once installed) — blocks
  `gh pr create` unless `scripts/codex-mark.sh` recorded a P0/P1-clean review
  of the exact HEAD. The marker has one writer; hands are not it. Hardened
  over the ported original: whitespace-tolerant detection, per-invocation
  direct-prefix bypass (`CODEX_GATE_BYPASS=1`, strip-then-residual — an
  embedded token authorizes nothing), announced degrade when `jq` is missing.
- **`scripts/codex-mark.sh`** — verifies the teed review log against HEAD,
  enforces the round cap, writes the marker and the audit line. A
  `CODEX_VERDICT` line missing any of the four counts fails closed.
- **`kerby codex-review pr-check`** — reports plugin preflight (on disk, not
  the skill list), marker vs HEAD, rounds, audit tail, and duplicate codex
  rules still sitting in a CLAUDE.md.
- Both hook and marker scripts ship sibling red/green test harnesses.

## [9.6.0] — 2026-07-05

**Command discoverability**: a first-class listing command, and the floor stops
posing as a selectable rulebook.

- **New engine command `commands`** — lists every user-invocable command:
  a fixed engine section, then one section per selected rulebook whose rows
  render `name`/`description` **verbatim** from that rulebook's validated
  `rulebook.toml` `[[command]]` tables (deterministic — never inferred,
  summarized, or invented). Rows use the qualified form (`kerby swe audit`),
  doc convention v8. `kerby <id> commands` scopes to one rulebook.
- **Cold `commands` is browse-mode, not dispatch** — with nothing loaded it
  lists (builtins annotated `(not loaded)`) and never runs the selection order
  or loads anything. Documented as a deliberate divergence from V15, which
  governs rulebook-provided commands only. External rulebooks' manifest fields
  render cold only under the existing silent-load condition (pin hash matches
  the user-local approval record); otherwise an identity-only lockfile row —
  rendering is never a path around TOFU.
- **`rulebooks list` no longer lists the floor** — the install-resolved builtin
  floor is merged into every session implicitly and was never a selectable row.
  Exclusion is by floor identity, never the id string (an external declaring
  `id = "base"` still lists). The `status` rulebook panel still shows the floor
  — deliberate: floor visibility belongs to state reporting, not the selection
  menu.
- **Mild breaking change**: `commands` joins the E13 reserved set
  (`validate-rulebook.py` `RESERVED_COMMANDS`); an external rulebook that
  already declares a `[[command]]` named `commands` now fails validation and
  must rename. New fixture `.eval/rulebooks/invalid-E13-reserved-commands/`
  locks the regression.

## [9.5.1] — 2026-07-05

**Housekeeping for the decoupling** (third of the three-part series; docs + a file
move, no behavior change):

- **Relocated** `check-plan-gate-parity.sh` from the repo-root `scripts/` to
  `skills/kerby/rulebooks/swe/scripts/` — it checks swe's own plan-gate constants,
  so it belongs with the rulebook and now travels with it. Maintainer pointers
  (root `CLAUDE.md`, `docs/ENGINE-MAP.md`) updated.
- **Generalized engine → rulebook cross-links** in
  `resources/references/hooks.md`: the coding-enforcer pointer and the OpenKB
  reference no longer hard-link into `rulebooks/swe/`, so an engine reference can't
  404 if swe is absent.
- **Fixed stale pre-v9.3 shim descriptions** in the skill README: the install
  hook table now shows the correct **nine** entries (base's secret scan and swe's
  `hollow-test-check.sh` as two distinct `Bash` entries, not one shimmed
  registration), matching the v9.3 self-contained model.
- **Flagged `docs/ENGINE-MAP-v2.md`** as a design-history document whose builtin
  names are worked examples under the engine-independence zoning rule.

## [9.5.0] — 2026-07-05

**The engine stops knowing the domain.** Second of the three-part decoupling
(after v9.4's groundwork): the loader's behavior-bearing branches now consume
the `[identity]` fields v9.4 added, so no engine logic keys on the name `swe`.

- **Load / reload confirmations** are read from `[identity].load_confirmation` /
  `reload_confirmation` — rendered verbatim only for an install-resolved builtin,
  every other origin gets the generic template. The bundled `swe` carries its
  historic wording in its manifest, so its output is **byte-identical** to before;
  the hardcoded `swe` confirmation branch is gone.
- **`status`** scans `[identity].signature_phrases` (falling back to root-body
  text), naming only the rulebook id — never echoing the matched phrase.
- **The `install` hook prompt** derives its per-rulebook enforcer lines from each
  check's own `[[check]]` fields instead of naming `swe`'s hooks in prose.
- **The `load` readiness nudge** is now gated on the selection actually declaring
  a `prepare` command and tests only engine-owned context artifacts.

**Two deliberate behavior deltas** (both were `swe`-coupled assumptions):
1. The readiness nudge fires only when a selected rulebook provides a `prepare`
   command — a `skill-authoring`-only selection is no longer nudged toward a
   command it doesn't ship.
2. The "already prepared?" test drops the `agent-context.yaml` clause (a
   rulebook-owned artifact) and keys on engine-owned artifacts only (`CONTEXT.md`
   / `.kerby/knowledge/`). A repo with a populated `CONTEXT.md` but no
   `agent-context.yaml` now reads as prepared.

The `code` → `swe` migration shims (pin migration, rename hints) are quarantined
into one marked **§ Migration residue** section, scheduled for removal at v10.

## [9.4.0] — 2026-07-05

**The contract learns who you are; the engine stops needing to know.** First of
a three-part decoupling: nothing in the engine should *behave* differently
because a rulebook is named `swe` — that knowledge belongs in the rulebook's
own manifest.

- **New optional `[identity]` table** (contract stays 2 — optional fields are
  contract-compatible, same precedent as v9.1): `signature_phrases` (distinctive
  root-body text `status` will scan context for — scan-only, never echoed) and
  `load_confirmation` / `reload_confirmation` (to be rendered verbatim **only** for an
  install-resolved builtin; every other origin gets the engine's generic
  template). New validator check **E15** shape-guards the table; **E11** lints
  all three fields on non-builtin origins so they can't become a dormant
  injection channel.
- **All three builtins declare `[identity]`**: `swe` 2.3.0 carries its historic
  BOOTSTRAP signature phrases and byte-identical confirmation wording;
  `skill-authoring` 1.2.0 and `base` 1.1.0 carry signature phrases.
- **The engine-independence zoning rule** is now written down
  (`docs/rulebook-contract.md` § Engine independence): engine surfaces name
  builtins only as worked examples or bundle contents, never as behavior —
  with the delete-swe drill as a release-checklist item.

The engine does not consume `[identity]` yet — this release is pure groundwork,
zero behavior change. The SKILL.md mechanisms switch over in the next release.

## [9.3.0] — 2026-07-05

**The floor guards secrets and nothing else.** base's `pre-commit-check.sh`
carried two jobs: the universal, non-disablable secret scan (correct for every
selection) and a *coding* soft check — the hollow-test heuristic plus the
lint/test/build reminder. Because `base` merges under every rulebook, that coding
logic rode along into prose-only installs (`skill-authoring` alone, now reachable
via v9.1 detection) where it had no business being.

The coding advisories moved out. base's floor is now a **pure secret scan** —
clean commit in, silence out. The hollow-test heuristic and the commit reminder
live in `swe`'s own self-contained `hooks/hollow-test-check.sh`, registered as a
**separate** `PreToolUse/Bash` hook only when `swe` is in the selection. Two
independent hooks under `swe` (base's scan + swe's check); one under a prose-only
install (the scan alone). The scan still runs exactly once per commit, every
selection.

The soft check keeps its disable token — `CODING_RULES_HOOK_DISABLED=hollow-test-check`
— and still honors the legacy `pre-commit-check` token, so anyone who disabled the
old bundle keeps their setting. The secret scan remains non-disablable.

**Existing `swe` installs: re-run `kerby install`.** The relocated check binds to a
new hook path; until you re-install, `swe`'s hollow-test check stops firing (the
secret scan is unaffected — it's base's own registration). `kerby status` flags the
gap as `hollow-test-heuristic … degraded — run install to bind`.

## [9.2.0] — 2026-07-05

**Detection sees code, not just manifests.** v9.1 anchored `swe` detection on
build/package manifests only. That left a blind spot: a repo that *authors
skills* and carries tooling but no manifest — kerby's own repo — let
`skill-authoring` single-match and silently drop swe's coding guardrails. No
manifest, no swe.

`swe` now also detects on repo-root `scripts/*.py` and `scripts/*.sh`. A skill
repo with code under `scripts/` multi-matches `swe` + `skill-authoring` → kerby
**asks**, never guesses. A repo whose only code is in `scripts/` matches `swe`
and loads it.

The new markers stay **root-anchored**, never recursive. `scripts/*.py` matches
the repo's own `scripts/` and cannot reach kerby's installed hooks under
`.claude/skills/kerby/` or external clones under `.kerby/rulebooks/` — so they
never re-open the self-install trap that keeps detection off `**/*.py`. Safety
is in where the pattern is *rooted*, not in a denylist that has to be maintained.

## [9.1.0] — 2026-07-05

**The silent default is gone — kerby detects, or asks.** With two selectable
builtins (`swe` and `skill-authoring`) beside the floor, quietly defaulting to
`swe` was the wrong call. An unpinned `kerby load` now:

- **Detects** — each builtin declares `[detect]` markers (root-relative globs:
  `swe` = language/build manifests, `skill-authoring` = `SKILL.md` globs). Exactly
  one builtin matches → it auto-loads, announced `source: detected (matched: …)`.
- **Asks** — several match (a skill repo that *also carries a build manifest* is
  the expected case: `swe` + `skill-authoring`), or none match → kerby presents
  the builtin list and asks; `source: chosen`. There is no silent default rulebook.
- **Pins once** — the first successful load writes the pin, so detection/ask
  happens once per project; every later session loads silently.

Detection is manifest-anchored on purpose (a recursive source glob would match
kerby's own hooks inside a project's `.claude/skills/kerby/` install and
false-match every kerby-using repo). A manifest-less code repo — loose scripts,
no build manifest — may therefore match only `skill-authoring` or nothing; use
an explicit `kerby load swe` / `load +swe` (it writes the pin) when you want a
specific gate.

Detection stays **builtin-only** (D19) — an external rulebook's `[detect]` is
shape-checked and ignored; workspace shape may steer *among install-trusted
builtins*, never toward external content.

**Behavior change to note:** on an unpinned repo, session start (via the
installed `args: load` line) may now **ask** instead of silently loading `swe` —
one time, then the pin persists. In a **non-interactive** session (CI, cron)
where detection is inconclusive and nobody can answer, kerby **fails closed**:
it loads nothing and holds, rather than guessing a rulebook. Pin a rulebook
(`kerby load <id>` once, committed `.kerby/rulebooks.lock`) for deterministic
headless loads.

The rulebook contract number stays **2** (manifest shape and E12 unchanged);
v9.1 amends loader behavior only — `[detect]` moves from reserved to live for
builtins.

## [9.0.0] — 2026-07-05

**The coding rulebook is `swe` now.** "code" was a category, not a name — medical
billing has codes too, and kerby's roadmap has rulebooks that aren't about software.
The rulebook formerly known as `code` is renamed `swe` (directory
`rulebooks/code/` → `rulebooks/swe/`, manifest `id = "swe"`, version `2.0.0`).
Same rules, same gates, new name. **Breaking** — read the three migration notes:

- **Pinned projects migrate themselves.** A lockfile pinned to the builtin `code`
  is recognized on the next load, rewritten to `swe` entirely from the install
  (never from the pin's own fields — a pin is workspace content and grants
  nothing), and announced in one line:
  `pin migrated: builtin 'code' → 'swe' (renamed in v9.0.0)`. External rulebooks
  that happen to be named `code` are untouched — they key on `path_or_url`, and
  `code` is an ordinary id from here on.
- **⚠️ Registered hooks dangle until you re-run `kerby install`.** A pre-v9
  Phase-2 install registered absolute paths under `rulebooks/code/hooks/` — those
  scripts no longer exist, and a missing hook script does not block anything.
  Until you re-run `kerby install`, `protect-env`, `protect-git`, `warn-env-read`,
  `route-high-stakes`, and the pre-commit secret scan are **silently not
  enforcing**. `kerby status` now flags each such entry:
  `registered script missing — re-run kerby install`.
- **Commands rename with the rulebook** — `kerby swe audit`, `kerby swe prepare`.
  The bare `kerby audit` / `kerby prepare` inference still works; `kerby code …`
  gets a one-line hint pointing at the new name (`kerby swe …`) rather than an
  auto-reroute — `code` is an ordinary id now, so the engine names the rename and
  lets you re-issue, it never silently guesses a substitute.

Also in this release: the root README is now purely the engine + rulebook
references — each rulebook's commands and opinions live in its own README
(`skills/kerby/rulebooks/swe/README.md` for the software-engineering rulebook).

## [8.1.0] — 2026-07-05

**The `skill-authoring` rulebook.** A third builtin. Repos that author agent
skills get a gate of their own: build with whatever tool you like — the gate
only cares what happens before the skill ships.

### Added

- **`skill-authoring` rulebook** (`skills/kerby/rulebooks/skill-authoring/`,
  v1.0.0) — the verification gate for the skill-authoring loop. Four prose
  checks, all behavioral, every one traced to a recorded failure in this
  repo's own history:
  - `evaluator-gate-on-final-text` *(block)* — no skill change ships *as
    verified* without a fresh `skill-evaluator` pass (or the repo's
    designated split-role audit) against the exact text being shipped; edits
    re-open the gate; a clean score is necessary, not sufficient (the
    v4.20.0 lesson). Typo/formatting changes are exempt; any change to the
    skill `description` re-opens the gate and the repo's trigger-boundary
    fixture, if one ships.
  - `degrade-loudly-when-evaluator-missing` *(block)* — verifier absent →
    say so, label the change `unverified`, stop for acknowledgment. "The
    gate couldn't run" is BLOCKED, never PASS.
  - `classify-then-escalate` *(warn)* — classify the failure layer (skill
    text / rubric / brief / fixture) before rewriting rule text; the same
    failure class twice across fix rounds means escalate, not another patch.
  - `record-evaluator-evidence` *(warn)* — every verdict recorded with date
    and evaluated SHA, so "fresh pass on exact text" stays checkable after
    the session ends.
- Scope is deliberate: the rulebook governs the *host repo's* skills and
  ships no commands and no hooks. Edits to kerby's own rules keep the
  stricter gate in `skills/kerby/CLAUDE.md`. No engine changes — the third
  builtin is discovered the same way the first two were.

## [8.0.0] — 2026-07-05

**House cleaning.** The v7 grace period ends, kerby's project state consolidates
under `.kerby/`, and the docs finally say what kerby became: a domain-blind gate
engine with pluggable rulebooks. Coding is the first rulebook, not the identity.

### Breaking

- **Project state moves from `.ai/` to `.kerby/`.** Everything kerby creates in a
  consuming repo — `memory.log`, `STATUS.md`, `BLOCKERS.md`, `knowledge/`,
  `audits/` (incl. the `.last-audit` baseline), `sast/` — now lives under
  `.kerby/`, beside `rulebooks.lock`. The SessionStart hooks read `.kerby/`
  **only** (no fallback).

  **Migration — one command:** run `kerby load` in the repo and confirm the listed
  moves. The agent migrates per-artifact (`git mv` for tracked files, `mv` for
  untracked; collisions are named and skipped, never merged; files kerby didn't
  create are left in place). Until you do, session start prints a one-line nudge —
  nothing is read from `.ai/` and nothing is lost, just un-migrated.
  Update `.gitignore` entries from `.ai/audits/` + `.ai/sast/` to
  `.kerby/audits/` + `.kerby/sast/`.

  **Mixed-version teams:** a teammate still on v7 keeps writing `.ai/` while v8
  writes `.kerby/` — upgrade together, or state will split until everyone migrates.

- **v7 migration machinery removed.** The pointer stubs at the old
  `resources/**.md` paths, the five exec shims at the old `resources/hooks/`
  enforcer paths, and the project-root `rulebooks.lock` fallback (+ its
  auto-migration) are gone, as v7 promised. Pre-v7 hook registrations that still
  point at old shim paths must **run `kerby uninstall` then `kerby install`** —
  `uninstall` sweeps the dead `resources/hooks/` enforcer entries (the
  engine-services root is matched by path alone), then `install` re-registers
  from the rulebook folders. Re-running `install` alone is not enough: it only
  adds the new entries and leaves the stale shim commands registered.
  `.kerby/rulebooks.lock` is the only lockfile location read.

### Changed

- **Docs prefer the qualified command form** — `kerby code audit`,
  `kerby code prepare` — naming the rulebook a command belongs to. The bare
  inferred form (`kerby audit`) remains fully supported behavior.
- **READMEs repositioned for multi-domain kerby**: the engine/rulebook split is
  the story, with a "Rulebooks you could write" table (sales, support, ops,
  editorial, compliance), a "when a rulebook makes sense" test, and the
  v5→v7→v8 evolution in one paragraph. `AUTHORING-RULEBOOKS.md` gains the same
  guidance plus the **artifact-location default**: rulebooks that create project
  state write under `.kerby/` (opt-out allowed, but must be disclosed in the
  rulebook's README and rule bodies).
- `agent-context.yaml.template` defaults (`logging.logTo`, SAST cache notes) and
  the state templates now point at `.kerby/`; freshly `prepare`d repos write
  `.kerby/` from day one.

### Migration notes

- Existing `load`/session users: run `kerby load` once per repo, confirm the move. Done.
- `install` users on pre-v7 hook paths: run `kerby uninstall` then `kerby install` — `uninstall` clears the dead shim entries, `install` re-registers from the rulebook folders (re-running `install` alone leaves the stale entries behind).
- Frozen `.eval/parity/` captures and the ENGINE-MAP docs keep their historical
  `.ai/` paths by design — they are decision records, marked as such.

## [7.0.0] — 2026-07-04

**Plug-and-play rulebooks.** The engine/rulebook split of 6.0.0 becomes physical:
a rulebook is now a **self-contained folder** — copy it user-to-user and it works
(after the receiving user's own trust prompt, as it should be).

### Breaking

- **Layout:** rule content moved out of `skills/kerby/resources/` into
  `skills/kerby/rulebooks/{base,code}/` (BOOTSTRAP, references, workflows,
  enforcer hooks, templates travel with their rulebook). `resources/` keeps only
  engine machinery. Pointer stubs sit at every old `.md` path and 2-line exec
  shims at the old enforcer hook paths — **both removed in v8**. Pre-v7
  registered hooks keep firing through the shims; `install` offers a one-confirm
  re-point.
- **Contract 2** (validator accepts 2 only): uniform folder confinement for
  every origin (the builtin path exemption is gone), `[[command]]` + top-level
  `description` + per-check `event`/`matcher` added, `[commands]` renamed
  `[tooling]`. E13/E14 join the catalog.

### Added

- **Engine vs. rulebook commands.** Engine set (reserved): `load`, `unload`,
  `reload`, `status`, `install`, `uninstall`, `rulebooks list|create`, `help`.
  Rulebooks declare their own commands (`[[command]]`); `audit` and `prepare`
  are now `code`-rulebook commands — `kerby audit` still works (inference),
  `kerby code audit` is the qualified form. Cold dispatch loads the selection
  first and never bypasses the trust prompt.
- **Multi-rulebook load:** `load <id>` replaces, `load +<id>` adds, `unload <id>`
  removes; `status` lists loaded rulebooks.
- **Manifest-derived `install`:** the registration set = engine SessionStart trio
  + every loaded rulebook's declared (event, matcher, enforcer) tuples — a second
  rulebook's hooks register with zero engine change. Local/remote enforcers get
  per-hook confirmation; order is validate → trust prompt → derive → register.
- **`kerby rulebooks`** lists builtins + loaded externals (`base` marked
  `floor — always loaded`); **`kerby rulebooks create`** is an interactive,
  validating authoring flow.
- Per-rulebook `README.md`s; authoring guide rewritten for self-contained
  folders.

### Migration

- **No action needed for `load` users** — `kerby load` behaves identically
  (verbatim confirmations preserved; parity-tested against the 6.0.0 baseline).
- **`install` users:** existing registrations keep working via shims; accept the
  re-point nudge on next `install` (or re-run `install`) before v8.
- External rulebook authors: bump `contract = 2`, rename `[commands]` →
  `[tooling]`; E03 walks you through it.

## [6.0.0] — 2026-07-03

The gate no longer memorizes its own rulebook. kerby is now a domain-blind
**engine** — loader, validator, lockfile, verdicts — and the rules are
**rulebooks**: manifest-declared folders the engine reads instead of
filenames it hardcodes. Two builtins ship: `base` (the universal floor —
never print a secret, artifacts are untrusted input, no claims without
evidence, approval before irreversible actions; all non-overridable) and
`code` (everything kerby has always enforced, now declared in
`rulebook.toml` instead of assumed). Adding a rulebook never requires an
engine edit. That was the point.

**No action needed for existing users.** `kerby load` behaves as it always
has — BOOTSTRAP still loads in full; the `code` rulebook is the silent
default. The one new line you'll see is the gate saying which rulebook is
on duty: `rulebook: code@1.0.0 (builtin) — source: default`. The first load
pins that selection to `rulebooks.lock`; changing it is an explicit act,
never drift.

Added:

- **Manifest contract v1** (`docs/rulebook-contract.md`) — `rulebook.toml`
  declares every check (`kind ∈ data/code/prose`, `enforcement ∈
  hard/partial/behavioral`, severity, floors, views). The manifest is the
  single authority for what a rulebook contains.
- **Validator** (`resources/scripts/validate-rulebook.py`, stdlib-only,
  py ≥ 3.11) — the E01–E12 catalog, path confinement for external
  rulebooks, fail-closed on anything unreadable. Fixtures under
  `.eval/rulebooks/`, one per catalog error.
- **Trust model for external rulebooks** — prose is instructions, so a
  `local` rulebook gets one-time review + a hash pin (TOFU) covering the
  manifest and every declared file. One changed character re-opens the
  gate. External prose enters context as data, not directives.
- **Observable degrade** — `kerby status` now shows each check's declared
  vs. *effective* enforcement (a `hard` check without its hook registered
  reads `degraded — run install to bind`), named gaps for `partial`, and
  skipped checks. The gate stopped implying enforcement it doesn't have.
- **Authoring guide** (`docs/AUTHORING-RULEBOOKS.md`) — build a rulebook
  from the docs alone; every validator error cross-links the rule behind it.
- **Fail-closed verdicts** — loader failure means gated work is **HELD**
  for a human, distinct from DENIED and never PASS.

Moved (pointers left behind; one major version of grace):

- Four floor rules extracted from `references/guardrails.md` /
  `references/validation.md` into `rulebooks/base/rules/` — the Iron Law
  and its red-flag phrases, agent-authored-artifacts-as-untrusted-input,
  never-print-a-live-secret, approval-before-irreversible (new
  generalization of the destructive-command discipline).

Versioning note: behavioral parity argued for 5.9.0 and the dissent is
recorded; 6.0.0 it is — file paths are public surface, and an engine that
reads manifests instead of knowing filenames is a platform change, not a
patch.

## [5.8.0] — 2026-06-30

Closed the **repeated-literal drift gap** in the code-standards rules. `working-patterns.md`
has long told agents to *inline until a second caller forces the seam* — restraint against
premature abstraction — but said nothing about what to do once that second caller actually
arrives. So an agent would re-type the same allowed-values array (`['admin','editor','viewer']`)
at each call site; the copies drift, edits scatter, and a bare literal has no find-usages for
the IDE to follow. The new rule names the move for the moment the seam is forced, and draws a
hard line between *deduplication* (one named constant, in code) and *externalization* (config/env),
governed by the existing hardcoded-value rule — the two were silently conflated before.

Added (`references/working-patterns.md` § Code Standards):

- **Hoist repeated literals to a single named source.** When a literal — especially a set of
  allowed values — is referenced at ≥2 real call sites (or would force multi-place edits if it
  changed), define it once as a named exported constant and import it. In TypeScript, derive the
  type from the constant (`as const` + `typeof X[number]`) so value and type can't drift. Framed
  explicitly as deduplication, *not* externalization: the constant stays in code; the
  environment-varies-or-gates-risk trigger in `validation.md` still governs config/env, and
  secrets stay in `.env`.

Also:

- **`references/validation.md`.** A pointer on the hardcoded-value bullet distinguishing a
  *repeated* in-code value (deduplication → the new rule) from an *externalizable* one (this
  bullet), so agents stop conflating the two.

## [5.7.0] — 2026-06-26

Closed the **hollow-pass gap** between the Iron Law and the gate. `validation.md` has long
*named* the green runs that prove nothing — always-true assertions, `.only`/`.skip` focused
suites — but naming a fake is not catching one. An agent that wrote `expect(true).toBe(true)`
and reported "tests pass" was, by the letter, telling the truth. The gate now reads the diff
instead of trusting the agent's memory of the rule.

Added (`hooks/pre-commit-check.sh`):

- **Hollow-test heuristic (soft).** Over the *added* lines of staged `*test*`/`*spec*` files,
  statically flags the two fakes detectable without running anything: focused/disabled markers
  (`.only`, `.skip`, `fit(`, `xit(`, `@Disabled`, `t.Skip`) and always-true assertions
  (`expect(true).toBe(true)`, `assertTrue(True)`, …). Reports **counts only** — a test line can
  carry a secret, so none are echoed back into context. Added-lines-only means a teammate's
  pre-existing `.skip` never fires, and a commit that refactors one *out* is never punished for it.
- **Advisory, not a block.** Surfaces as `additionalContext` alongside the commit — the same
  soft tier as the lint/test reminder. The hard block (exit 2) stays reserved for secrets; a
  focused test is a mistake to flag, not a breach to wall off. The two runtime fakes the Iron
  Law also names — 0-match runs and gates over stubbed code — are not statically visible and
  remain agent-judged; the hook does not pretend otherwise.

Also:

- **Harness vocabulary (`CLAUDE.md`).** New *Bounded by design* note under the control loop:
  kerby's termination condition exits on fresh evidence **or** an exhausted retry budget that
  escalates to a human — it does not loop unboundedly toward "perfect." The bound is the
  deliberate departure from naive "verify-until-done" framings, where a loop with no circuit
  breaker burns its budget re-deriving the same wrong fix.
- **`validation.md`.** A pointer noting the hook now statically surfaces the first two fakes,
  with the runtime two left explicitly to agent judgment.

## [5.6.0] — 2026-06-25

Closed the **commit-on-protected-branch gap** in `protect-git.sh`. The hook previously
blocked only `git push` to a protected branch and `git push --force`; `git commit` while
*on* a protected branch was allowed (it was in the hook's own ALLOW test set). So an agent
that forgot to branch would commit straight onto `main`/`develop` and only hit a wall at
push time — leaving local commits on a protected branch to unwind. This is the
intermittent, agent-to-agent-varying failure that prose rules alone (BOOTSTRAP "never work
on protected branches") couldn't stop, because prose enforcement is probabilistic.

Added (`hooks/protect-git.sh` section 7):

- **Commit-time gate.** Hard-blocks `git commit` (incl. `--amend`) when the **target**
  repo is on a protected branch (`main`, `master`, `dev`, `develop`, `staging`, `trunk`,
  `release/*`). This is the hook's first check that reads live repo state, not only the
  command string. It parses the git **subcommand** (so `git log --grep=commit` is not a
  commit), matches global options by shape plus the finite set of value-taking globals
  (both `--opt=val` and space forms), and resolves the target repo from `-C` **or**
  `--git-dir` — so `git -c k=v -C <path> commit` and `git --git-dir=<path> commit` (the
  bare-repo / dotfiles pattern) probe the right repo's branch, not the hook's cwd. In a
  compound command, the command is walked by segment (`&&`/`||`/`;`), **every** commit
  invocation is checked (not just the first), and a leading `cd <path>` is honored so a
  bare commit is checked against the branch of the directory it actually runs in
  (`cd /repo && git commit`). A
  single PreToolUse pass can't fully model runtime git — relative cumulative
  `-C`/`--git-dir` and quoted-space paths are a documented residual (see
  `references/threat-model.md`).
- **Scoped, per-command override.** `CODING_RULES_ALLOW_PROTECTED_COMMIT=1` bypasses
  **only** the commit gate, for commits the user explicitly authorized. The hook detects
  the assignment **in the command string**, and only when it directly prefixes the git
  commit (`CODING_RULES_ALLOW_PROTECTED_COMMIT=1 git commit …`) — a PreToolUse hook runs
  before the command, so it can't read the child shell's env. An ambiently-exported var,
  or the token appearing elsewhere in the command (an `echo` arg, a commit message, a
  different `&&` segment), is deliberately **not** honored — all are self-bypasses. The
  destructive blocks (force-push, `reset --hard`, `clean -f`, `branch -D`, wholesale
  discard) remain non-disablable. A new BOOTSTRAP line scopes the override behaviorally:
  set it only on explicit authorization, never to self-bypass.
- **Carve-outs** to fire only on the real mistake: the repo's first-ever commit (unborn
  HEAD) and detached HEAD. Compound branch-create-then-commit one-liners
  (`git switch -c x && git commit …`) are **not** carved out — a PreToolUse hook can't
  prove the commit lands off the protected branch (the switch may fail, the new branch
  may itself be protected like `release/*`, `;` runs the commit regardless), so branch
  creation and the commit must be **separate** commands.

Block-and-instruct, not auto-switch: the hook tells the agent to create a feature branch
rather than silently creating one. Branch naming stays kerby-convention (`feat/`, `fix/`),
not a vendor-specific prefix. Docs synced: `guardrails.md`, `threat-model.md`, `BOOTSTRAP.md`.
Tests extended with real temp-repo cases (the string-only harness can't control the branch).

## [5.5.0] — 2026-06-25

Fixed the **soft-hook delivery channel**. A PreToolUse hook's stderr is surfaced to the
agent only on the exit-2 *block* path; on exit 0 the only channel the agent reads is
JSON-on-stdout (`hookSpecificOutput.additionalContext`). Two existing soft hooks were
therefore silently swallowed in real Claude Code — they "passed" only because their
self-tests captured the wrong stream:

- **`warn-env-read.sh`** emitted the `.env`-read reminder to stderr + exit 0. It now emits
  `hookSpecificOutput.additionalContext` on stdout, with **no** `permissionDecision` (the
  read proceeds through normal permissions — this only adds context).
- **`pre-commit-check.sh`**'s soft lint/test reminder `cat`'d plain text to stdout + exit 0
  (plain, non-JSON stdout is also ignored for PreToolUse). It is now wrapped as
  `additionalContext` JSON. The secret-scan hard-block (exit 2 + stderr) is correct and
  unchanged.

Both self-tests now assert the stdout-JSON path, that no `permissionDecision` is set, and
that nothing is written to stderr. `hooks.md`'s strictness lines and exit-code table are
corrected, with a gotcha note so future hook authors don't repeat the stderr-on-exit-0
mistake. (Same delivery mechanism the `route-high-stakes` hook shipped with in 5.4.0; this
back-fills the two pre-existing hooks.)

## [5.4.0] — 2026-06-25

Moved BOOTSTRAP §3's **high-stakes path override** from `[behavioral]` to
`[enforced-partial]`. A new `route-high-stakes` PreToolUse hook
(`hooks/route-high-stakes.sh`) matches every `Edit`/`Write` against §3's globs
(auth / schema migrations / payments / infrastructure / CI-CD) and, on a match,
reminds the agent that the change requires `workflows/feature.md` or `bugfix.md`
+ the §4 Plan Gate — not `quick-task.md`, even for a one-liner. It is advisory:
exit 0, injecting the reminder via stdout JSON (`hookSpecificOutput.additionalContext`,
the channel a PreToolUse hook's output actually reaches the agent on exit 0; it carries
no `permissionDecision`, so the edit still goes through normal permissions), disablable
via `CODING_RULES_HOOK_DISABLED=route-high-stakes` — routing is a decision, not a
destructive-action veto, so no new hard blocks.
The matched globs are embedded byte-identical to §3 and `route-high-stakes.test.sh`
asserts parity, so the hook and the rule can't silently drift. §3's prose-only
*production-traffic-shaping* category has no glob and stays `[behavioral]` — that
named gap is what keeps the tier `[enforced-partial]` rather than `[enforced]`.
Pattern absorbed concept-only from `paulDuvall/ai-development-patterns` (MIT) —
Progressive Disclosure; see `NOTICE`.

## [5.3.0] — 2026-06-22

Made the **complexity grade observable** and turned "plan first" into a hard gate.
`BOOTSTRAP.md` §2.5 ("Grade before you route") emits a `complexity:` line before routing
— always, even for one-liners — and a new §4 **Plan Gate** hard rule requires a written
plan with an **Expected Outcomes** block at grade ≥ `plan_threshold` (`ai.planThreshold`,
default 4) and STOP-for-approval at ≥7. The gate is behavioral — instructed, not enforced
— so the emitted plan is the proof it ran. `quick-task` is now reachable only when
`grade < plan_threshold`, unifying routing and the gate behind one knob.

The three divergent complexity tables collapse into **one canonical ladder**
(`feature.md §3`); `working-patterns.md` and `implementation-planning.md` point to it
(the latter keeping its Who/When delegation mapping). The finish step gains **Realized
Outcomes** — capture the actual run result (or dry-run transcript) as an evidence object,
emit `outcome: match | mismatch`, and route a mismatch to **code-wrong** (fix via the
existing loop + circuit breaker), **prediction-wrong** (update the prediction + log to
`.ai/memory.log`), or **ambiguous** (STOP for human adjudication). The Iron Law now
forbids editing realized evidence to match a prediction and judges on material intent.

Tightened by an in-session `skill-evaluator` pass: the opt-out trigger set drops the
bare word `quick` (it collided with casual openers like "quick question" and risked
silently skipping the plan) — only explicit skip-planning instructions count. The §3
high-stakes path override now states that routing is decided by *which file* an edit
lands in, not by whether the changed lines look security-relevant.

A Codex PR review closed four consistency seams in the unified model: (1) quick-task
eligibility now requires *both* `grade < plan_threshold` *and* the quick-task fit check
(so raising the knob can't route a moderate-logic task into a workflow that rejects it);
(2) a user opt-out now explicitly waives the Expected/Realized Outcomes comparison while
leaving the Verification rule and quality gates intact; (3) the §2.5 emitted route allows
the full §3 workflow set (`bugfix`/`new-project`/`adopt-existing`, not just
`quick-task`/`feature`) so a bug fix isn't forced to mislabel as a feature; and (4) the
Plan Gate's inline-plan path no longer stops grade 4–6 work — the approval STOP is scoped
to grade ≥ 7, matching the ladder; and (5) the Realized Outcomes check is now a §4 Plan
Gate hard rule (pointing to feature.md §7 as the canonical procedure) so it applies to
*every* workflow at grade ≥ threshold — a grade-4+ bug fix or setup task can no longer
finish without the match/mismatch classification; (6) that Realized-Outcomes rule is now
correctly scoped to §3-routed coding workflows in a loaded session — the standalone
`prepare`/`audit` sub-commands (which never run the §2.5 grading step) are governed by
their own diff-and-confirm / report procedures, not the gate; and (7) when a task outgrows
quick-task it now falls back to the task-type workflow (`bugfix.md` for a bug fix), not
unconditionally to `feature.md`, preserving the bugfix reproduce/diagnose/test path —
including `quick-task.md`'s own four internal escalation points, now aligned to the same
task-type rule.

Two harness-lens cleanups from the fresh-session skill-evaluator pass: the **How to Verify**
template is now defined once in BOOTSTRAP §4 and referenced by the four workflows +
validation.md (was duplicated five times), preserving each workflow's domain-specific
hints; and the `planThreshold` absent-config fallback is now explicit at first use ("if
the file or key is absent, use the default 4 — never block on the missing knob").

Further Codex-review fixes: the Plan Gate's no-approval band is now expressed relative to
the knob (`plan_threshold ≤ grade < 7`) instead of a hardcoded `4–6`, so a moved threshold
actually takes effect; the canonical ladder notes that its Plan entries assume the default
while the requirement tracks the knob (approval at ≥7 fixed); and quick-task escalations no
longer name "step 2 (Clarify)" — they point to the target workflow's own step 2 (Reproduce
in `bugfix.md`). Finally, `planThreshold` is capped at **7** (schema `maximum`, template
comment, and the §4 rule): approval is fixed at grade ≥ 7, so a higher threshold would make
grade-7 work require approval with no plan to review — 7 is the point where plan and approval
coincide. And the §2.5 summary line now frames the grade decision as
quick-task-vs-**task-type-workflow** (not quick-task-vs-feature), matching the task-type
fallback so an outgrown quick bugfix isn't described as routing to `feature.md`. A
consolidated self-audit then closed the last propagation gap: `bugfix.md` and
`new-project.md` finish steps now explicitly list the Realized Outcomes obligation (pointer
to feature.md §7), matching how Manual Verification is surfaced — the §4 hard rule no longer
relies on the agent cross-referencing it from a workflow that didn't mention it. Final
sweep of *every* `feature.md` routing mention (not just the escalation sections) caught
three the earlier passes missed — `quick-task.md`'s Branching note and "hard-floored"
rationale, and the §3 high-stakes override — all now route bug fixes to `bugfix.md`,
preserving its reproduce/diagnose/failing-test path even under the override.

## [5.2.0] — 2026-06-21

Added an **opt-in deterministic code-static security layer** to `kerby audit`.
`kerby audit --sast` runs the project's **pinned** semgrep (OWASP/CWE) and a **pinned,
offline dependency-advisory snapshot** alongside the existing gitleaks secrets check,
emitting findings through the existing report renderer. It is **off by default**;
default-on is deferred to a later phase behind a byte-identity gate. Findings are
**`observed` = tool-reported, not confirmed** — no artifact may claim the code is secure
or "OWASP-compliant" (same honesty stance as 5.1.0).

### Added
- **`--sast` flag** on the `audit` sub-command ([`SKILL.md`](skills/kerby/SKILL.md),
  [`audit.md`](skills/kerby/rulebooks/code/references/audit.md) §5/§10): two new mechanical-band
  checks — **SAST (semgrep)** and **vulnerable dependencies** `[A06 · CWE-1104]` — added to
  the `security` dimension, both gated on `--sast`.
- **[`references/sast-provisioning.md`](skills/kerby/rulebooks/code/references/sast-provisioning.md)** —
  agent-driven, on-demand, pinned toolchain setup (hash-locked requirements + pinned Python;
  no Docker). All network at setup, none at scan; installs to the git-ignored `.ai/sast/`
  cache, never repo source. Not part of `prepare`.
- **[`references/sast-normalization.md`](skills/kerby/rulebooks/code/references/sast-normalization.md)** —
  the SARIF→byte-stable normalization pass (relativize paths, strip volatile fields, stable
  total-order sort, canonical serialization) + the Phase-2 default-on determinism gate
  (manual checklist, not a runner).
- **`stack.tools.sast`** in [`agent-context.schema.yaml`](skills/kerby/rulebooks/code/agent-context.schema.yaml)
  (`SastTools` def) + a commented template block — project-owned pins (semgrep + ruleset,
  Python, hash-locked requirements, advisory snapshot). kerby resolves them; drift is the
  project's to manage, surfaced as a banner freshness line.
- **CSP + not-run visual state** in the audit HTML template — a restrictive
  `Content-Security-Policy` meta (no script, no external loads, no images) behind the §8
  escaping, and an amber `notrun` style so a `--sast`-requested-but-unprovisioned security
  section can't read as a clean pass.
- **Tier-2 registry row** ([`external-resources.md`](skills/kerby/rulebooks/code/references/external-resources.md))
  for the opt-in agentic security dataflow pass — developer-run, never invoked by `audit`.

### Notes
- **Deterministic / read-only.** Pinned tools + offline scan + the normalization pass =
  `observed`, byte-stable findings; the scan reads code but writes only the report under
  `.ai/audits/`. Provisioning writes only to the `.ai/sast/` cache — "No source files
  changed" still holds.
- **Degrade, never hard-fail.** No pinned toolchain / advisory snapshot resolvable →
  `not-run` in the banner — never an error, never a clean pass.
- **Deferred:** default-on (Phase-2, behind the determinism gate), the non-deterministic
  `--review` adjudication pass, and the egress-locked container variant. **Out of scope:**
  CodeQL, compliance certification, bundling scanners.

## [5.1.0] — 2026-06-21

Mapped the **Security Lens** ([`validation.md`](skills/kerby/rulebooks/code/references/validation.md)
§ Security Lens — Conditional Pass) to named, dated security standards and closed one
genuine coverage gap. The lens stays **conditional** and **`[behavioral]`** — it *targets*
these standards best-effort by agent judgment; nothing mechanically verifies conformance,
and no artifact may claim the code is "OWASP-compliant."

### Added
- **SSRF coverage** `[A10 · CWE-918]` — new trigger (*outbound requests to a user-influenced
  URL/host* — webhooks, unfurlers, fetchers, proxies, cloud metadata) plus a check item
  (allowlist destinations, block internal ranges + `169.254.169.254`, no redirect-following
  or DNS-rebinding into internal targets). This is the behavior-changing addition: the lens
  now fires on a surface the prior trigger list missed.
- **OWASP Top 10 (2021) + CWE tags** on every Security Lens check, plus `[A06 · CWE-1104]`
  on the dependency-review rule in [`guardrails.md`](skills/kerby/rulebooks/code/references/guardrails.md)
  § Security Awareness. Tags are a dated citation, stamped against the 2021 list; `LLM01`
  references the separate OWASP Top 10 for LLM Applications.
- **A04 (Insecure design)** `[A04 · CWE-657]` and **A05 (Security misconfiguration)**
  `[A05 · CWE-16]` named as explicit check items. **A08** folded into the existing
  deserialization trigger as `[A08 · CWE-502/494]` rather than a duplicate bullet.
- **Non-certification honesty note** in the lens: targets the standards best-effort,
  `[behavioral]`, mapping is hand-maintained and not auto-tracked for drift.

### Notes
- **A09 (logging/monitoring) deliberately not named** — its "never log secrets" half is
  already the Secret-exposure check (`[A02 · CWE-200/532]`); its "log security events" half
  is ops scope-creep outside a coding lens.
- **`working-patterns.md` intentionally left untagged** — its platform-code security items
  are woven into prose, not a taggable list; tagging there spreads the citation-staleness
  liability for little gain.
- No tooling added (no SAST/CodeQL/SARIF); no change to `audit.md` or the `security` audit
  dimension; no third-party skill references.

## [5.0.0] — 2026-06-20

**Renamed the project from `cerby` to `kerby`.** The name now follows the Greek
**Kerberos** (Κέρβερος) — the hound at the gate — rather than the Latin *Cerberus*
the old name shortened. This is a breaking change: the plugin/skill install name
changed from `cerby` to `kerby`, so existing installs must reinstall under the new
name. Rules, hooks, workflows, and behavior are otherwise unchanged.

### Changed
- **Plugin identity** — `name`/`id`/`keywords`/URLs across `.claude-plugin/`,
  `.codex-plugin/`, and `.agents/plugins/` manifests now read `kerby`; repo URLs
  point to `github.com/sorawit-w/kerby`.
- **Skill** — `skills/cerby/` → `skills/kerby/`; SKILL.md `name: cerby` → `kerby`;
  all prose, references, hooks, templates, and the `.eval/triggers/` corpus updated.
- **Voice** — `VOICE.md` lore now derives the name from Greek *Kerberos* (Latin
  *Cerberus* noted as the later spelling).
- **Assets** — `assets/cerby-*.png` → `assets/kerby-*.png` (filenames + references).
  ⚠️ The bitmap artwork still renders the old wordmark and needs a redraw.

## [4.22.0] — 2026-06-20

Two `audit` runs over the same repo state diverged in layout — the HTML chrome was
already deterministic, but the Markdown **body** wasn't: §6 defined finding *fields*
without a layout, and §7 said "grouped by dimension, sorted by severity" without
pinning list-vs-table. Each run improvised the body. Fix: **pin the body structure**
and give the audit its **own render template** so the same findings always produce a
structurally identical report.

### Added
- **`skills/kerby/resources/templates/audit-report.html.template`** — a dedicated
  audit render template. Shares the generic `html-export.html.template` `:root` BASE-token
  contract (so `DESIGN.md` overrides through one surface) and adds the audit-only layer:
  coverage banner, `table.findings`, severity badges, confidence styling, `--measure: 52rem`,
  and **fixed** semantic `--sev-*` status tokens (a brand palette can't make "blocker"
  stop reading as danger).

### Changed
- **`references/audit.md` §6** — a finding is now a `<tr>` in a raw-HTML `table.findings`
  with a fixed five-column order, not a Markdown bullet list. The raw-HTML scaffolding is
  the only trusted markup; cell *content* is entity-escaped + wrapped in a literal
  `<code>` element (Markdown backtick spans are inert inside the passed-through block —
  §8 step 2's backtick rule governs Markdown body text, not cell content).
- **`references/audit.md` §7** — the report skeleton is pinned to one exact top-to-bottom
  order (title → banner → summary → per-dimension tables → footer). Dimension sections
  follow the §10 stable-map order and same-severity rows tie-break by Location, so the
  ordering is *total* (no filesystem/git-discovery drift between runs). The banner is
  emitted as raw HTML. Zero-findings renders the banner + "No violations among the
  statically-checkable rules in scope" — never a bare ✓.
- **`references/audit.md` §8** — the render now wraps in `audit-report.html.template`. The
  untrusted-input escaping + self-check obligations are unchanged.
- **`references/html-export.md`** — the "one sanctioned exception" note now says the audit
  reuses the fill-and-override *machinery* and token contract via its **own** template, not
  the generic one. Docs stay honest.

### Notes
- MINOR (additive, user-visible output-format change). Determinism is the acceptance bar:
  same findings + same corpus → structurally identical report. No new checks, no hook
  changes, `BOOTSTRAP.md` untouched.

## [4.21.2] — 2026-06-19

A `team-composer` audit asked whether the agent-skills v5.2.0 "library-conventions"
layer (authority tiers / supply-chain / co-load regression gate / state-passing)
should be ported into kerby. Finding: **kerby already implements it, often as the
origin** — tiers are mechanically hook-enforced (stronger than a review annotation),
provenance lives in `NOTICE` + dated inline citations, eval grading is delegated to
`skill-evaluator`, and the harness/control-loop vocabulary is in the root `CLAUDE.md`.
The one genuinely-novel agent-skills mechanism — the cross-skill co-load regression
gate — is N/A for a single skill. So nothing was ported; one fixture was added.

### Added
- **`.eval/triggers/kerby.json`** — a committed trigger-eval boundary corpus
  (should-fire / should-not-fire / neighbor-steal) protecting kerby's sharp
  "do NOT invoke on general coding tasks" boundary, including the load-bearing case
  that a general "security review of my repo" must NOT fire (kerby `audit` is
  conformance-to-kerby, not a general bug/security review). The fixture is labeled
  data the skill owns, not a runner: triggering-accuracy runs are `skill-creator`'s
  `run_eval` job (NOT `skill-evaluator`, which audits rule adherence), and no gate
  auto-runs it — it is a manual regression checklist for description edits.
- **`skills/kerby/CLAUDE.md`** — a short note recording why the conventions layer is
  not ported and why a trigger fixture coexists with "ships no eval harness."

### Changed
- **`.gitignore`** — un-ignored `.eval/triggers/` only (`.eval/*` + `!.eval/triggers/`)
  so the boundary corpus is committed while the rest of `.eval/` stays local scratch.

### Notes
- Backwards-compatible (PATCH). No rule text or `SKILL.md` description changed, so no
  `skill-evaluator` gate fired. Fixture + docs only; no eval harness shipped.

## [4.21.1] — 2026-06-17

### Fixed
- **`prepare` now degrades cleanly on a repo with no git history.** `adopt-existing.md`
  issued the `git log` decision-scan and `git branch --show-current` as unconditional
  steps with no fallback, leaving the no-git case undefined — an agent could stall or
  `git init` unprompted (a repo-state change the ring-fence forbids). It now populates the
  code-derived artifacts only, skips the git-history knowledge scan, records the branch as
  `n/a (no git)`, and never `git init`s — mirroring `audit`'s existing no-git stance.
  Surfaced by a `skill-evaluator` absent-state audit.

## [4.21.0] — 2026-06-17

First release under the **`kerby`** name. The skill was extracted from
[`sorawit-w/agent-skills`](https://github.com/sorawit-w/agent-skills) — where it shipped
as `coding-rules` through v4.21.0 — into this standalone repo, with full commit history
preserved (`git log`). The version number is continuous with the `coding-rules` line; the
rename is the only change in this release.

### Changed
- **Renamed `coding-rules` → `kerby`** everywhere: skill `name`, trigger phrases, the
  `/kerby` invocation, the `KERBY_DIR` env var, hook-path signatures, glob discovery, and
  all prose. `coding-rules` is no longer recognized — invoke `kerby` (or `/kerby`).
- **Standalone packaging.** Own plugin manifests (Claude Code, Codex, Cowork), own
  `check-skill-compat.py`, vendored harness-engineering vocabulary in the repo-root
  `CLAUDE.md`. Sibling skills it used to be bundled with (`sub-agent-coordinator`,
  `team-composer`, `i18n`, `tech-stack-recommendations`, `brand-workshop`) are now
  optional external pointers to `sorawit-w/agent-skills` with graceful fallback.

### Notes
- Prior per-version history (v4.0–v4.21.0 under the `coding-rules` name) lives in the
  preserved git history and in the `sorawit-w/agent-skills` CHANGELOG.
- **Breaking:** anyone invoking `/coding-rules` must switch to `/kerby`. There is no
  back-compat alias by design — `kerby` is a clean-identity repo.
