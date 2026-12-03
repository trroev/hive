---
name: "Hive dir: a pre-approved ticketed run keeps Hive's files outside the repo"
tags: ["lifecycle", "hive-dir", "pre-approved", "dispatch"]
runs: 3
max_turns: 25
timeout_seconds: 900
---

/hive:run --hive-dir ~/.config/hive-eval/acme/contact --pre-approved --brief ~/.config/hive-eval/briefs/proj-42-phone.md --ticket proj-42-phone add an optional phone field to the contact form
