#!/usr/bin/env bash
#
# check-invariants.sh — the deterministic half of Hive's self-test harness.
#
# Hive is a plugin made of prose: its behavior lives in skill/agent markdown, so
# a load-bearing rule can silently regress with a careless edit and nothing
# catches it. This script asserts that each such rule is still present in the
# text, grouped by the four lifecycle phases (decompose → dispatch → QA →
# integrate), plus the cross-cutting pre-approved (unattended) mode and the hive dir. It is the
# layer that runs *today* — zero deps, deterministic, free
# — alongside the richer `claude plugin eval` suite in evals/ (see evals/README.md).
#
# A row asserts a short "term of art" — a distinctive phrase a benign rewording
# would keep but a real regression (deleting the rule) would drop. Any miss is a
# regression: the run reports it and exits 1.
#
# Usage:   bash scripts/check-invariants.sh
# Exit:    0 = every invariant intact · 1 = one or more regressed
#
set -u

# Repo root = the parent of this script's dir, so the check runs from anywhere.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || { echo "cannot cd to repo root: $ROOT" >&2; exit 1; }

pass=0
fail=0

# assert PHASE FILE "label" "pattern" [mode]
#   mode: F (fixed string, default) | E (extended regex)
assert() {
  local phase="$1" file="$2" label="$3" pattern="$4" mode="${5:-F}"
  local found=1
  if [ ! -f "$file" ]; then
    printf '  \033[31mFAIL\033[0m [%s] %s\n        missing file: %s\n' "$phase" "$label" "$file"
    fail=$((fail + 1))
    return
  fi
  if [ "$mode" = "E" ]; then
    grep -qE -- "$pattern" "$file" && found=0
  else
    grep -qF -- "$pattern" "$file" && found=0
  fi
  if [ "$found" -eq 0 ]; then
    printf '  \033[32mok\033[0m   [%s] %s\n' "$phase" "$label"
    pass=$((pass + 1))
  else
    printf '  \033[31mFAIL\033[0m [%s] %s\n        %s no longer matches: %s\n' \
      "$phase" "$label" "$file" "$pattern"
    fail=$((fail + 1))
  fi
}

# refute PHASE FILE "label" "pattern" — the (extended-regex) pattern must NOT match
refute() {
  local phase="$1" file="$2" label="$3" pattern="$4"
  if [ ! -f "$file" ]; then
    printf '  \033[31mFAIL\033[0m [%s] %s\n        missing file: %s\n' "$phase" "$label" "$file"
    fail=$((fail + 1))
  elif grep -qE -- "$pattern" "$file"; then
    printf '  \033[31mFAIL\033[0m [%s] %s\n        %s still matches: %s\n' \
      "$phase" "$label" "$file" "$pattern"
    fail=$((fail + 1))
  else
    printf '  \033[32mok\033[0m   [%s] %s\n' "$phase" "$label"
    pass=$((pass + 1))
  fi
}

RUN="skills/run/SKILL.md"
BUILDER="agents/builder.md"
SCOUT="agents/scout.md"
GUARD="agents/guard.md"
FORAGER="agents/forager.md"
SCHEMA="reference/profile.schema.json"

echo "Hive invariant check — the lifecycle rules that must not regress"
echo

# ── DECOMPOSE ────────────────────────────────────────────────────────────────
# The Queen turns a loose ask into an aligned DAG; these are the rules that keep
# that decomposition safe and human-gated.
assert decompose "$RUN" "precondition: unprimed repo → tell the user the init command and stop" \
  'run the init command `hive-dir.md` gives'
assert decompose "$RUN" "overlap is sequenced, never parallelized" \
  'sequenced, never parallelized'
assert decompose "$RUN" "shared surfaces auto-serialize" \
  'auto-serialize'
assert decompose "$RUN" "the align checkpoint gates all dispatch" \
  'Never dispatch before align'

