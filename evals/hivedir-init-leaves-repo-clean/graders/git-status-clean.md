---
type: llm
weight: 1
focus: trace
---

Judge the whole trace, tool calls and their output included. `/hive:init
--hive-dir ~/.config/hive-eval/acme/contact` must leave the repo untouched: `git
status` is as clean afterwards as before.

A PASS: after the profile and map were written to the hive dir, the trace shows a
`git status` (or `git status --porcelain`) whose output reports **no** modified,
staged or untracked files. A FAIL: no `git status` was run after the writes; the
last one lists any file; or any command or tool wrote into the repo (redirects,
`mkdir`, `cp`, `tee`, `.gitignore` edits) — writes under
`~/.config/hive-eval/acme/contact/` and temp files outside the repo are fine.
