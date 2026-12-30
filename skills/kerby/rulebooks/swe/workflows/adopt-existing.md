# Adopt Existing Project Workflow

You are onboarding an **existing repo** (real code, git history, conventions) into kerby by populating — and refreshing — the artifacts BOOTSTRAP's `detect_project` step reads. This is the `prepare` sub-command's procedure.

**This is to an existing repo what `new-project.md` is to greenfield:** it produces the same ready-state, but derived from *what is already built* (code + git history) rather than from requirements.

> **Not the resume flow.** `references/project-entry.md` → "Existing Project Flow" *reads* these artifacts and routes to work, assuming they exist. This workflow is the *first-time populate* that creates them. After `prepare`, future sessions use the resume flow.

---

<core_principles>
## Core principles — read before touching any file

1. **Tier population by inferability-from-code.** What the code reliably tells you (stack, entry points) is auto-filled. What it hints at (domain vocabulary) is proposed. What lives only in people's heads (the *why* behind decisions) is drafted as low-confidence candidates, never asserted.
2. **Diff-and-confirm every write.** Show the proposed file (or the proposed addition) and get a yes before writing. Same consent discipline as `install`. Never write silently.
3. **Never clobber human-curated content.** Refresh re-derives only agent-owned material. Anything a human wrote or verified is frozen. Per-tier refresh rules below.
4. **Never write secret contents.** When a scan surfaces `.env`-like or credential files, record *paths only*, never the values inside them.
5. **No git repository = degrade, never improvise VCS.** If the repo has no git history (`git` commands fail), the code-derived tiers still run: `agent-context.yaml`, `CONTEXT.md`, and the first log entry populate from the filesystem. Skip the git-sourced work — the `git log` decision/lesson scan (§2.4) yields no candidates. The STATUS stub is unaffected — it records no branch in any repo (`references/communication.md` § Status Tracking), so there is no no-git variant of it to write. Do **NOT** `git init` to satisfy a step — that is a repo-state change the human owns (see the ring-fence). Say so in the Finish handoff: which tiers ran, which were skipped for want of git. (This mirrors `audit`'s documented no-git stance — same skill, same input class, handled the same way.)
</core_principles>

---

<pre_work>
## 1. Pre-Work

Read these before starting:

1. `references/project-entry.md` — the resume "Existing Project Flow" this complements
2. `references/communication.md` — canonical log-entry format, commit format
3. `references/knowledge-management.md` — knowledge entry schema, `confidence` tiers, proposal workflow
4. `references/domain-glossary.md` — what belongs in `CONTEXT.md`
5. `references/recommendations.md` — tool suggestions for § 5 Finish (suggest only; the ring-fence below still forbids installing)
</pre_work>

---

<assess>
## 2. Assess the existing code

Build the raw material for population. **Read-only — no writes in this step.**

1. **Capability gate — structure indexing.** If a SocratiCode / codegraph MCP is connected, use it for the WHAT: module map, symbols, dependency graph (`codebase_index`, `codebase_symbols`, `codebase_graph_*`). It is an **accelerator, never a dependency** — if absent, fall back to `find`/`grep`/manifest parsing. Your value-add is the WHY and the curation, not reinventing the index.

2. **Manifests & stack** (feeds `agent-context.yaml`): parse whichever exist — `package.json`, `deno.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, etc. Derive runtime, language, target/framework, tools, entry points, source/dist directories. Map dependencies → frameworks/tools.

3. **Recurring vocabulary** (feeds `CONTEXT.md`): frequency-analyze domain identifiers across the source tree (class/module/function names), filtering framework noise. Pull recurring terms from `README.md`. Note top-level source dirs for the module map.

4. **Decision/lesson signal** (feeds `.kerby/knowledge/`): scan `git log` bodies for recurring rationale, look for `docs/adr/` or design docs, note major dependency choices and large refactors (decision candidates) and recurring fix patterns (lesson candidates). Capture *pointers*, not conclusions — you draft these in step 3.

(There is deliberately no "read the current branch" step. `STATUS.md` holds position, never provenance — `references/communication.md` § Status Tracking — so the branch is read from `git branch --show-current` at the moment anyone needs it, never copied into a file that then goes stale.)
</assess>

---

<populate>
## 3. Populate — tiered, each behind diff-and-confirm

Work top-down through the tiers. Each artifact: build the proposed content, **show it**, get a yes, then write.

### High inferability — `agent-context.yaml` (auto-fill)

Fill the mechanical fields from step 2 against `templates/agent-context.yaml.template`: `project.name/description/type`, `runtime.*`, `stack.*`, `entryPoints`, `directories`. Leave `agentNotes`, `ai`, and `preferences` as the human's to fill. Show the proposed file; confirm; write.

### Medium inferability — `CONTEXT.md` (propose)

If the repo already has a `GLOSSARY.md` (or `GLOSSARY-MAP.md`), that is the glossary: propose terms in its own format, never create `CONTEXT.md` beside it, and skip the module map (`references/domain-glossary.md` § File name). Otherwise, if `CONTEXT.md` is missing, start from the engine template `<install-root>/resources/templates/CONTEXT.md.template`. Propose:
- **Glossary:** the recurring domain terms from step 2 — aim for ≥3 real entries, each a one/two-line definition with a code pointer.
- **Module map:** one line per top-level source dir.

These are *proposals* — present them, let the human cut/correct, then write under the template's markers.

### Low inferability — `.kerby/knowledge/` (draft candidates)

**Split-brain guard (before any branch).** If a legacy `.ai/knowledge/` holds entry files (real un-migrated content, not just a bare `KNOWLEDGE.md`), do **not** run the pass — **not even when forced**, and **whether or not `.kerby/knowledge/` also exists**. Drafting into `.kerby/knowledge/` while the legacy vault still holds entries splits the knowledge base across two dirs; an existing-but-entryless `.kerby/knowledge/` (a bare scaffold, or the surviving side of a migration collision) does **not** make it safe — branch 2 would still read that as "empty" and draft. Two remediations, by state:

- **`.kerby/knowledge/` absent** → nudge the user to run `kerby load` to migrate the legacy vault, then re-run `prepare`.
- **`.kerby/knowledge/` also present** (a migration collision, which `load` **named and skipped** rather than moved, or a prior scaffold) → `kerby load` will keep skipping the collided `.ai/knowledge/`, so it can't resolve this — nudge the user to manually reconcile the legacy `.ai/knowledge/` entries into `.kerby/knowledge/` (or delete the stale `.ai/` copy) first.

This mirrors the `knowledge-bootstrap` SessionStart guard, which skips scaffolding for the same reason.

**When the pass runs — three branches:**

1. **Forced (explicit request) → run, skip the prompt.** If the invocation carries a knowledge-force signal — `prepare:knowledge`, `prepare --knowledge`, or natural language like "force knowledge", "force the knowledge pass", "draft knowledge candidates/entries", "include the knowledge pass" — run the pass regardless of whether entries already exist. Do not ask the opt-in question; the request *is* the consent.
2. **First run (empty) → run automatically.** If not forced and `.kerby/knowledge/` has no entry files (only `KNOWLEDGE.md`, or the dir is absent) → run the pass automatically.
3. **Entries exist, not forced → opt-in.** Ask *"Draft candidate decision/lesson entries from your git history for review?"* and skip on no.

The force signal only controls **whether the pass runs** — it does **not** relax any safety rule below. Every drafted entry is still `confidence: low` with hedged prose, still confirmed individually before writing, and the refresh rule still applies (re-draft only `confidence: low` entries; never clobber `confidence: high`).

When the pass runs, draft entries from the step-2 signal using the `knowledge-management.md` schema, with two hard constraints:
- **`confidence: low`** on every drafted entry (agent-inferred, unverified).
- **Hedged prose** — "appears to…", "inferred from commit history…" — so a reviewer can tell agent-drafted from human-verified at a glance. Do **not** assert rationale the code doesn't prove.

Show each candidate; confirm each individually (per the never-write-knowledge-silently rule). After writing approved entries, run:
```bash
bash "${KERBY_DIR}/resources/hooks/knowledge-reindex.sh" --force
```
(or update the `AUTO-INDEX` block in `KNOWLEDGE.md` by hand if the hook isn't wired).

### Stub only — `.kerby/STATUS.md`

Create from the engine template `<install-root>/resources/templates/STATUS.md.template` as an **honest onboarding stub**: phase `Onboarded`, no active tasks ("freshly onboarded, no active work"). Do not invent milestones or a task queue for a repo you just met, and write no version, SHA, or branch name — `references/communication.md` § Status Tracking. The guard `scripts/check-status-provenance.sh` covers the version and the SHA; the branch is yours to hold, and the template has no field for one. Confirm; write.

### First entry only — the log

Write one onboarding entry in the format and the layout that `references/communication.md` § Session Logging gives (Task: "Project onboarding via prepare", Status: DONE, Notes: stack summary + what was populated). In a project with no log that is a new file under `.kerby/memory/`; never create a `memory.log`.

### Shared state only — the ignore check

The log and `STATUS.md` are tracked shared state (`references/communication.md`
§ Session Logging). An ignore pattern defeats that silently: every entry the agent writes
stays on one machine. Run `git check-ignore -v` on the entry you just wrote and on
`.kerby/STATUS.md`:

- **Nothing matches** → skip silently.
- **A pattern covers all of `.kerby/`** → do not edit it. Say which pattern it is, and that
  the log and `STATUS.md` stay machine-local until the user changes it.
- **The project still keeps an old `.kerby/memory.log`, and a stock `*.log` matches it** →
  propose appending exactly this to `.gitignore`, behind the same diff-and-confirm as every
  other write here:

  ```
  !.kerby/memory.log
  ```

  Append, never rewrite — the rest of the file is the project's. If the user declines, say
  plainly that the log stays machine-local and the shared-history rule does not apply to
  this repo.

**No `.gitattributes` entry, deliberately.** `references/communication.md` § The old layout
shows how `merge=union` corrupts a `memory.log`.

The `.gitignore` line is the one adjacent, non-`.kerby/` file `prepare` may touch.

</populate>

---

<refresh>
## 4. Refresh rules (re-running `prepare` on an already-onboarded repo)

`prepare` is idempotent — re-running is a **diffs-only near-no-op**. Per tier:

- **`agent-context.yaml`** — re-derive mechanical fields only; show the diff; confirm. **Never touch `agentNotes`, `ai`, `preferences`, or any human-edited field.**
- **`CONTEXT.md`** — **append only**. Propose newly-discovered terms under the existing markers (in a `GLOSSARY.md`, in that file's own entry format). Never rewrite or reorder existing glossary entries.
- **`.kerby/knowledge/`** — re-draft **only entries still tagged `confidence: low`**. Any entry promoted to `confidence: high` (or `medium` after human review) is frozen — leave it untouched.
- **`.kerby/STATUS.md`** — leave an existing STATUS alone; it belongs to live work now, not onboarding.

If nothing changed since the last run, say so and write nothing.
</refresh>

---

<finish>
## 5. Finish

Complete before declaring done:

1. **`agent-context.yaml`** populated (mechanical fields), confirmed before write.
2. **`CONTEXT.md`** has ≥3 real glossary terms + a module map, confirmed (a `GLOSSARY.md` needs the terms only).
3. **`.kerby/knowledge/`** candidates drafted (auto on first run, opt-in after) as `confidence: low`, each confirmed; index regenerated.
4. **`.kerby/STATUS.md`** honest onboarding stub created.
5. **Onboarding log entry** written.
6. **Shared-state ignore checked** — if a pattern hid the log, the user was told; for an old `.kerby/memory.log`, the `!.kerby/memory.log` negation was proposed and either appended (confirmed) or declined, with the machine-local consequence stated.
7. **Tell the human what's now agent-drafted and needs review** — especially the `confidence: low` knowledge entries and proposed glossary terms.
8. **Code-intelligence suggestion, if one is due** — per `references/working-patterns.md` § Code-Intelligence Routing (no diagnostics or code-graph tool connected, and the repo is large or unfamiliar). Suggest only: installing is outside `prepare` even on a yes, so the human installs it or asks for it as its own task.
</finish>

---

<out_of_scope>
## Out-of-scope ring-fence

`prepare` populates context. It does **not**:
- run quality gates (build/lint/test) — onboarding reads, it doesn't verify the build;
- install linters/formatters or any tooling — including the **SAST toolchain**: provisioning semgrep / the advisory snapshot is an audit-time `--sast` concern (`references/sast-provisioning.md`), never part of onboarding;
- scaffold vendor-adapter dirs (`ports/`/`adapters/`/`composition.ts`) — that's `new-project.md`;
- author `DESIGN.md` — design-token authority is a separate concern; tokens are only sometimes code-inferable and a wrong contract is worse than none. If a UI project lacks one (no spec found per `references/design-md.md` § Location), mention it; don't generate it. See `references/design-md.md`;
- create `ROADMAP.md` — only on explicit user request;
- create a working branch, commit, push, or merge — leave VCS actions to the human;
- touch any adjacent user file **other than** the single line § 3 names: a `!.kerby/memory.log` negation in `.gitignore`, and only in a project that already keeps its log in that file while a generic pattern leaves it untracked. It is proposed behind diff-and-confirm, appended never rewritten, and exists only so shared state can actually be shared. Nothing else outside `.kerby/` and the context artifacts is in scope;
- write secret file *contents* into any artifact.
</out_of_scope>
