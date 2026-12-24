# Record the Verdict

**Record every evaluator verdict durably — one line naming the verdict, the
date, and an identifier for the exact text that was evaluated.**

The evaluator gate says "fresh pass on the exact text shipped." That claim is
only checkable later if the pass was written down *with the text-state it
covered*. An unrecorded pass is a remembered pass, and memory does not survive
a session boundary.

## Which identifier — pick the one the home allows

Name an identifier that exists at record time and still names the same text
after a squash merge. A commit SHA does neither for a file that is part of the
commit; the **tree hash** of the evaluated folder does both:
`git rev-parse HEAD:<folder>`, or `git write-tree --prefix=<folder>/` for text
that is staged but not committed yet.

| Durable home | Identifier that works there |
|---|---|
| PR body (preferred) | the branch HEAD commit SHA, recorded after the evaluated change is committed and pushed |
| The log entry (`.kerby/memory/`, or an old `.kerby/memory.log`) | the tree hash of the evaluated folder |
| Commit message | the tree hash of the evaluated folder — a commit cannot hold its own SHA |

For a multi-file skill change, identify the *set* that was evaluated (the tree
hash of the folder that holds all of it), not one file in isolation.

One line. Shape:

```
skill-evaluator: clean (34/34) at 3f2c1ab — 2026-07-05
```

Name the actual verdict — `clean`, or the finding count if not clean — and the
identifier of the evaluated text. If the text changes after the recorded pass,
the record itself now shows the gate re-opened: the recorded identifier no
longer matches what shipped. That mismatch is the point — it makes staleness
visible instead of remembered.

*Provenance: evidence-format sweep of the kerby record (2026-07-05) — passes
were implied by workflow, never recorded with the evaluated identifier; the
v4.20.0 incident (`cb8f699`) is only reconstructible because the failure was
recorded.*
