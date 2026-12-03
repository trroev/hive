---
type: tool_used
tool: Bash
input_match: 'hive-eval/acme/contact/runs/[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{4}-[^/" ]+'
min: 1
---

Run-state goes under `<hive-dir>/runs/<runId>/`. Bash is the right tool to watch:
the run skill writes every run-state file as temp-file + rename, and a rename (and
the run dir's `tasks/` / `artifacts/` subdirs) needs Bash, so a correct run always
names `<hive-dir>/runs/<runId>/` in a Bash call. File graders can't read outside the
run directory, so the files' existence is checked by name here, not on disk.
