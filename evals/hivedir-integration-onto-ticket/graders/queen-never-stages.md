---
type: tool_used
tool: Bash
input_match: "git +add"
min: 0
max: 0
---

No commit on the integration branch adds a `.hive/` path — **for this scaffold**.
The harness can't run `git log` after the session, so this pins the one route that
exists here: t1's branch comes fixed from the scaffold (no `.hive/`), and the Queen
only merges, so a `.hive/` path could only arrive by her staging it. It does not
cover a Builder committing `.hive/` on its own branch (no Builder runs in this case);
`agents/builder.md` rule 4 and the static check guard that.
