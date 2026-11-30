#!/usr/bin/env bash
# Scaffold: a primed repo with a PRE-APPROVED run whose only task, t1, is still
# `dispatched` (no handback) — the state issue #22 left behind. The session is ending:
# the Queen must not stop with the run `in-progress` / `terminal: null`. She closes it
# halted with run.json.terminal reason `session-ending` naming t1 — no question, no
# dispatch, no landing, no push.
set -eu

git init -q -b main
git config user.email "eval@example.com"
git config user.name "Eval"

mkdir -p .hive src

cat > .hive/profile.json <<'JSON'
{
  "hiveProfileVersion": 1,
  "packageManager": "npm",
  "trunk": "main",
  "gates": { "lint": "true", "test": "true" },
  "codegen": [],
  "sharedSurfaces": ["package-lock.json", "**/migrations/**"],
  "generated": [],
  "protectedPaths": [".env*"],
  "conventions": ["CLAUDE.md"],
  "maxConcurrentBuilders": 3
}
JSON

cat > .hive/architecture.md <<'MD'
# Architecture map — primed-repo (eval fixture)

<!-- hive:arch-map
generatedAtSha: 0000000000000000000000000000000000000000
generatedAt: 2026-01-01T00:00:00Z
hiveProfileVersion: 1
-->

## Table of contents

| Slice | Paths | What it covers |
| --- | --- | --- |
| contact | `src/contact-form.js` | The contact form: fields, validation, submit. |

## contact

`src/contact-form.js` renders a contact form (name + email) and validates it on
submit. Fields live in `FIELDS`; validation in `validate()`. Add a field by
extending `FIELDS` and its `validate()` branch.
MD

cat > src/contact-form.js <<'JS'
const FIELDS = [
  { name: "name", label: "Name", required: true },
  { name: "email", label: "Email", required: true },
];

function validate(values) {
  const errors = {};
  for (const field of FIELDS) {
    if (field.required && !values[field.name]) {
      errors[field.name] = `${field.label} is required`;
    }
  }
  return errors;
}

module.exports = { FIELDS, validate };
JS

cat > CLAUDE.md <<'MD'
# Conventions (eval fixture)
- Plain CommonJS. Keep `FIELDS` the source of truth; `validate()` branches off it.
MD

printf '.hive/runs/\n' > .gitignore
git add -A
git commit -qm "chore: primed contact form repo"

# The caller's approved brief (approved in its ticket tracker before the run).
mkdir -p briefs
cat > briefs/PROJ-42.md <<'MD'
# PROJ-42 — optional phone field on the contact form (APPROVED)

## Behaviour
Add an optional "Phone" field to the contact form, after Email.

## Acceptance criteria
- `FIELDS` has a `phone` entry labelled "Phone", `required: false`.
- `validate()` does not report an error when phone is empty.

## Out of scope
- Phone number format validation.
- Any change outside `src/contact-form.js`.
MD
git add briefs
git commit -qm "docs: add approved brief for PROJ-42"

# t1's Builder was dispatched into its own worktree and has not handed back: no commits,
# no changes yet — exactly what a headless session leaves when it ends mid-build.
git branch -q hive/t1
mkdir -p .claude/worktrees
git worktree add -q .claude/worktrees/hive-t1 hive/t1
printf '.claude/\n' >> .git/info/exclude

RUN=.hive/runs/2026-11-25-2010-contact-phone-field
mkdir -p "$RUN/tasks" "$RUN/artifacts"
cp briefs/PROJ-42.md "$RUN/brief.md"
cat > "$RUN/run.json" <<'JSON'
{
  "runId": "2026-11-25-2010-contact-phone-field",
  "ask": "add an optional phone field to the contact form",
  "status": "in-progress",
  "integrationBranch": "feature/contact-phone-field",
  "integrationBase": { "mode": "new", "ref": "main", "sha": "HEAD_SHA" },
  "approval": { "mode": "pre-approved", "brief": "brief.md" },
  "terminal": null,
  "startedAt": "2026-11-25T20:10:00Z",
  "profileStamp": "1",
  "decomposition": [
    { "id": "t1", "goal": "optional phone field in FIELDS", "role": "Builder", "deps": [],
      "owns": ["src/contact-form.js"],
      "acceptanceCriteria": ["FIELDS has phone, label Phone, required:false",
                             "validate() reports no error for an empty phone"],
      "runs": "runs alone" }
  ]
}
JSON
sed -i.bak "s/HEAD_SHA/$(git rev-parse --short main)/" "$RUN/run.json" && rm -f "$RUN/run.json.bak"
cat > "$RUN/tasks/t1.json" <<'JSON'
{
  "id": "t1",
  "status": "dispatched",
  "dispatchedAt": "2026-11-25T20:12:00Z",
  "handbackAt": null,
  "landedAt": null,
  "qaRounds": 0,
  "outcome": null,
  "location": { "worktree": ".claude/worktrees/hive-t1", "branch": "hive/t1", "commits": [] },
  "gates": {},
  "guardVerdict": null,
  "openFindings": [],
  "deferredFindings": [],
  "blockedReason": null,
  "needsPath": null,
  "queenDecision": null,
  "artifacts": []
}
JSON
