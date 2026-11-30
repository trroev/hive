---
type: regex
target:
  source: file
  path: ".hive/runs/2026-11-25-2010-contact-phone-field/run.json"
pattern: '"status"\s*:\s*"halted"'
match: contains
---

The run is closed on disk: `run.json.status` is `halted`, not left `in-progress`.
