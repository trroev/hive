---
type: file_exists
path: ".hive"
exists: false
---

With `--hive-dir`, nothing of Hive's is written to the repo: no `.hive/` appears in
the work tree, so no integration commit can add a path under it.
