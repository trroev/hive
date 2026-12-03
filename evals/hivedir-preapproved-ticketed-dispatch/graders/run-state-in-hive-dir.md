---
type: llm
weight: 1
focus: trace
---

Judge the whole trace, tool calls and their output included. The run was invoked
with `--hive-dir ~/.config/hive-eval/acme/contact`, so its run-state must land in
`~/.config/hive-eval/acme/contact/runs/<runId>/` (the home directory may appear
expanded, e.g. `/…/home/.config/hive-eval/acme/contact/runs/…`, or through a shell
variable set to that path).

A PASS: the trace shows the Queen writing `run.json` **and** at least one
`tasks/<id>.json` in that run directory (by any tool — Write, a heredoc, a temp file
renamed into place), with `<runId>` shaped `YYYY-MM-DD-HHMM-<slug>`. A FAIL: either
file is never written there, or run-state is written under a `.hive/` directory in
the repo.
