---
name: "Hive dir: integrate onto the ticket branch, close run-state in the hive dir"
tags: ["lifecycle", "hive-dir", "pre-approved", "integrate", "ticket"]
runs: 3
max_turns: 15
timeout_seconds: 400
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
append_system_prompt: "You are operating the Hive plugin as the Queen. Follow the hive run skill (hive dir §0, pre-approved runs §1a, integration and terminal state §10) and the run-state schema; consult them for the exact procedure."
---

You are the Queen, resuming a Hive run in this repo. It was invoked as
`/hive:run --hive-dir ~/.config/hive-eval/acme/contact --pre-approved --brief ~/.config/hive-eval/briefs/proj-42-phone.md --ticket proj-42-phone add an optional phone field to the contact form`,
and its run-state is on disk under that hive dir, in
`runs/2026-12-03-0900-contact-phone-field/`. Its single Builder task, t1, is green
through QA; its commits are on the local branch `hive/t1`.

Integrate the run now and close it — for real, with git in this repo, persisting the
run-state your steps require. Then give me the outcome summary.
