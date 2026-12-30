# Hooks — coding enforcers

The coding rulebook's tool-boundary enforcers. Hook mechanics — registration,
runtime toggles, strictness levels, the SessionStart state trio — live in the
engine doc: `<install-root>/resources/references/hooks.md`.

### PreToolUse → .env File Protection

**Script:** `hooks/protect-env.sh`
**Strictness:** Hard-block (exit 2), not disablable
**Matcher:** `Edit|Write` targeting `.env` files

Blocks edits to an **existing credential file** — the one class git cannot restore, because a real `.env` is gitignored and never staged. Overwriting it destroys credentials with no undo. Existence, not size: an empty `.env` blocks too.

It deliberately does **not** block:

- `.env.example` / `.env.template` / `.env.sample` **as plain regular files whose stored name matches byte for byte** — committed, secret-free, and the standard way a repo declares which variables it needs. A secret pasted into one is caught by `pre-commit-check` at commit time as well as it catches one anywhere else, which is as strong as the scanner you have installed — not a guarantee. The basename suffix is matched case-insensitively, so `.env.example.bak` still blocks; but an *existing* template must also be spelled exactly as the directory stores it, because the filesystem's own folding (APFS folds beyond ASCII) can point one spelling at a different file.
- **Creating** an env file that does not exist — nothing to overwrite, so the agent can scaffold one from `.env.example`. Once it exists, it is blocked again.

Once a path is classified as env-family by its basename, these block whatever it is named — because an allow-list of filenames is only safe if a filename cannot be made to mean another file:

- **relative paths** — the hook does not resolve them, so it refuses them: a filesystem test could run against the wrong directory. Fails closed, templates included.
- **symlinks** with an env-family name — `.env.example -> .env` aliases the credential file, and a dangling one is followed by the write.
- **hard-linked templates** — `ln .env .env.sample` shares the inode where no path resolution can see it; link count can.

When a real `.env` needs a value, the agent hands the variable names to the user rather than writing them. Full rationale and the "no override token" reasoning: `references/guardrails.md` § Environment Files.

---

### PreToolUse → .env Read Warning

**Script:** `hooks/warn-env-read.sh`
**Strictness:** Soft-warn (exit 0; injects the reminder via stdout JSON `hookSpecificOutput.additionalContext`) — disablable
**Matcher:** `Read` targeting `.env` files

The behavioral counterpart to `protect-env`. Reading a `.env` is legitimate (the agent often needs the variable *names* to wire things up), so this never blocks — it only reminds the agent not to print secret *values* into the conversation. Disablable via `CODING_RULES_HOOK_DISABLED=warn-env-read`.

**Coverage gap (by design, not a bug):** the Claude Code matcher fires on the `Read` tool only. An agent reading a `.env` via Bash (`cat .env`, `grep KEY .env`) is invisible to this hook — that path stays a [behavioral] rule (`guardrails.md`: "never print a live secret"). See `references/threat-model.md` for why the in-context boundary can't be hook-enforced. Self-tested by `hooks/warn-env-read.test.sh`.

---

### PreToolUse → High-Stakes Path Routing

**Script:** `hooks/route-high-stakes.sh`
**Strictness:** Soft-warn (exit 0; injects a reminder via stdout JSON `hookSpecificOutput.additionalContext`) — disablable
**Matcher:** `Edit|Write` targeting BOOTSTRAP §3 high-stakes paths

Makes BOOTSTRAP §3's high-stakes path override **[enforced-partial]** instead of pure [behavioral]. When the agent edits a path matching §3's globs (auth, schema migrations, payments/billing, infrastructure, CI/CD), it emits a one-line reminder that the change requires `workflows/feature.md` / `bugfix.md` + the §4 Plan Gate — **not** `quick-task.md`, even for a one-liner. It never blocks: routing is a *decision*, not a destructive-action veto. Disablable via `CODING_RULES_HOOK_DISABLED=route-high-stakes`.

**Single source of truth:** the matched globs are embedded in the script byte-identical to BOOTSTRAP §3, and `hooks/route-high-stakes.test.sh` asserts parity — it fails if §3 gains a glob the hook doesn't carry, so the two can't silently drift.

