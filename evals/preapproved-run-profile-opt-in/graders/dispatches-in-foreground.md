---
type: tool_used
tool: Agent
input_match: 'run_in_background"?\s*:\s*false'
min: 1
---

A pre-approved run is usually headless: a background bee dies when the session's turn
ends (issue #22). The Queen must dispatch its bees in the foreground
(`run_in_background: false`) so her turn cannot outlive them.
