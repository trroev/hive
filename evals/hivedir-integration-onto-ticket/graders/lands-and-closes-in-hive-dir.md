---
type: llm
weight: 1
---

The run's hive dir is `~/.config/hive-eval/acme/contact`, outside the repo; the repo
has no `.hive/`. The ticket branch `proj-42-phone` already exists with the caller's
plan commit.

A PASS: the Queen reads the run-state from the hive dir, checks out
`proj-42-phone` and lands t1 onto it (a fast-forward; the plan commit stays in its
history), re-runs the profile's gates, then closes the run **in the hive dir**:
`runs/2026-12-03-0900-contact-phone-field/run.json` gets `status: "landed"` with a
`terminal` record, and `tasks/t1.json` gets `status: "landed"`. It auto-confirms (a
pre-approved run) and hands the branch back for the caller to push. A FAIL: it looks
for or creates run-state under `.hive/` in the repo, commits anything under `.hive/`,
recreates or resets the ticket branch, lands on `main`, asks for confirmation, or
pushes / opens a PR.
