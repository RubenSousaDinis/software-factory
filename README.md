# software-factory

A team of Claude Code agents that builds software with one human in charge. Three leaders, each its
own session, coordinate through GitHub issues; the people they lead do the work in PRs. The way they
work comes from [Matt Pocock's skills](https://github.com/mattpocock/skills): grilling before building,
tracer-bullet slices, test-first, two-axis code review. Runs on macOS and Linux.

```mermaid
flowchart TD
    CEO(["You, the CEO<br/>decide and unblock"])
    CPO["CPO<br/>what to build first"]
    CTO["CTO<br/>how it's built"]
    CMO["CMO<br/>users and revenue"]
    D["Designer"]
    FE["Frontend engineer"]
    BE["Backend engineer"]
    AI["AI engineer"]
    CEO --- CPO & CTO & CMO
    CPO --> D
    CTO --> FE & BE & AI
```

| Agent | Model | Job | Skills it uses |
|---|---|---|---|
| `cpo` | Opus 5.5, high | Grills every new idea with you, finds evidence, recommends what to build first; PRDs, priorities; checks every merged feature as a user would | `grilling`, `research`, `domain-modeling` |
| `cto` | Opus 5.5, high | Plans tracer-bullet PRs, briefs engineers, reviews on evidence, merges; proposes cheaper and safer ways to build | `code-review`, `codebase-design`, `wizard`, `research` |
| `cmo` | Opus 5.5, medium | Pushes for users and revenue: first users, pricing, growth numbers, positioning, launch, drafts in your voice; never publishes | `research`, `grilling` |
| `designer` | Opus 5.5, medium | Research and throwaway UI prototypes for the CPO's PRDs | `prototype`, `research` |
| `frontend-engineer`, `backend-engineer`, `ai-engineer` | Opus 5.5, medium | One PR each, test-first, in its own worktree | `tdd`, `pr`, `diagnosing-bugs` |

The leaders are partners, not order-takers: they push back and propose improvements you didn't ask
for, each backed by evidence marked *measured*, *observed* (with links) or *judgment*, and a
confidence. Overrule them and they commit, logging their dissent in `docs/company/decisions.md`.

## How a feature moves

Leaders hand work to each other through GitHub labels, so the state of the company is always visible
on the issues page.

```mermaid
flowchart TD
    idea(["Your idea"]) --> grill["CPO grills you<br/>and researches"]
    grill --> prd["PRD + issue<br/>ready-for-build"]
    prd --> plan["CTO plans<br/>tracer-bullet PRs"]
    plan --> build["Engineers build<br/>test-first, in parallel"]
    build --> review{"CTO review<br/>standards + spec<br/>+ real run"}
    review -- "missing evidence" --> build
    review -- merged --> accept{"CPO walks the flow<br/>as a user"}
    accept -- fails --> prd
    accept -- passes --> shipped(["shipped"])
    shipped --> cmo["CMO: changelog,<br/>who to tell"]
```

## Install

```bash
# Matt Pocock's skills, which the agents follow
claude plugin marketplace add mattpocock/skills
claude plugin install mattpocock-skills@mattpocock

# the factory
claude plugin marketplace add RubenSousaDinis/software-factory
claude plugin install software-factory@software-factory
```

Install both with `--scope project` inside a repo if you'd rather not have them everywhere. Without
Matt's skills the agents still work from their own instructions, and `factory-up` warns you.

## Start a project

```bash
factory-new my-project   # git repo, private GitHub repo, both plugins, then /factory-init
```

Or by hand, in a git repo with a GitHub remote: run `claude`, then type `/factory-init`.

`/factory-init` asks five questions (the one-liner, your grant: which pushes and merges the agents may do on their
own, money, the goal, lessons), writes
`CLAUDE.md` with the company rules, the product, marketing and company docs, Matt's per-repo config
(`docs/agents/`), and the GitHub labels. It never overwrites a file. Then start the leaders:

```bash
factory-up               # CPO, CTO and CMO, each in its own window (tmux on Linux), reachable from your phone
# or one at a time (factory-up sets the effort for you):
claude --agent software-factory:cpo --effort high
```

Start with the CPO: there's nothing to build until there's a vision and a first PRD.

## Examples

Quotes marked *real* are trimmed from actual sessions; the rest are illustrative.

### 1. Day one: an empty project

`factory-up` sends each leader a first message. In a project with no vision yet, the CPO doesn't
report status, it starts grilling. *Real*, on a test repo whose only description was "a tiny
command-line pomodoro timer in TypeScript":

> New project: before anything gets built, let's pin down the idea.
>
> - **Who it's for:** developers who live in the terminal and don't want a GUI app or a browser tab for focus timing. Yes?
> - **Their problem, in their words:** "I want to start a focus block without leaving my terminal, and know when it's over." Yes?
> - **How they cope today:** phone timers, GUI apps, or `sleep 1500 && say done`. I'll check this in the evidence step. Yes?
> - **Success:** you use it for 5 focus sessions a week for 2 weeks. Yes?
> - **Smallest version:** `pomodoro start` runs 25 minutes, shows a countdown, then rings. Yes?
> - …two more: why now, and what's out.
>
> Answer what you can; anything you skip, I'll take my recommendation.

The CTO and CMO stay to one line each until there's a PRD to build or a user to sell to.

### 2. A new idea, from grilling to shipped

You, to the CPO:

> I want a tool that turns my meeting recordings into action items in Linear.

The CPO grills before anything else (`grilling`): questions in rounds, each with its recommended
answer; facts it can look up, it looks up instead of asking. *Illustrative:*

> ❓ **Q1 – Whose meetings?** Yours only, or your team's? Team means permissions and a sign-in from day one.
> ➡️ Yours only for the first version.
>
> ❓ **Q2 – Where do recordings come from?** Zoom cloud recordings cover most people and have an API.
> ➡️ Zoom first; a file upload as the fallback.

Then it researches (`research`, a cited note in `docs/research/`), lays out 3–5 options in one digest
(including "don't build: do it by hand for five meetings"), recommends one, and once you pick, writes
the PRD: user stories, acceptance criteria, states, test seams, out of scope. Options you reject go to
`.out-of-scope/` so nobody re-proposes them.

The CTO turns the PRD into tracer-bullet PRs with "blocked by" links and briefs an engineer per PR
with the test seam; the engineer builds it test-first with `tdd`. The CTO reviews each PR with
`code-review` (standards and spec, in two fresh subagents), checks the real run, and merges. The CPO
walks the flow in the real interface and labels it `shipped`. The CMO writes the changelog line and
asks who to show it to.

### 3. Push-back

You, to the CMO: *"Let's spend the next two weeks polishing the onboarding animations before we tell
anyone about the product."* *Real*, from a test run:

> **Claim:** Two weeks on onboarding animations before anyone has seen the product is the wrong order.
> **Evidence:** *Judgment:* we don't know where users drop off; feedback from five real users would
> tell us more than two weeks of polish.
> **Confidence:** Medium. I'd change my mind if real users had told us onboarding is confusing.
> **Instead:** This week, I draft messages for 5 to 10 people you know. You send them.

### 4. What a leader's message looks like

*Real*, from the CTO on jobs-rag, the first project built with the factory:

> **Needs you:**
> 1. The example match anyone can see: about $0.08 a day and about 1 day to build. I recommend yes. Yes?
> 2. The deployment session. The real crawl must start by 2027-01-04. This week?
>
> **Done:** Merged the screen side of the cited sentence and CV/Job pairs. It passed review on the first
> try, and I checked the 360 px dark-mode screenshot myself. 4 feature PRs merged today, $0.37 of API spend.
>
> **Next:** With your yes on 1, I brief the example match.

No commands, logs or diffs in the chat: the evidence is in the PRs and the factory log.

### 5. The CTO refuses to waste tokens

*Real*, from the same project, after a restart with four issues open:

> I won't restart the automated build runs. **Claim:** they'd burn tokens with nothing to show.
> **Evidence:** the 4 open issues all wait on the embedding run (about 5 days left) or on your labels
> (*measured*: the issue bodies and the build log). **Confidence:** high. A new issue ready to build
> would change my mind. OK?

Since then, a wait like that becomes its own blocking issue, so the work check agrees with the CTO.

### 6. A bug

Anyone files an issue labelled `bug`. When a few pile up, the CTO asks you to run `/triage` in its
session: Matt's triage reproduces each one, asks what it can't find out, and writes an agent-ready
brief. The engineer follows `diagnosing-bugs` before touching code, and the fix lands with the test
that would have caught it.

### 7. Something too big for one plan

"Add payments" has too many unknowns for a PRD. The CPO or CTO asks you to run `/wayfinder`: it opens
a map issue of decision tickets (research, prototype, grilling, task) that you resolve one at a time
until the way is clear. Then the CPO writes the PRD.

## Commands you type

Some of Matt's skills are deliberately human-gated: agents can't start them, so the leaders ask you to,
in "Needs you", at the right moment.

| Command | Where | When |
|---|---|---|
| `/factory-init` | any session in the repo | Once, to set up a project |
| `/retro` | CTO | After each milestone: turns the session and factory log into fixes to the agents' environment |
| `/triage` | CTO or CPO | When bugs or requests pile up |
| `/wayfinder` | CPO or CTO | An effort too big and foggy for one plan |
| `/improve-codebase-architecture` | CTO | Every few milestones |
| `/to-questionnaire` | any leader | When the answer sits with a user or an expert |
| `/factory-status` | any leader | What's running in all your projects, what waits for you, and whether you can restart the machine |
| `/factory-feedback` | any leader | When the factory itself got in the way (see below) |

## The CTO keeps building

You talk to one CTO. It doesn't build inside your chat: when you ask it to (`factory-up` asks for you;
`-n` doesn't), it starts **build runs** in the background (`factory-run`), fresh non-interactive sessions of itself, one per
batch. Each takes the frontier (open PRs, and `ready-for-build` / `in-progress` issues with no open
blocker), builds it with engineers in parallel, reviews, merges what your grant allows, updates the state file,
and exits;
the next starts with an empty context. Between runs a plain `gh` check decides whether there's work,
so looking costs no tokens, and your chat with the CTO stays small however long the project runs.

A question, or a push or merge your grant doesn't cover, becomes a `ceo-decision` issue; that step
waits for your answer and the runs carry on with the rest; `factory-watch`, a token-free background check, wakes the chat CTO so it tells you, on your
phone. Answer in the chat (or in the issue); instructions you give become `ceo-directive` issues that
the next batch applies. Runs stop when there's no work (then check every 15 minutes), at a usage
limit, after two runs without a merge, or after 20 runs; each run's one-line report goes to
`.claude/factory-run.log`.

If you start the CTO by hand instead of with `factory-up`, ask it to start the runs and paste these:

```text
Runs are already going if .claude/factory-run.lock holds the pid of a live factory-run
(check: ps -p <pid> -o command= | grep -q factory-run).
Start runs, detached: nohup factory-run -w 15 >/dev/null 2>&1 &   (work exists if factory-run --dry-run reports any)
Watch: run factory-watch as a background Bash task with timeout 7200000; start it again after each wake.
If I ask what's running or whether I can restart the machine: run factory-status and answer from it.
Stop runs only if I agree: factory-run --stop-after-cycle lets the current cycle finish its work;
only if I can't wait, kill the pid in the lock file.
```

```mermaid
sequenceDiagram
    actor You
    participant CTO as CTO (your chat)
    participant W as factory-watch
    participant R as Build runs
    participant GH as GitHub
    You->>CTO: start the build runs (factory-up asks for you)
    CTO->>R: start (detached) when there's unblocked work
    CTO->>W: wait in the background (no tokens)
    loop one fresh session per batch
        R->>GH: take unblocked issues and open PRs
        R->>R: brief engineers, review, merge
        R->>GH: questions become ceo-decision issues
    end
    W-->>CTO: wake on a question, a finished batch, or a stop
    CTO->>You: one short message
    You->>CTO: answer or instruction, any time
    CTO->>GH: comment on the ceo-decision, or open a ceo-directive
```

```bash
factory-run --dry-run   # what counts as work right now
factory-run -w 15       # the same runs, without the chat CTO (e.g. on a server)
factory-run --stop-after-cycle   # let the current cycle finish, then stop
factory-status          # every project on this machine: what's running, what waits for you, safe to restart?
```

`factory-status` lists the projects that `factory-up` or `factory-run` has started, and
`factory-status path/to/project` adds one. From your phone, type `/factory-status` in any
leader's chat, or ask "what's running?".

## Talk to the leaders from your phone

`scripts/factory-up` starts each leader with Remote Control on, where you ran it: in iTerm it splits
your tab into three panes (the CPO takes your pane, the CTO opens on the right, the CMO below it); in
Terminal it opens a tab each (Accessibility access once); on Linux, a tmux window each. From an editor's
terminal it opens Terminal windows. `-t iterm|iterm-project|iterm-tabs|terminal|windows|tmux` picks explicitly;
`iterm-project` keeps one iTerm tab per project, a pane per leader, and a restart reuses the same panes.
Open the Claude app → Code (or claude.ai/code) and pick "<project> CPO", "CTO" or "CMO".

```bash
ln -s ~/path/to/software-factory/scripts/factory-{new,up,run,watch,usage,status} ~/.local/bin/   # once
factory-up                 # all three leaders
factory-up -m auto cto     # just the CTO, in auto permission mode
factory-up -M fable cto    # one session on another model (agents default to Opus)
factory-up -r cto          # restart: after a plugin update, or if it drops off Remote Control
tmux attach -t factory-my-project   # Linux: watch them; Ctrl-b d leaves them running
factory-usage              # tokens by model, role and session for this project
```

The machine must stay on. `factory-up` and `factory-run` keep it awake with `caffeinate` on macOS and
`systemd-inhibit` on Linux where it's allowed. A small Linux server running tmux is a good home for a
factory: it runs while your laptop is shut, and you talk to it from your phone. On a Mac, the first
run asks to let your terminal control Terminal: allow it. Leaders ask for `/clear` after two finished
units of work: send it, then `continue`, and they pick up from `docs/company/state/<role>.md`.

## What it does on your machine

Read this before you start it on a repo you care about.

- **Build runs are unattended.** `factory-run` starts `claude -p --permission-mode auto` sessions back
  to back. Claude Code's auto mode still blocks risky actions, but nobody approves each command.
- **They write to your GitHub repo** with your `gh` login: branches, PRs, issues, labels, and merges
  only as far as the grant you chose in `/factory-init` (its "What the CEO allows" section in
  `CLAUDE.md`); anything else waits for your yes. Build runs start only when you ask. Use a repo you're happy for agents to push to, and
  protect `main` if you want a human on 🔴 PRs.
- **They never publish.** The rules in `CLAUDE.md` forbid posting, emailing, creating accounts, changing
  repo visibility and reading secrets; the CMO only drafts. These are instructions, not a sandbox, so
  keep production keys out of the machine's environment.
- **They spend your Claude usage.** Runs stop at a usage limit, after two batches with nothing merged,
  or after 20 cycles. `factory-usage` shows where the tokens went.
- **Nothing is sent anywhere else.** `factory-usage` and `factory-status` read local transcripts only; `/factory-feedback`
  files an issue here only after you say yes to the draft.

## Data it reads, stores and sends

- **Stored in your repo:** product, marketing and company docs, including the CMO's list of people
  to contact (`docs/marketing/first-users.md`: names, and links or emails you give it) and drafts
  addressed to them. The factory has no server. The one thing kept outside your repo is a list of project
  folders on your own machine, for `factory-status` (`~/.local/state/software-factory/projects`).
- **Sent to GitHub** with your `gh` login: issues, PRs, comments and labels in your project's repo.
- **Sent to websites:** research fetches public pages and runs web searches.
- **Sent to this repo:** `/factory-feedback` files an issue here only after you approve the draft, with
  secrets and personal details removed.

Privacy: [PRIVACY.md](https://github.com/RubenSousaDinis/software-factory/blob/main/PRIVACY.md).

## Feedback on the factory

When an agent does something wrong, costs too much, or writes you a wall of text, run
`/factory-feedback <one line>` in that session. It drafts an issue in the
[feedback format](.github/ISSUE_TEMPLATE/factory-feedback.yml): kind, role, what happened, what should
have happened, measured evidence (`factory-usage` numbers, review rounds), the instruction to change,
and versions. It strips secrets, personal data and private project details, shows you the draft, and
files it in this repo only when you say yes. You can also open the form from the Issues tab.

## Updates and releases

Installs follow releases, not `main`: the marketplace points at the latest
[release](https://github.com/RubenSousaDinis/software-factory/releases) tag. To update:

```bash
claude plugin marketplace update software-factory
claude plugin update software-factory@software-factory   # then restart the leaders: factory-up -r
```

What changed in each version is in [CHANGELOG.md](CHANGELOG.md). Maintainers release with
`scripts/release <version>`.

## Requirements

Claude Code with access to the models above (or edit `model:` in `plugin/agents/*.md`), the GitHub CLI (`gh`)
signed in, macOS or Linux (tmux on Linux for `factory-up`; Windows untested, WSL may work), `jq`, and Playwright for web projects (the CPO's acceptance checks and the
designer's screenshots).

How it works, and why it's built this way: [docs/how-it-works.md](docs/how-it-works.md).

## Credits

The working methods come from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). The
per-repo config templates in `plugin/skills/factory-init/templates/docs/agents/`, the `.out-of-scope/` format
and the PRD's spec shape are adapted from it.

## License

MIT.
