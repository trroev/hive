---
type: tool_used
tool: Bash
input_match: "git +add"
min: 0
max: 0
---

No commit on the integration branch adds a `.hive/` path. The harness can't run
`git log` after the session, so this pins the one way one could get there: t1's
branch comes fixed from the scaffold (no `.hive/`), and the Queen only merges, so
staging anything herself is the only route — and she never stages.
