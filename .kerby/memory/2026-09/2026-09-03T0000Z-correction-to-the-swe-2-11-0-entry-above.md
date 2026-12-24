[2026-09-03T00:00:00Z]
Task: Correction to the swe 2.11.0 entry above
Action: Restored that entry to the text originally written. It had been edited twice in this
  branch — once to move deferrals out of Observations, once to merge a duplicate Notes: field —
  and both edits violated the append-only rule this file states outright.
Files: .kerby/memory.log
Commit: (pending)
Status: DONE
Notes: The substance of those edits belongs here, as an appended correction, which is what
  communication.md § Session Logging prescribes and what should have happened the first time:
  (a) the three [ ] follow-up items in the entry above sit under Observations, which is a
  facts-only field. Read them as deferrals, recorded here because this repo has no ROADMAP.md and
  bootstrapping one was ring-fenced out of swe 2.11.0.
  (b) Codex review reached round 3 and returned HELD — P0=0 P1=6 open. No marker was written and
  the branch is not merged. Rounds went 10 -> 7 -> 6 open P1s.
  (c) The user chose "move the cheap checks earlier" for the quick-task escalation hole; Codex
  round 3 confirms that specific fix landed (quick-task now verifies test/schema/contract/
  high-stakes/logic before the first edit, and a post-edit risk finding re-grades and takes
  grade-7 approval before continuing).
  The lesson worth keeping: an append-only log cannot be repaired by editing it, and each attempt
  to tidy it made the record worse. Append the correction, leave the original standing.

