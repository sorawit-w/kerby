[2026-08-21T00:00:00Z]
Task: PR A opened via authorized bypass, then merged; PR B reviewed clean and merged
Action: PR A (#54) opened with CODEX_GATE_BYPASS=1 after the maintainer granted per-PR approval, disclosed in the PR body; maintainer merged it. PR B rebased onto the squashed main (one README conflict), reviewed clean on round 1 (P0=0 P1=0 P2=4 P3=1), marker written, opened as #55 with no bypass needed, and merged.
Commit: 59286b7
Status: DONE
Notes: PR B's review found that shortening the README release line dropped real 9.17.0 behavior never recorded in the CHANGELOG (symlink / hard-link / non-regular / fold blocking). Logged as debt; being folded into PR C.
Observations: The README release line had grown to 2148 chars because each release appended its predecessor's full paragraph. Now bounded: current summary + one-line pointer + CHANGELOG link.
