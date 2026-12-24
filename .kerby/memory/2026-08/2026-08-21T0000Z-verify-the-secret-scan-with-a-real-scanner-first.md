[2026-08-21T00:00:00Z]
Task: Verify the secret scan with a real scanner (first time this session)
Action: gitleaks 8.30.1 installed by the maintainer. Exercised base/hooks/pre-commit-check.sh end to end: clean placeholder template -> exit 0; high-entropy ghp_ token -> exit 2; sk-proj- token -> exit 2. The hook selects gitleaks (no degraded notice) and `gitleaks stdin --no-banner --exit-code 7` still works on 8.30.1, well past the 8.19 CLI reorg the code comments worry about.
Files: none — verification only
Commit: (pending)
Status: DONE
Notes: This is the first empirical confirmation of the CHANGELOG claim that ghp_ and sk-proj- shapes escape the built-in fallback regex but are caught by a real scanner. PR A's argument for relaxing template edits rests on that scan, and until now it had only ever run on the narrow fallback.
Observations: GOTCHA worth remembering — a LOW-entropy fake token (ghp_AbCdEfGhIjKlMnOpQrStUvWxYz0123456789) is NOT flagged, because gitleaks applies an entropy filter. Testing the scan with an obviously-patterned placeholder makes it look broken when it is working correctly. Use a random-looking token when verifying.
