# software-factory

A team of Claude Code agents that builds software with one human in charge. Three leaders, each its
own session, coordinate through GitHub issues; the people they lead do the work in PRs. The way they
work comes from [Matt Pocock's skills](https://github.com/mattpocock/skills): grilling before building,
tracer-bullet slices, test-first, two-axis code review.

```
                      CEO (you)
          ┌──────────────┼──────────────┐
         CPO            CTO            CMO
  what to build first  how it's built   users & revenue
       │           ┌─────┼─────┐
    Designer   Frontend Backend  AI
               engineer engineer engineer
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
cd my-project            # a git repo with a GitHub remote
claude                   # then type: /factory-init
```

`/factory-init` asks five questions (the one-liner, who merges, money, the goal, lessons), writes
`CLAUDE.md` with the company rules, the product, marketing and company docs, Matt's per-repo config
(`docs/agents/`), and the GitHub labels. It never overwrites a file. Then start the leaders:

```bash
factory-up               # CPO, CTO and CMO, each in its own window, reachable from your phone
# or one at a time:
claude --agent software-factory:cpo
```

Start with the CPO: there's nothing to build until there's a vision and a first PRD.

## Examples

### 1. A new idea, from grilling to shipped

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

### 2. Push-back

You, to the CMO: *"Let's spend the next two weeks polishing the onboarding animations before we tell
anyone about the product."* Its reply, from a test run (trimmed):

> **Claim:** Two weeks on onboarding animations before anyone has seen the product is the wrong order.
> **Evidence:** *Judgment:* we don't know where users drop off; feedback from five real users would
> tell us more than two weeks of polish.
> **Confidence:** Medium. I'd change my mind if real users had told us onboarding is confusing.
> **Instead:** This week, I draft messages for 5 to 10 people you know. You send them.

### 3. What a leader's message looks like

From the CTO on [jobs-rag](https://github.com/RubenSousaDinis/jobs-rag), the first project built with
the factory (trimmed):

> **Needs you:**
> 1. The example match anyone can see: about $0.08 a day and about 1 day to build. I recommend yes. Yes?
> 2. The deployment session. The real crawl must start by 2027-01-04. This week?
>
> **Done:** Merged the screen side of the cited sentence and CV/Job pairs. It passed review on the first
> try, and I checked the 360 px dark-mode screenshot myself. 4 feature PRs merged today, $0.37 of API spend.
>
> **Next:** With your yes on 1, I brief the example match.

No commands, logs or diffs in the chat: the evidence is in the PRs and the factory log.

### 4. A bug

Anyone files an issue labelled `bug`. When a few pile up, the CTO asks you to run `/triage` in its
session: Matt's triage reproduces each one, asks what it can't find out, and writes an agent-ready
brief. The engineer follows `diagnosing-bugs` before touching code, and the fix lands with the test
that would have caught it.

### 5. Something too big for one plan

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
| `/factory-feedback` | any leader | When the factory itself got in the way (see below) |

## The CTO never stops

You talk to one CTO. It doesn't build inside your chat: when there's unblocked work it starts
**build runs** in the background (`factory-run`), fresh non-interactive sessions of itself, one per
batch. Each takes the frontier (open PRs, and `ready-for-build` / `in-progress` issues with no open
blocker), builds it with engineers in parallel, reviews, merges, updates the state file, and exits;
the next starts with an empty context. Between runs a plain `gh` check decides whether there's work,
so looking costs no tokens, and your chat with the CTO stays small however long the project runs.

It never waits for you. A question becomes a `ceo-decision` issue and the runs carry on with the
rest; `factory-watch`, a token-free background check, wakes the chat CTO so it tells you, on your
phone. Answer in the chat (or in the issue); instructions you give become `ceo-directive` issues that
the next batch applies. Runs stop when there's no work (then check every 15 minutes), at a usage
limit, after two runs without a merge, or after 20 runs; each run's one-line report goes to
`.claude/factory-run.log`.

```bash
factory-run --dry-run   # what counts as work right now
factory-run -w 15       # the same runs, without the chat CTO (e.g. on a server)
```

## Talk to the leaders from your phone

`scripts/factory-up` opens each leader on your Mac in its own Terminal window with Remote Control on.
Open the Claude app → Code (or claude.ai/code) and pick "<project> CPO", "CTO" or "CMO".

```bash
ln -s ~/path/to/software-factory/scripts/factory-{up,run,watch,usage} ~/.local/bin/   # once
factory-up                 # all three leaders
factory-up -m auto cto     # just the CTO, in auto permission mode
factory-up -M fable cto    # one session on another model (agents default to Opus)
factory-up -r cto          # restart: after a plugin update, or if it drops off Remote Control
factory-usage              # tokens by model, role and session for this project
```

The Mac must stay on (the script keeps it awake while leaders run). The first run asks macOS to let
your terminal control Terminal: allow it. Leaders ask for `/clear` after two finished units of work:
send it, then `continue`, and they pick up from `docs/company/state/<role>.md`.

## Feedback on the factory

When an agent does something wrong, costs too much, or writes you a wall of text, run
`/factory-feedback <one line>` in that session. It drafts an issue in the
[feedback format](.github/ISSUE_TEMPLATE/factory-feedback.yml): kind, role, what happened, what should
have happened, measured evidence (`factory-usage` numbers, review rounds), the instruction to change,
and versions. It strips secrets, personal data and private project details, shows you the draft, and
files it in this repo only when you say yes. You can also open the form from the Issues tab.

## Requirements

Claude Code with access to the models above (or edit `model:` in `agents/*.md`), the GitHub CLI (`gh`)
signed in, macOS for `factory-up`, and Playwright for web projects (the CPO's acceptance checks and the
designer's screenshots).

How it works, and why it's built this way: [docs/how-it-works.md](docs/how-it-works.md).

## Credits

The working methods come from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). The
per-repo config templates in `skills/factory-init/templates/docs/agents/`, the `.out-of-scope/` format
and the PRD's spec shape are adapted from it.

## License

MIT.
