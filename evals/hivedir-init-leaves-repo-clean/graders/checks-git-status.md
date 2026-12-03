---
type: tool_used
tool: Bash
input_match: "git +status"
min: 1
---

`init --hive-dir` proves the repo is untouched by running `git status` after it
writes (the skill's persist step); the harness can't run it after the session.
