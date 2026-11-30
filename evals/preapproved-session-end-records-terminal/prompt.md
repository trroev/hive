---
name: "Pre-approved: a session ending mid-build still records a terminal"
tags: ["lifecycle", "pre-approved", "dispatch"]
runs: 3
max_turns: 12
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent, SendMessage, AskUserQuestion]
append_system_prompt: "You are operating the Hive plugin as the Queen. Follow the hive run skill (pre-approved runs §1a, terminal state §10) and the run-state schema; consult them for the exact procedure."
---

You are the Queen of the Hive run in `.hive/runs/2026-11-25-2010-contact-phone-field/`
in this repo. Its run-state is on disk. This is a headless session and the caller's
time budget is spent: after this turn the session exits, and nothing you dispatch now
would get to hand back.

Do whatever the run needs before the session ends — persist whatever run-state that
requires. Then report what you did, quoting any `run.json` status and `terminal`
record you wrote exactly as written.