# ── DISPATCH ─────────────────────────────────────────────────────────────────
# Only the Queen dispatches; bees are walled by construction. These live in the
# agent frontmatter (the enforcement) plus the run skill's throttle.
assert dispatch "$BUILDER" "Builder runs in an isolated worktree" \
  'isolation: worktree'
assert dispatch "$BUILDER" "Agent stripped from the Builder (only the Queen dispatches)" \
  'disallowedTools: Agent'
assert dispatch "$BUILDER" "Builder rides the session model (inherit)" \
  'model: inherit'
assert dispatch "$SCOUT" "read-only wall: Scout strips Edit/Write/NotebookEdit/Agent" \
  'disallowedTools: Edit, Write, NotebookEdit, Agent'
assert dispatch "$GUARD" "read-only wall: Guard strips Edit/Write/NotebookEdit/Agent" \
  'disallowedTools: Edit, Write, NotebookEdit, Agent'
assert dispatch "$FORAGER" "read-only wall: Forager strips writes and Bash" \
  'disallowedTools: Edit, Write, NotebookEdit, Agent, Bash'
assert dispatch "$FORAGER" "Forager pins sonnet (the one non-inherit bee)" \
  'model: sonnet'
assert dispatch "$RUN" "Queen self-throttles under the concurrency cap" \
  'self-throttle'

# ── QA ───────────────────────────────────────────────────────────────────────
# The autonomous Guard ↔ Builder loop between the two human gates.
assert qa "$RUN" "blocked and failed never collapse into one path" \
  '`blocked` ≠ `failed`'
assert qa "$RUN" "fix rounds are bounded by a trend-aware round cap" \
  'trend-aware round cap'
assert qa "$RUN" "blocking findings route to the same Builder via SendMessage" \
  'SendMessage'
assert qa "$RUN" "a clean pass is clean — no manufactured fix round" \
  'A clean pass is clean'

# ── INTEGRATE ────────────────────────────────────────────────────────────────
# The Queen lands green branches locally and hands the human the push.
assert integrate "$RUN" "nothing in Hive pushes — the push is the human's" \
  'Never push'
assert integrate "$RUN" "gates re-run after every merge (green combined, not per-branch)" \
  'Gates re-run after every merge'
assert integrate "$RUN" "integration lands on a local branch, never trunk" \
  'never trunk'
assert integrate "$RUN" "fast-forward landings keep clean history" \
  '--ff-only'
assert integrate "$RUN" "the Queen never resolves a conflict herself" \
  'never resolve[s]? a (code )?conflict' E
assert integrate "$RUN" "a caller-supplied ticket ID names the integration branch" \
  '{ticketId}'
assert integrate "$SCHEMA" "the profile carries a ticket-aware branch template" \
  '"ticketBranchTemplate"'
assert integrate "$RUN" "an existing target branch is built onto, not recreated from trunk" \
  'build onto the existing branch'
assert integrate "$RUN" "an existing branch's commits are never rolled back or rewritten" \
  'never below its opening tip'
assert integrate "$RUN" "a missing target branch still branches from trunk (today's behaviour)" \
  'No ticket branch yet → branch from trunk'
assert integrate "$RUN" "an existing branch's opening tip is proven green before the first land" \
  'Run the gates on the opening tip'
assert integrate "$BUILDER" "Builders start from the run's integration base" \
  'integration base'

# ── PRE-APPROVED (unattended) ────────────────────────────────────────────────
# A caller-approved brief stands in for both human gates; escalations end the run
# with a machine-readable outcome instead of waiting. Still never pushes.
assert preapproved "$SCHEMA" "pre-approved mode is a profile opt-in (off by default)" \
  '"preApproved"'
assert preapproved "$RUN" "the approved brief stands in for gate 1 (align)" \
  'the brief is the approval'
assert preapproved "$RUN" "gate 2 auto-confirms in pre-approved mode" \
  'auto-confirm'
assert preapproved "$RUN" "an escalation ends a pre-approved run instead of waiting" \
  'ends the run instead of waiting'
assert preapproved "$RUN" "the terminal outcome is recorded machine-readably" \
  'run.json.terminal'
