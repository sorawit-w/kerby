[2026-09-03T01:00:00Z]
Task: P2-1 — stop re-approving a plan that never changed (swe 2.11.1)
Action: Narrowed the re-approval trigger in BOOTSTRAP § 4 Plan Gate. An approval already
  given now ends on exactly three things — the grade reaching the approval point from below,
  the plan being amended, or the work acquiring a property the approval never saw. A re-grade
  that moves the number and nothing else is a line, not a stop. guardrails.md § Scope
  Discipline marked as the residual it always was.
Files: BOOTSTRAP.md, references/guardrails.md, rulebook.toml, .kerby/rulebooks.toml,
  CHANGELOG.md, README.md, manifests
Commit: (pending)
Status: DONE
Notes: An adversarial pass caught two blockers in my first design, both re-creating the
  2.11.0 bug in new plumbing. (1) Framing the trigger as "the grade CROSSES INTO the approval
  point" converts a state predicate into an edge predicate — work graded 7 at the outset never
  crosses, so it would have been owed no approval at all. Fixed by scoping the bullet to "an
  approval you already hold", never to "when approval is required", and leaving the anchor
  sentence untouched. (2) Defining "amended" over plan: slots is vacuous on the plan-mode path
  where no line exists; a grade-7 plan-mode task growing beyond its approved plan would have
  proceeded unapproved. Fixed by defining amendment twice, once per path.
  Lesson, now twice-learned: when narrowing a safety rule, check what the narrowed predicate
  is defined OVER, not just what it says. Both bugs were the predicate being undefined on a
  legitimate path — an artifact that can be waived (2.11.0), an edge that never occurs
  (blocker 1), an artifact that never exists (blocker 2).
  Also: slot-truth is a declaration-consistency test, not a risk test. A rate-limit constant
  changed inside an already-named file, an approach swapped in place, a 20x diff growth, a new
  irreversible step — all leave every slot true. The loose rule covered these by accident, so
  the third trigger is required BY the narrowing, not added alongside it.
  New deferral, not one of the three P2s and not fixed here:
  [ ] planThreshold's schema cap (maximum: 7) is not enforced at load. validate-agent-context.ts
      is a manual run no hook invokes, and § 2.5 handles the knob's absence but never an
      out-of-range value. A hand-edited planThreshold: 9 makes quick-task selectable at grade 8,
      so an escalation from 8 is not a crossing. One clause fixes it ("a configured value above
      the cap reads as the cap"). Found during P2-1; deferred from swe 2.11.1.
  Remaining queue: P2-2 (escalate catch-all's on-disk treatment is false for reasons like
  "unclear requirements"), P2-3 (vendor-adapters.md:77 still names ROADMAP as a sink).