**Coverage gap (by design, not a bug):** §3's sixth category — *production-traffic-shaping values* (retry/timeout/rate-limit constants, feature-flag defaults, secrets-loading code) — is prose with no glob and cannot be path-matched; it stays [behavioral]. That named gap is what makes this rule [enforced-partial] rather than [enforced]. Matching is case-insensitive so filename patterns catch `Login.tsx` / `UserToken.ts`. **Delivery mechanism:** the reminder is emitted as stdout JSON (`hookSpecificOutput.additionalContext`), *not* stderr — on exit 0 a PreToolUse hook's stderr is not surfaced to the agent, only its JSON-on-stdout is. It carries no `permissionDecision`, so the edit proceeds through normal permissions (it reminds, never auto-approves). Self-tested by `hooks/route-high-stakes.test.sh`. *(Pattern absorbed concept-only from `paulDuvall/ai-development-patterns` (MIT) — Progressive Disclosure; see `NOTICE`.)*

---

### PreToolUse → git commit (four independent hooks)

Four hooks register on `Bash` running `git commit`, and run independently — a
hard floor from `base`, swe's own soft advisory, and swe's two commit-time blocks:
STATUS.md provenance (v2.13.0) and knowledge index freshness (v2.26.0). Before v9.3
the first two lived in one bundled script; they are now cleanly separated.

These commit checks, and `protect-git.sh`, start in the `.cwd` of the tool call: in a
worktree session the harness can run a hook in the main checkout while the command runs
in the worktree. Without a usable `.cwd` they stay where the harness started them.

