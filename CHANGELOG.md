# Changelog

Every change to the factory adds a line under **Unreleased**. `scripts/release <version>` turns that
section into the release notes. Versions follow semver: a minor bump changes how agents behave, a
patch fixes something without changing the workflow.

## Unreleased

## 0.21.0 (2026-12-29)

- `/factory-status` in any leader's chat (CPO, CTO or CMO) says what's running in all your projects, what
  waits for you, and whether you can restart the machine. `factory-up` lets the leaders run that one
  read-only command without a permission prompt.

## 0.20.1 (2026-12-29)

- Fix: on macOS, 0.20.0's `factory-up` left the CTO's pane stuck on a half-typed command: its opening
  message had grown past the 1024 characters a starting terminal accepts. The command is now in a file
  and only a short line is typed.

## 0.20.0 (2026-12-29)

- `factory-status`: for every project on the machine, whether its build runs are working, waiting or
  stopped, what each engineer is on and for how long, what waits for the CEO, work that isn't on GitHub,
  and whether it's safe to restart. The CTO answers "what's running?" from it (#6).
- `factory-run --stop-after-cycle` lets the current cycle finish and then stops the runs; while they're
  waiting for work it stops them within seconds. Runs started by an older version can't be asked (#6).
- Update the scripts and link the new one: `ln -s <repo>/scripts/factory-status ~/.local/bin/`. Then
  restart the CTO (`factory-up -r cto`) so it knows the commands.

## 0.19.1 (2026-12-29)

