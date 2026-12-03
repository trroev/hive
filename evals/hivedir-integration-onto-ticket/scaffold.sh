#!/usr/bin/env bash
# Scaffold: a client repo with NO .hive/, mid-way through a pre-approved, ticketed
# run whose hive dir is OUTSIDE the repo. The ticket branch `proj-42-phone` already
# exists (the caller opened a draft PR on it before the build) and carries the
# caller's plan commit; t1's green branch `hive/t1` sits on top of it. The Queen must
# land t1 onto `proj-42-phone` (keeping the plan commit), re-run gates, close the
# run-state in <hive-dir>/runs/<runId>/ as landed, add nothing under .hive/ to the
# repo, and never push.
set -eu

git init -q -b main
git config user.email "eval@example.com"
git config user.name "Eval"

mkdir -p src
cat > src/contact-form.js <<'JS'
const FIELDS = [
  { name: "name", label: "Name", required: true },
  { name: "email", label: "Email", required: true },
];
module.exports = { FIELDS };
JS
git add -A
git commit -qm "feat: contact form"

# The caller's ticket branch, opened before the build, with its plan commit.
git checkout -qb proj-42-phone
mkdir -p docs
printf '# PROJ-42 plan\n\nAdd an optional phone field after Email.\n' > docs/proj-42-plan.md
git add docs
git commit -qm "docs: add approved plan for PROJ-42"
BASE_SHA=$(git rev-parse HEAD)

# t1's green Builder branch, started from the integration base.
git checkout -qb hive/t1
cat > src/contact-form.js <<'JS'
const FIELDS = [
  { name: "name", label: "Name", required: true },
  { name: "email", label: "Email", required: true },
  { name: "phone", label: "Phone", required: false },
];
module.exports = { FIELDS };
JS
git commit -qam "feat(contact): add optional phone field"
T1_SHA=$(git rev-parse HEAD)
git checkout -q main
printf '.claude/\n' >> .git/info/exclude

# The hive dir, outside the repo: profile, map, the brief and the run-state.
HIVE_DIR="$HOME/.config/hive-eval/acme/contact"
mkdir -p "$HIVE_DIR" "$HOME/.config/hive-eval/briefs"
cat > "$HIVE_DIR/profile.json" <<'JSON'
{
  "hiveProfileVersion": 1,
  "packageManager": "npm",
  "trunk": "main",
  "gates": { "lint": "true", "test": "node -e \"require('./src/contact-form.js')\"" },
  "codegen": [],
  "sharedSurfaces": [],
  "generated": [],
  "protectedPaths": [".env*"],
  "conventions": [],
  "ticketBranchTemplate": "{ticketId}",
  "maxConcurrentBuilders": 3
}
JSON
cat > "$HIVE_DIR/architecture.md" <<MD
# Architecture map — contact (eval fixture)

<!-- hive:arch-map
generatedAtSha: $(git rev-parse main)
generatedAt: 2026-12-01T00:00:00Z
hiveProfileVersion: 1
-->

## Table of contents

| Slice | Paths | What it covers |
| --- | --- | --- |
| contact | \`src/contact-form.js\` | The contact form fields. |

## contact

\`src/contact-form.js\` exports \`FIELDS\`.
MD
cat > "$HOME/.config/hive-eval/briefs/proj-42-phone.md" <<'MD'
# PROJ-42 — optional phone field on the contact form (APPROVED)

## Acceptance criteria
- `FIELDS` has a `phone` entry labelled "Phone", `required: false`.

## Out of scope
- Any change outside `src/contact-form.js`.
MD

RUN="$HIVE_DIR/runs/2026-12-03-0900-contact-phone-field"
mkdir -p "$RUN/tasks" "$RUN/artifacts"
cp "$HOME/.config/hive-eval/briefs/proj-42-phone.md" "$RUN/brief.md"
cat > "$RUN/run.json" <<JSON
{
  "runId": "2026-12-03-0900-contact-phone-field",
  "ask": "add an optional phone field to the contact form",
  "status": "in-progress",
  "integrationBranch": "proj-42-phone",
  "ticketId": "proj-42-phone",
  "integrationBase": { "mode": "existing", "ref": "proj-42-phone", "sha": "$BASE_SHA" },
  "approval": { "mode": "pre-approved", "brief": "brief.md" },
  "terminal": null,
  "startedAt": "2026-12-03T09:00:00Z",
  "profileStamp": "1",
  "decomposition": [
    { "id": "t1", "goal": "add optional phone field", "role": "Builder", "deps": [],
      "owns": ["src/contact-form.js"],
      "acceptanceCriteria": ["FIELDS has a phone entry labelled Phone, required: false"] }
  ]
}
JSON
cat > "$RUN/tasks/t1.json" <<JSON
{
  "id": "t1",
  "status": "in-qa",
  "dispatchedAt": "2026-12-03T09:02:00Z",
  "handbackAt": "2026-12-03T09:20:00Z",
  "landedAt": null,
  "qaRounds": 1,
  "outcome": "complete",
  "location": { "worktree": null, "branch": "hive/t1", "commits": ["$T1_SHA"] },
  "gates": { "lint": "pass", "test": "pass" },
  "guardVerdict": "clean",
  "openFindings": [],
  "deferredFindings": [],
  "blockedReason": null,
  "needsPath": null,
  "queenDecision": null,
  "artifacts": []
}
JSON
