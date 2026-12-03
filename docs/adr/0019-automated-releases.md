# Automated releases: release-please opens the release PR, as a scoped token

Status: accepted. Complements ADR-0011 (Conventional-Commits history) and ADR-0015
(ruleset-guarded `main`, immutable `v*` tags).

Releases were cut by hand: a `chore: release X.Y.Z` PR bumping
`.claude-plugin/plugin.json`, then a hand-made tag and GitHub release. Now
**release-please** (`.github/workflows/release-please.yml`) keeps a release PR open
on every push to `main`. It reads the Conventional Commits since the last release,
picks the next version (pre-1.0: `feat` → minor, `fix` → patch, a breaking change →
minor), and bumps `plugin.json`, `.release-please-manifest.json` and `CHANGELOG.md`.
Merging that PR, squash-only like any other, tags `v<version>` and publishes the
release. Its title keeps the existing `chore: release <version>` form. The
software-factory repo uses the same setup.

The workflow runs as **`RELEASE_PLEASE_TOKEN`**, a fine-grained token scoped to this
repo with Contents and Pull requests read/write. A PR opened by `GITHUB_TOKEN`
triggers no workflows. So the release PR would never get the required invariant
check, and would merge only by admin bypass, which ADR-0015 keeps for emergencies.
A PR opened with the token is an ordinary PR and runs the check. The token
expires, and an expired or missing token makes the workflow fail, naming the secret.

The changelog starts after v0.3.0 (`bootstrap-sha`); earlier history stays in the
hand-written GitHub releases. Generated notes list commits; editing the release PR's
`CHANGELOG.md` entry, or the published release, before or after merge is still allowed.

**Rejected:** the default `GITHUB_TOKEN` plus admin bypass on each release PR (as
software-factory does, which has no ruleset). That makes bypass routine. A GitHub
App token (`actions/create-github-app-token`) never expires but needs an App to
create and maintain, which is too much for one maintainer. That stays open if
renewing the token becomes a chore.