- A usage limit is logged as one, with the time it resets, instead of as a failed cycle, and a finished
  cycle whose report mentions a rate limit no longer stops the runs (#7).
- `factory-run` no longer hands back branches whose PR was already merged or closed as unfinished (#8).
- Build runs look for new CEO directives by label, never by time: a run missed one that was opened
  while it was starting (#5).

## 0.19.0 (2026-12-24)

- `factory-up -t iterm-project`: one iTerm tab per project with a pane per leader. Panes are tagged, so
  a restart types into the leader's own pane and a new leader splits the project's tab, instead of
  opening more windows.

## 0.18.0 (2026-12-24)

- Build runs: before each round of reviews or rework, the CTO reads new `ceo-directive` issues and
  answered `ceo-decision` issues again, and a directive that changes priorities comes first. The chat
  CTO tells the CEO a directive waits for the current engineer round and offers to stop the runs (#5).

## 0.17.1 (2026-12-24)

- Fix: 0.16.0's `factory-run` failed every cycle in projects whose grant lets the CTO merge: the
  merge rule's option read the run's prompt as a second tool. The prompt now follows `--`.

## 0.17.0 (2026-12-24)

- Build runs: before each round of reviews or rework, the CTO lists the frontier again and briefs an
  issue that became unblocked to an engineer who's free, at most once per engineer per cycle (#4).

## 0.16.0 (2026-12-24)

- Build-run merges: when "What the CEO allows" lets the CTO merge, `factory-run` and `factory-up` let the
  merge command through the permission check, which could otherwise refuse merges the grant covers
  (#2). If a merge is still refused, the CTO tries the other reviewed PRs once each and opens one
  `ceo-decision` issue listing only the refused ones.
- `factory-run` counts a PR as work only when the CTO can act on it. A PR sent back to another leader
  gets the new `waiting-on-author` label, a PR waiting on the CEO gets `ceo-decision`, and whoever
  unblocks it removes the label. With `-w`, a cycle with nothing to do leads to a wait instead of
  counting towards the stop (#3).

## 0.15.1 (2026-12-22)

- Fix: 0.15.0's `factory-up` stopped with "ITERM_SESSION_ID: unbound variable" outside iTerm
  (Terminal, editors, Linux). `scripts/release` now refuses to release unless CI passed on that commit.

## 0.15.0 (2026-12-22)

- In iTerm, `factory-up` splits the tab you ran it from into panes: the first leader takes your pane,
  the second opens to the right, the rest stack below it. `-t iterm-tabs` gives a tab each instead.

## 0.14.0 (2026-12-22)

- `factory-up` opens the leaders as tabs in the window you ran it from: iTerm or Terminal (Terminal
  needs Accessibility access once). From an editor's terminal it still opens Terminal windows;
  `-t iterm|terminal|windows|tmux` picks explicitly.

## 0.13.1 (2026-12-22)

- Fix: on macOS, a one-key prompt in a new Terminal window (oh-my-zsh's update question) ate the first
  letter of the command `factory-up` typed, so the leader started in the wrong folder and its agent
  wasn't found. The command now starts with a space for such a prompt to swallow.

## 0.13.0 (2026-12-22)

- `factory-new [dir]`: one command for a new project. It creates the git repo and a private GitHub repo
  (`-p` for public), installs both plugins for the project, and opens Claude Code on `/factory-init`.

## 0.12.0 (2026-12-22)

- The agents' and skills' instructions describe git and GitHub actions in words instead of quoting
  commands, so the plugin directory accepts them; the agents do the same work. The CTO gets the build-run
  commands from `factory-up`'s opening message (or from the README if you start it by hand).

- Fix (#1): build runs no longer lose an engineer's work when the run ends first. The CTO starts
  engineers in the foreground during build runs (still in parallel), so the run can't end while one
  works; engineers commit `wip:` every 10 minutes; `factory-run` hands branches an interrupted run left
  to the next cycle.

## 0.11.0 (2026-12-15)

- **Your grant decides what agents do on their own.** `/factory-init` asks which pushes and merges the
  agents may do without you (no default: unanswered means ask before every push and merge) and writes
  it to a "What the CEO allows" section in `CLAUDE.md`. Engineers push and the CTO merges only within
  it; anything else waits for your yes (a `ceo-decision` issue in build runs).
- **Build runs start only when you ask.** The CTO no longer starts them at session start; it asks.
  `factory-up`'s opening message asks for them on your behalf (`-n` to not).
- Existing projects: add a "What the CEO allows" section to `CLAUDE.md` (see the template), or the
  agents will ask before every push and merge.

- Privacy policy (PRIVACY.md), linked from the READMEs and plugin.json.

- README: what data the factory reads, stores and sends, and where.

## 0.10.0 (2026-12-15)

- Agent and skill frontmatter is down to `name`, `description` and `model`, which the plugin directory
  accepts. Effort now comes from `factory-up`/`factory-run` (`--effort high` for the CPO and CTO,
  medium for the CMO) and from the leaders, who start engineers and the designer at medium. Engineers
  and the designer load Matt's skills at the start instead of having them preloaded.
  `/factory-feedback` now refuses to run unless you typed it. If you start leaders by hand, add
  `--effort high`.

## 0.9.1 (2026-12-15)

- Fix: installing 0.9.0 failed without GitHub SSH keys; the marketplace now clones over HTTPS.

## 0.9.0 (2026-12-15)

- The plugin now lives in `plugin/`, so the plugin directory can list it: that folder holds only the
  agents, skills, manifest, icon, README and LICENSE. The scripts stay in `scripts/`; installs and
  updates work as before (the marketplace points at `plugin/` in the release tag).
- `/factory-init` keeps its CLAUDE.md template as `claude-md.md` and writes it as `CLAUDE.md`.
- The plugin has an icon.

## 0.8.0 (2026-12-15)

- Linux: `factory-up` starts the leaders in tmux (session `factory-<project>`; `-t tmux` on a Mac too),
  and `factory-up` and `factory-run` keep the machine awake with `systemd-inhibit` where `caffeinate`
  doesn't exist. The CTO starts runs with plain `factory-run`.
- `factory-up` no longer starts a second copy of a leader that's already running; `-r` restarts it.
- README: what the factory does on your machine (unattended runs, GitHub writes, usage), LICENSE file
  with Matt Pocock's notice for the adapted templates.
- CI runs a Linux smoke test of `factory-up` with tmux, and shellcheck.

## 0.7.0 (2026-12-15)

- Releases: `scripts/release` tags `software-factory--v<version>`, publishes a GitHub Release from
  this changelog, and points the marketplace at the tag, so installs get the latest release rather
  than whatever is on `main`.
- CI checks every push: manifests parse, versions agree, scripts pass `bash -n`, and the changelog has
  an Unreleased section.

## 0.6.2 (2026-12-15)

- The CTO turns waits outside the code (a long job, a date, the CEO's manual step) into blocking
  issues, so the work check stops counting blocked work as buildable.
- `factory-up` sends each leader a first message, so they start working right away.
- In an empty project the CPO opens with the first grilling round; the CTO and CMO stay to one line.
- README: Mermaid diagrams and real examples.

## 0.6.0 (2026-12-15)

- One CTO that never stops: from its chat it starts `factory-run` build runs (one fresh session per
  batch) and `factory-watch` (a token-free background check that wakes it to tell the CEO things).
- The CEO never blocks the work: questions become `ceo-decision` issues, instructions become
  `ceo-directive` issues.

## 0.5.0 (2026-12-15)

- `factory-run`: the CTO building non-stop in fresh, non-interactive sessions while GitHub shows
  unblocked work.

## 0.4.0 (2026-12-15)

- The factory follows Matt Pocock's skills: the CPO grills every new idea, the CTO plans tracer-bullet
  PRs and reviews with `code-review`, engineers build test-first with `tdd`.
- `/factory-feedback` drafts a redacted feedback issue in the factory's issue form.
- Scripts moved from `bin/` to `scripts/`.

## 0.3.x (2026-12-14 to 2026-12-15)

- All agents default to Opus; Fable is opt-in per session. Leaders write to the CEO in four short
  parts (Needs you, Done, Why, Next), keep their context small, and hand off through a state file.
- Leaders write in their own worktrees; the main checkout stays on `main`.
- `factory-up` (leaders reachable from the phone through Remote Control) and `factory-usage`.

## 0.2.0 (2026-12-12)

- The leaders push back and propose, with evidence. The CPO brainstorms every new idea first; the CMO
  pushes for users and revenue.

## 0.1.0 (2026-12-12)

- CPO, CTO and CMO leading a designer and three engineers, coordinated through GitHub labels, and
  `/factory-init`.
