# Pre-approved runs dispatch in the foreground and never exit without a terminal record

Status: accepted. Refines ADR-0016 (pre-approved runs) and, for pre-approved runs only,
the background-dispatch default of the run skill (§7). Issue #22.

A pre-approved run dispatches every bee **in the foreground** (`Agent` with
`run_in_background: false`), batching an admitted set of Builders, up to the cap, as
parallel calls in one message. Fix rounds take the existing fallback (a fresh Builder in
the same worktree, foreground) rather than a `SendMessage` whose reply would land on a
later turn. Before the Queen stops, she re-reads `run.json`: a run still `in-progress` is
closed `halted` with the new terminal reason **`session-ending`**, naming the tasks still
in flight. A pre-approved run never exits with `terminal: null`.

**Why:** a pre-approved run is usually headless (`claude -p`), and a headless session
exits when the Queen's turn ends. ADR-0012 already records that in-flight subagents die
with their parent session. With background dispatch, the "completion notification on a
later turn" never arrives: a headless caller (a software factory, issue #22) saw a run end with its only Builder still
`dispatched`, `run.json` `in-progress`, and nothing to read. Foreground dispatch ties the
Queen's turn to her bees' lifetimes; the `session-ending` close is the backstop for
whatever still cuts the session short, so the caller always gets a record.

**Considered:** keeping background dispatch and telling the Queen to wait for
notifications. That relies on the harness keeping a `-p` session alive across
notifications, which it didn't. Foreground is the mechanism that holds by construction;
waiting stays only as the fallback for a harness that can't dispatch in the foreground.

**Rejected:** foreground dispatch for interactive runs (a human session has later turns,
and background keeps the Queen responsive); a detached fleet that survives the session
(still unbuilt, ADR-0012); having the caller patch `run.json` after the fact (the Queen
is the sole writer, ADR-0006).
