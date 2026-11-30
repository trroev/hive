# Pre-approved runs dispatch in the foreground and never exit without a terminal record

Status: accepted. Refines ADR-0016 (pre-approved runs) and, for pre-approved runs
only, ADR-0004 (QA loop — how a fix round reaches the Builder), ADR-0008 (admission
per batch rather than as each worker finishes) and the run skill's
background-dispatch default (§7). Issue #22.

A pre-approved run dispatches every bee **in the foreground** (`Agent` with
`run_in_background: false`), batching an admitted set of Builders, up to the cap, as
parallel calls in one message. Every Builder re-dispatch (fix round, rebase re-open)
is a **fresh foreground Builder working in the task's existing worktree**, never a
`SendMessage` resume. Bees carry a `maxTurns` limit; one that returns without a
handback ends the run (`task-timeout` or `task-failed`). Before the Queen stops, she
re-reads `run.json`: a run still `in-progress` is closed `halted` with the new
terminal reason **`session-ending`**, listing every task not `landed` or `failed`.

**Why:** a pre-approved run is usually headless (`claude -p`). Once the Queen's turn
ends, a headless session waits for background subagents only until an idle limit
(`CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`, 10 minutes by default), then stops them and
drops their work. In #22 the run ended about 16 minutes after its only Builder was
dispatched in the background: `run.json` `in-progress`, `terminal: null`, nothing
built. A foreground call keeps the Queen's turn open until the bee hands back, so the
limit never applies. A `SendMessage` resume runs in the background, so it would bring
the limit back; hence the fresh Builder.

Tested on 2026-11-30 with Claude Code 2.1.332 in `claude -p`: an `Agent` call with
`run_in_background: false` blocked about 96 s and returned the subagent's handback in
the same turn. With `run_in_background: true` the turn ended at once; the session
waited and gave the Queen a new turn when the subagent finished (within the limit).
A bee started with `isolation: worktree` could edit and commit in another worktree by
absolute path, and its own unused worktree was removed afterwards. Sources:
code.claude.com docs — headless ("Background tasks at exit"), sub-agents (`maxTurns`,
resume).

ADR-0004 rejected "a fresh Builder per round (throws away worktree + context)". This
keeps the worktree, so the WIP survives; only the Builder's context is new, which the
task record and findings in its bundle replace. That route was already ADR-0004's
fallback; a pre-approved run simply always takes it.

**Alternative kept as a recommendation:** keeping background dispatch and asking
callers to raise or remove the idle limit. It works within the limit, but leaves the
run's survival to a caller's environment, so it is advice for callers, not the
mechanism.

**Rejected:** foreground dispatch for interactive runs (a human session has later
turns, and background keeps the Queen responsive); a detached fleet that survives the
session (still unbuilt, ADR-0012); having the caller patch `run.json` after the fact
(the Queen is the sole writer, ADR-0006).
