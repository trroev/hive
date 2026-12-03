# The hive dir: profile, map and run-state can live outside the repo

Status: accepted. Refines ADR-0006 (run state on disk), ADR-0007 (architecture map)
and ADR-0009 (project profile) — where those files live, not what they hold.

Hive keeps a repo's project profile, architecture map and run-state in one
directory, the **hive dir**. By default it is `<repo>/.hive/`, exactly as before.
`/hive:run`, `/hive:init`, `/hive:resync` and `/hive:status` take an optional
`--hive-dir <path>` that moves it outside the repo:

- **Resolution, once, at §0 of every skill.** No flag → `${CLAUDE_PROJECT_DIR}/.hive`.
  With the flag, the path must be absolute or start with `~/` (expanded to `$HOME`);
  a relative path, or one inside the repo's work tree, is refused and the skill
  stops, naming the path. The flag wins outright: a repo's own `.hive/` is ignored,
  never merged or fallen back to.
- **Only `init` creates the dir** (`mkdir -p`). `run` and `resync` halt at §0 when the
  dir holds no valid profile, naming the dir and `/hive:init --hive-dir <dir>`;
  `status` reports there are no runs.
- **Bees get absolute paths, in every run.** The Queen names the resolved profile,
  map and run-dir paths in each dispatch bundle, with or without the flag. Bee
  prompts never assume a `.hive/` in their worktree. Without the flag a Builder now
  reads the main checkout's committed profile rather than its worktree's copy; both
  come from the same commit.
- **With the flag, nothing is written to or committed in the repo.** `init` and
  `resync` write only into the dir and offer no commit; `run` writes `runs/` there and
  skips the `.gitignore` check. The dir is not a git checkout.
- **Run-state layout is unchanged.** `<hive-dir>/runs/<runId>/` holds `run.json`,
  `tasks/`, `artifacts/` and `brief.md` exactly as `.hive/runs/` does
  (`reference/run-state.md`); `run.json` gains no field. Resuming a run needs the same
  `--hive-dir`.
- **No profile version bump.** The profile format is unchanged and the profile does
  not record its own location, so `hiveProfileVersion` stays `1`.

**Why:** the software factory builds client repos that may carry no AI tooling and
nothing added for configuration, and whose architecture maps can't live in another
GitHub repo. Hive halted there at §0 ("no profile"). The factory passes
`--hive-dir ~/.config/software-factory/hive/<owner>/<repo>/` and reads run-state from
`<hive-dir>/runs/`, so that layout is a contract.

**Considered:** an environment variable (`HIVE_DIR`) as well as the flag — bees
dispatched with the Agent tool see neither the slash-command arguments nor an
export from the Queen's shell, so it would only help a caller that sets it on the
`claude` process; the bundle already carries the paths, and a variable can be added
later without breaking anything. Absolute bundle paths only when the flag is given —
rejected so bees never branch on mode. Recording `hiveDir` in `run.json` — rejected;
it says nothing a reader of that file doesn't already know, and the factory parses
the layout.

**Rejected:** falling back to `<repo>/.hive/` when the hive dir lacks a profile (a
client build could silently read the wrong profile); committing `.hive/` at the base
of the build and dropping it before the push (depends on Hive internals and is
fragile); a hive dir inside the work tree (dirties `git status`, defeating the point).

**Known limit:** Builders still run under the harness's `isolation: worktree`, which
places their worktrees under `<repo>/.claude/worktrees/`. They are short-lived, on no
branch, and never committed; moving them would mean replacing harness isolation.
