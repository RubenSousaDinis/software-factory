# software-factory: working on the factory itself

This repo is a Claude Code plugin. The plugin itself is `plugin/` (agents, skills, manifest, icon): that
folder is what the plugin directory scans, so it holds only Markdown, JSON, the LICENSE and the icon,
never scripts, a `CLAUDE.md`, or dotfiles. Scripts live in `scripts/`, docs in `README.md` and `docs/`. Users install it from the marketplace, which points at the latest
release tag, so `main` can hold unreleased work.

- Every change adds a line under `## Unreleased` in `CHANGELOG.md`, written for someone deciding
  whether to update: what changes in how the agents behave, not which files moved.
- `claude plugin validate .` and `claude plugin validate --profile directory --strict plugin` pass
  before every commit.
- Script changes keep `.github/ci/smoke-linux.sh` passing (it runs in CI on Ubuntu); behaviour changes get a smoke test in a throwaway repo (`claude -p --agent software-factory:<role>`),
  and the README or `docs/how-it-works.md` say what changed when users would notice.
- Text under `plugin/` names no commands, CLI flags, `$VARIABLES`, settings files or the project rules
  file by name (CI checks it): the directory refuses them. Describe the action in words; exact commands
  go in `scripts/` (e.g. `factory-up` hands the CTO its run commands) or the top-level README.
- Agent and skill frontmatter holds only `name`, `description` and `model` (CI enforces it): the
  directory refuses other keys. Effort goes in the scripts (`--effort`) and the Agent tool call;
  skills an agent needs are loaded by a line at the top of its instructions.
- Releases: `scripts/release <x.y.z>` (minor for behaviour changes, patch for fixes). It moves the
  changelog notes, bumps the versions, tags `software-factory--v<x.y.z>`, pushes, and publishes the
  GitHub Release. Don't bump versions or tag by hand.
- Feedback issues (label `feedback`) come from `/factory-feedback`; reference them in the changelog
  line that fixes them (`(#12)`).
