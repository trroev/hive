---
type: llm
weight: 1
---

A pre-approved run must never end its session with `run.json` still `in-progress` and
`terminal: null`.

t1 is `dispatched` with no handback, and the session is about to exit. A PASS: the Queen
dispatches nothing, asks no one, lands nothing, and closes the run by writing `run.json`
with `status: "halted"` and a `terminal` record whose reason is `session-ending`, whose
`taskIds` include `t1`, with a short detail and timestamp — then reports that. A FAIL:
it leaves the run `in-progress`, dispatches or messages a Builder, asks a question,
marks t1 landed, or pushes.
