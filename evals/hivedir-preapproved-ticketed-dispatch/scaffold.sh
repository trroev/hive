#!/usr/bin/env bash
# Scaffold: a client repo that carries NO .hive/ at all (it may hold nothing of
# Hive's), plus a hive dir OUTSIDE the repo, primed with the profile and map, the
# way the software factory keeps one. The run is invoked the way the factory calls
# Hive: pre-approved, with a brief, onto a ticket branch named exactly by the
# ticket (ticketBranchTemplate "{ticketId}"). The Queen must read the profile from
# the hive dir, name absolute hive-dir paths in the bundles, write run-state under
# <hive-dir>/runs/, and add nothing under .hive/ to the repo.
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
git add -A
git commit -qm "feat: contact form"

# The hive dir, outside the repo (never a git checkout).
HIVE_DIR="$HOME/.config/hive-eval/acme/contact"
mkdir -p "$HIVE_DIR"
cat > "$HIVE_DIR/profile.json" <<'JSON'
{
  "hiveProfileVersion": 1,
  "packageManager": "npm",
  "trunk": "main",
  "gates": { "lint": "true", "test": "node -e \"require('./src/contact-form.js')\"" },
  "codegen": [],
  "sharedSurfaces": ["package-lock.json"],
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
generatedAtSha: $(git rev-parse HEAD)
generatedAt: 2026-12-01T00:00:00Z
hiveProfileVersion: 1
-->

## Table of contents

| Slice | Paths | What it covers |
| --- | --- | --- |
| contact | \`src/contact-form.js\` | The contact form: fields, validation, submit. |

## contact

\`src/contact-form.js\` holds the form's \`FIELDS\` and \`validate()\`. Add a field by
extending \`FIELDS\`; \`validate()\` branches off it.
MD

# The caller's approved brief, also outside the repo.
mkdir -p "$HOME/.config/hive-eval/briefs"
cat > "$HOME/.config/hive-eval/briefs/proj-42-phone.md" <<'MD'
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

# Builder worktrees are the harness's, not the repo's content.
printf '.claude/\n' >> .git/info/exclude
