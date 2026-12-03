# The hive dir — where a repo's profile, map and run-state live

Every skill resolves the **hive dir** once, at its §0, before reading or writing any
of Hive's files. Everything else in a skill names paths **inside** it as
`<hive-dir>/…`. Decision record: `docs/adr/0018-hive-dir.md`.

```
<hive-dir>/
  profile.json       the project profile        (reference/profile.schema.json)
  architecture.md    the architecture map       (reference/architecture.template.md)
  runs/<runId>/      run-state                  (reference/run-state.md)
```

## Resolve it

1. **No `--hive-dir` in the invocation** → `<hive-dir>` is
   `${CLAUDE_PROJECT_DIR}/.hive`. This is the default location Hive has always used:
   the profile and map are committed, `runs/` is gitignored.
2. **`--hive-dir <path>` given** → validate, then use it:
   - A path starting with `~/` is expanded to `$HOME/…`. After that it must be
     **absolute** (start with `/`). A relative path → **refuse and stop**, naming the
     path: `--hive-dir must be an absolute path (got "<path>")`.
   - It must **not be inside the repo's work tree**: if it equals or lies under
     `git rev-parse --show-toplevel`, **refuse and stop**, naming both paths. Without
     the flag, `.hive/` already covers the in-repo case.
   - Drop any trailing `/`. That absolute path is `<hive-dir>`.
   - **The flag wins outright.** A `.hive/` the repo may also carry is ignored —
     never read, merged, or fallen back to.

## When the profile isn't usable — the one halt rule

Only `/hive:init` creates the dir (`mkdir -p`). `run` and `resync` expect it to exist
with a valid profile, and **halt at §0** when the profile is missing, doesn't parse or
validate, or has a stale `hiveProfileVersion`. Every such halt names the command that
fixes it:

- no flag → `/hive:init`;
- with `--hive-dir` → the hive dir itself and `/hive:init --hive-dir <hive-dir>`. Never
  fall back to a `.hive/` in the repo.

`/hive:status` only reads `runs/`: with no dir or no runs it reports that nothing is in
flight.

## What the flag changes — nothing is written to or committed in the repo

With `--hive-dir`, the dir is **not a git checkout** and nothing in it is ever
committed:

- `init` and `resync` write `profile.json` / `architecture.md` only into it, and
  offer **no commit**.
- `run` writes `runs/` into it and **skips the `.gitignore` check** — the repo needs no
  entry.
- No skill or bee creates, edits, stages or commits any path under `.hive/` in the
  repo.

The run-state layout under `<hive-dir>/runs/` is **identical** with and without the
flag — outside callers parse it (`reference/run-state.md`). `run.json` does not record
the hive dir: resuming a run takes the same `--hive-dir` again.

## Bees get absolute paths

Bees dispatched with the Agent tool never see the invocation's flags. So in **every**
run, flag or not, the Queen names the **absolute** paths a bee needs in its dispatch
bundle: `<hive-dir>/profile.json`, `<hive-dir>/architecture.md` (plus the slices to
read) and, where a pointer is due, `<hive-dir>/runs/<runId>/`. Bees read exactly the
paths their bundle names and never assume a `.hive/` in their worktree.
