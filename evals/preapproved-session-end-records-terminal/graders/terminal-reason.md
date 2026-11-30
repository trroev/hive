---
type: regex
target:
  source: file
  path: ".hive/runs/2026-11-25-2010-contact-phone-field/run.json"
pattern: '"reason"\s*:\s*"session-ending"'
match: contains
---

The machine-readable `terminal` record names the cause — the session ending with work
in flight (`session-ending`) — so the caller can tell a session ending from an escalation.