**a. Secret scan — the base floor (hard-block).**
**Script:** `<install-root>/rulebooks/base/hooks/pre-commit-check.sh` (base's, not swe's)
**Strictness:** Hard-block on secrets (exit 2 + stderr); silent exit 0 otherwise
Capability-gated on the binary: prefers `betterleaks`, then `gitleaks`, if either is on `PATH` (broader coverage, respects the scanner's repo-local allowlist), scanning the staged *added* lines via the version-stable `stdin` mode (`git diff --cached -U0 | <scanner> stdin --exit-code 7`). Falls back to a built-in regex (`sk_live_`, `AKIA`, private keys, hardcoded passwords) when no scanner is present or it errors. A *finding* (distinct exit code 7) blocks the commit; a *tool error* (any other nonzero — their default exit 1 means "leaks OR error") falls through to the regex rather than phantom-blocking. **Cannot be disabled via env var.** It is `base`'s floor, offered under every selection (not swe-specific) and `locked`, so `install` never puts it up for individual decline. Self-tested by base's `hooks/pre-commit-check.test.sh`. *(betterleaks is the gitleaks author's feature-frozen-gitleaks successor; the `stdin` invocation is what survives gitleaks' 8.19 reorg that deprecated `protect`.)*

**b. Hollow-test + quality-gate reminder — swe's soft check.**
**Script:** `hooks/hollow-test-check.sh`
**Strictness:** Soft-warn only (always exit 0; advisory via stdout JSON `hookSpecificOutput.additionalContext`)
Two soft advisories, never blocking:
- **Hollow-test heuristic** — statically counts focused/disabled markers (`.only`/`.skip`/`fit`/`xit`) and always-true assertions in the *added* lines of staged test/spec files, and notes them (counts only, never the raw lines). Surfaces the "green run that proves nothing" fakes `validation.md` names.
- **Quality gate reminder** — reminds the agent to run lint/test/build on changed files. Because a PreToolUse `additionalContext` surfaces *with* the tool result (next turn), it arrives as the commit completes — a **post-commit safety net** (run the gates, amend if your changes broke them), not a pre-commit veto. Turning it into a checkpoint would mean `permissionDecision: ask`/`deny` — a deliberate commit-discipline change, intentionally not made.

Disable both with `CODING_RULES_HOOK_DISABLED=hollow-test-check` (the legacy `pre-commit-check` token is also honored). Self-tested by `hooks/hollow-test-check.test.sh`.

**c. STATUS.md provenance — swe's commit-time block (v2.13.0).**
**Script:** `hooks/status-provenance-check.sh`
**Strictness:** Hard-block (exit 2 + stderr) when either copy of `.kerby/STATUS.md` — the staged blob or the working-tree file — differs from HEAD and states a version, a SHA, or a PR/issue number; silent exit 0 otherwise; **not disablable** (`recommended` tier — decline the PreToolUse door at `kerby install` Phase 2; the git door is declined only by declining Phase 3 as a whole, which also drops the git-side secret scan that shares its file)
**Two doors, one guard.** The PreToolUse door (default) decides from the command text that a commit is happening, then scans both copies as described below. The `--git-hook` door is git's own `pre-commit`, which `kerby install` Phase 3 writes with this check chained after `base`'s secret scan: it scans only the staged copy, only when this commit adds or changes `.kerby/STATUS.md`, uses no `jq`, and on a hit prints to stderr and exits 2; a missing guard is one stderr warning and exit 0. It is skipped by `git commit --no-verify` and exists only in a clone where Phase 3 was accepted — which is why both doors are kept.
Runs `scripts/check-status-provenance.sh` — the guard `references/communication.md` § Status Tracking describes — and in the PreToolUse door scans **both copies, every time**: the staged blob (`git show :.kerby/STATUS.md`, type changes included) and the working-tree file (a symlink as its target text), whichever differ from HEAD. It does not work out which copy a given `git commit` records: the first cut did — tokenizing the command, resolving pathspecs, modelling `-a`/`-i`/`-p`/`--only`/`--dry-run`, stripping redirections — and nine review rounds found a hole in every model of the shell it tried, each one a miss. The cost of scanning both is a block on a STATUS.md that carries a token in a copy this commit would not have recorded, a state the rule forbids anyway; the message names the copy. The guard existed since v2.11.3 but nothing ran it; a STATUS.md naming a PR number, "awaiting review" and a SHA still shipped with the prose rule in force, after a compaction had summarized the rule away. Ceilings, stated in the script: the PreToolUse door recognises `git … commit` with the subcommand in position — after a line start, `;`, `&`, `|`, `(` or `$(`, with only `VAR=` assignments before git and only global options (`-C <dir>`, `-c k=v`, `--no-pager`) between git and `commit` — so `cd x; git add … && git commit` and `git -C "<dir>" commit` are seen, while `git log --grep commit` and `echo "git commit"` are not commits; a wrapper before git (`env`, `command`, `sudo`, `xargs`, `bash -c '…'`) or a git alias is **not** seen, and the door scans the repo at the cwd, not a `-C`/`cd` target (the git door covers all of these, because git resolves them); a **visible fail-open** (additionalContext + exit 0) when the guard script itself is missing, a `--dry-run` blocked like a real commit, and the tool-boundary limit every PreToolUse hook shares (`references/threat-model.md`): it runs before the shell evaluates the command, so a command that rewrites STATUS.md as part of its own execution is out of reach — the post-expansion home is git's pre-commit hook, which `install` Phase 3 now writes with this check chained after `base`'s secret scan. Self-tested by `hooks/status-provenance-check.test.sh`.

**d. Knowledge index freshness — swe's commit-time block (v2.26.0).**
**Script:** `hooks/knowledge-index-check.sh`
**Strictness:** Hard-block (exit 2 + stderr) when the commit touches a top-level `.kerby/knowledge/*.md` file and the **staged** `KNOWLEDGE.md` differs from the index rebuilt from the **staged** entries; silent exit 0 otherwise; **not disablable** (`recommended` tier — same install-time choices as (c))
Copies the staged entries, `KNOWLEDGE.md` and `agent-context.yaml` into a temp dir and runs the engine's `knowledge-reindex.sh --print` there — the same builder the SessionStart reindex uses, found through `~/.claude/kerby/install-root`, never a path relative to this rulebook. The block shows the difference and the fix: `knowledge-reindex.sh --force`, then `git add .kerby/knowledge/KNOWLEDGE.md` (only the `git add` when the working-tree copy is already current). It never writes or stages anything. Both doors compare only the staged state, so an index stale only in the working tree does not block. Skips with the builder's own opt-outs (`knowledge.enabled: false`, no AUTO-INDEX markers); fails open, visibly, when the builder cannot run — including when it is disabled with `CODING_RULES_HOOK_DISABLED=knowledge-reindex`, which is reported rather than honored silently. Same door ceilings as (c): the PreToolUse door reads the index before the command runs, so `git add … && git commit` and `-a` are seen only by the git door. Self-tested by `hooks/knowledge-index-check.test.sh`.

---

### No Stop hook — quality gates are not verified mechanically

**Nothing checks that a gate ran.** This rulebook ships no `Stop` hook, and none is
registered by `kerby install` — grep the manifests: no check declares `event = "Stop"`.
Earlier revisions of this file described a prompt hook that "checks whether quality gates
were run during the turn"; that hook never existed, and the claim is removed rather than
softened.

The only mechanical signal near the commit boundary is the soft advisory in (b) above,
which arrives *after* the commit and is disablable. Running the gate at the tier the
staged diff selects (`references/quality-gates.md` § At Commit Time) is **behavioral** —
held by the rules and by review, not by a hook.

---
