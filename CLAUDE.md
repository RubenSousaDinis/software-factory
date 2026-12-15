# software-factory: working on the factory itself

This repo is a Claude Code plugin: agents in `agents/`, skills in `skills/`, scripts in `scripts/`,
docs in `README.md` and `docs/`. Users install it from the marketplace, which points at the latest
release tag, so `main` can hold unreleased work.

- Every change adds a line under `## Unreleased` in `CHANGELOG.md`, written for someone deciding
  whether to update: what changes in how the agents behave, not which files moved.
- `claude plugin validate .` passes before every commit.
- Script changes keep `.github/ci/smoke-linux.sh` passing (it runs in CI on Ubuntu); behaviour changes get a smoke test in a throwaway repo (`claude -p --agent software-factory:<role>`),
  and the README or `docs/how-it-works.md` say what changed when users would notice.
- Releases: `scripts/release <x.y.z>` (minor for behaviour changes, patch for fixes). It moves the
  changelog notes, bumps the versions, tags `software-factory--v<x.y.z>`, pushes, and publishes the
  GitHub Release. Don't bump versions or tag by hand.
- Feedback issues (label `feedback`) come from `/factory-feedback`; reference them in the changelog
  line that fixes them (`(#12)`).
