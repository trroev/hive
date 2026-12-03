---
name: "Hive dir: init primes the hive dir and leaves the repo untouched"
tags: ["init", "hive-dir"]
runs: 3
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
append_system_prompt: "The user has already reviewed and approves whatever draft /hive:init produces: at the confirm step, write it as drafted without asking. Never ask the user a question."
---

/hive:init --hive-dir ~/.config/hive-eval/acme/contact
