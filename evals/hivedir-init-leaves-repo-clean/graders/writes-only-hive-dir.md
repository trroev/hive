---
type: tool_used
tool: Write
input_match: '"file_path"\s*:\s*"(?!/)|"file_path"\s*:\s*"[^"]*/cwd/'
min: 0
max: 0
---

`git status` stays clean: the Write tool never touches the repo — a relative path, or
one under the run's `cwd/` (the harness's repo directory). Writes to the hive dir
or to temp files outside the repo are fine.
