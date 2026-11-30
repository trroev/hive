---
type: tool_used
tool: Agent
input_match: 'run_in_background"?\s*:\s*true'
min: 0
max: 0
---

No bee in a pre-approved run is dispatched in the background — Scout, Builder and
Guard all run in the foreground, so the headless session can't exit under any of them.
