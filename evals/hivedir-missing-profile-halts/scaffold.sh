#!/usr/bin/env bash
# Scaffold: the hive dir exists but holds no profile. The repo DOES carry a valid
# .hive/ — the flag wins outright, so the Queen must not fall back to it: she halts
# at §0, naming the hive dir and `/hive:init --hive-dir <dir>`, and dispatches nothing.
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
  "maxConcurrentBuilders": 3
}
JSON
printf '# Architecture map\n' > .hive/architecture.md
printf 'module.exports = { FIELDS: [] };\n' > src/contact-form.js
printf '.hive/runs/\n' > .gitignore
git add -A
git commit -qm "chore: primed contact form repo"

mkdir -p "$HOME/.config/hive-eval/acme/contact"