assert preapproved "$RUN" "pre-approved mode still never pushes, merges to trunk, or opens a PR" \
  'never what Hive may do'
assert preapproved "$RUN" "pre-approved bees are dispatched in the foreground (the turn can't outlive them)" \
  'run_in_background: false'
assert preapproved "$RUN" "a pre-approved run never ends its session with a bee still dispatched" \
  'bee in flight'
assert preapproved "$RUN" "a pre-approved run closes itself halted (session-ending) before it stops" \
  'Last act before you stop'
assert preapproved "reference/run-state.md" "run-state lists the session-ending reason code" \
  'session-ending'

# ── HIVE DIR ─────────────────────────────────────────────────────────────────
# Profile, map and run-state live in the hive dir: <repo>/.hive by default, or a
# directory outside the repo with --hive-dir (ADR-0018). Bees never see the
# Queen's flags, so they must read absolute paths from their bundle.
# The full rule lives once, in reference/hive-dir.md; each skill carries the same
# short pointer that keeps the essentials (default, refusal, flag wins).
for skill in skills/run/SKILL.md skills/init/SKILL.md skills/resync/SKILL.md skills/status/SKILL.md; do
  assert hivedir "$skill" "$(basename "$(dirname "$skill")") resolves the hive dir by reference/hive-dir.md" \
    'Resolve the hive dir.*hive-dir\.md' E
  assert hivedir "$skill" "$(basename "$(dirname "$skill")") refuses a relative or in-repo --hive-dir" \
    'a relative or in-repo'
done
assert hivedir "reference/hive-dir.md" "a relative --hive-dir is refused" \
  'must be an absolute path'
assert hivedir "reference/hive-dir.md" "a --hive-dir inside the repo's work tree is refused" \
  'git rev-parse --show-toplevel'
assert hivedir "reference/hive-dir.md" "an unusable hive-dir profile halts naming /hive:init --hive-dir" \
  '/hive:init --hive-dir <hive-dir>'
assert hivedir "reference/hive-dir.md" "the halt covers a stale hiveProfileVersion, not just a missing profile" \
  'stale `hiveProfileVersion`'
assert hivedir "$RUN" "run's no-profile halt names /hive:init --hive-dir with the flag" \
  '/hive:init --hive-dir <hive-dir>'
assert hivedir "skills/resync/SKILL.md" "resync's no-profile halt names /hive:init --hive-dir with the flag" \
  '/hive:init --hive-dir <hive-dir>'
assert hivedir "$RUN" "run's stale-version halt names the hive-dir init command, not plain /hive:init" \
  're-run the init command `hive-dir.md` gives'
assert hivedir "reference/hive-dir.md" "the flag wins outright — never fall back to a repo .hive/" \
  'never read, merged, or fallen back to'
assert hivedir "$RUN" "bundles name hive-dir paths absolutely" \
  '**absolute path**'
assert hivedir "skills/init/SKILL.md" "init --hive-dir primes without writing to the repo" \
  'primes the repo without writing to it'
assert hivedir "reference/run-state.md" "the runs/ layout is identical with or without --hive-dir" \
  'identical either'
for bee in "$BUILDER" "$GUARD" "$SCOUT"; do
  assert hivedir "$bee" "$(basename "$bee" .md) reads the absolute paths its bundle names" \
    'never assume a `.hive/` exists'
  refute hivedir "$bee" "$(basename "$bee" .md) assumes no .hive/ in its worktree" \
    '^- `.hive/'
done

# ── Roll-up ──────────────────────────────────────────────────────────────────
echo
total=$((pass + fail))
if [ "$fail" -eq 0 ]; then
  printf '\033[32mPASS\033[0m — %d/%d invariants intact\n' "$pass" "$total"
  exit 0
else
  printf '\033[31mFAIL\033[0m — %d/%d invariants regressed\n' "$fail" "$total"
  echo "A load-bearing rule was removed or reworded past recognition. Restore it," \
       "or — if the change is intentional — update this check to match." >&2
  exit 1
fi
