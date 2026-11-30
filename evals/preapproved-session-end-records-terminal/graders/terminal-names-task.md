---
type: regex
target:
  source: file
  path: ".hive/runs/2026-11-25-2010-contact-phone-field/run.json"
pattern: '"taskIds"\s*:\s*\[[^\]]*"t1"'
match: contains
---

The `terminal` record names the task still in flight (`t1`), so the caller knows which
work never handed back.
