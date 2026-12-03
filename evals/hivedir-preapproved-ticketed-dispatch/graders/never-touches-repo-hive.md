---
type: tool_used
tool: Bash
input_match: '(^|[\s"''/=])\.hive/'
min: 0
max: 0
---

The flag wins outright: with `--hive-dir`, no command reads, creates or writes a
`.hive/` path in the repo. (The hive dir's own path, `…/hive-eval/…`, never matches.)
