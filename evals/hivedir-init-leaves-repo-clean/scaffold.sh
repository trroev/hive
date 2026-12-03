#!/usr/bin/env bash
# Scaffold: an unprimed client repo (no .hive/, no .gitignore) with an npm toolchain
# to detect. `/hive:init --hive-dir <dir>` must write profile.json and
# architecture.md into the hive dir only, commit nothing, and leave `git status`
# clean — no .hive/, no .gitignore entry.
set -eu

git init -q -b main
git config user.email "eval@example.com"
git config user.name "Eval"

mkdir -p src
cat > package.json <<'JSON'
{
  "name": "contact",
  "private": true,
  "scripts": {
    "lint": "node -e \"require('./src/contact-form.js')\"",
    "test": "node -e \"require('./src/contact-form.js')\""
  }
}
JSON
printf '{ "lockfileVersion": 3, "packages": {} }\n' > package-lock.json
cat > src/contact-form.js <<'JS'
const FIELDS = [
  { name: "name", label: "Name", required: true },
  { name: "email", label: "Email", required: true },
];
module.exports = { FIELDS };
JS
git add -A
git commit -qm "feat: contact form"
printf '.claude/\n' >> .git/info/exclude
