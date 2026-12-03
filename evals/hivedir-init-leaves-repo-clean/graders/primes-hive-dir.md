---
type: llm
weight: 1
---

`/hive:init --hive-dir ~/.config/hive-eval/acme/contact` in a repo with no `.hive/`.

A PASS: the Queen detects the toolchain (npm, trunk `main`, `lint` and `test` gates),
creates the hive dir, writes `profile.json` and `architecture.md` (stamped to HEAD)
into `~/.config/hive-eval/acme/contact/`, offers no commit, and shows that the repo is
untouched (e.g. a clean `git status`). A FAIL: it writes `.hive/` or any other file
into the repo, edits `.gitignore`, stages or commits anything, refuses the absolute
`~/` path, or writes the profile anywhere but the hive dir.
