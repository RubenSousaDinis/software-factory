# How the software factory works

## Three leaders, three sessions

In Claude Code only the main session can start other agents. A leader who runs a team must therefore
be its own session: the CPO leads the designer, the CTO leads the engineers. The CMO is a session too,
so the CEO can talk to it directly. The leaders never call each other; they hand work over through
GitHub issues and the docs in the repo, which are durable, visible, and survive a session ending.

## Partners, not order-takers

A team that does whatever the CEO says is only as good as the CEO's first idea. So each leader is told
to check every request in its lane, to propose at least one improvement per session, and to back both
with evidence in a fixed shape: claim, evidence marked *measured* / *observed* / *judgment*, confidence
and what would change its mind, and the cost of being wrong both ways. Inventing numbers or users is
forbidden, and "no evidence yet, here's the cheapest way to get it" is an acceptable answer.

Pushback happens once. If the CEO decides otherwise, the leader commits and writes its dissent in the
decision log, and only reopens it with new evidence. That keeps disagreement useful without stalling.

- **The CPO** opens every new idea with a brainstorm before any PRD: the problem, evidence it's real,
  3–5 options (including ones that test the idea without building it), one digest with the same
  skeleton per option, and a recommendation for what to build first. It's saved in
  `docs/product/ideas/`.
- **The CTO** prices risk and cost, and offers a cheaper version that tests the same assumption when a
  PRD is expensive.
- **The CMO** pushes for users and revenue from day one: who would pay and what they pay today, a
  first-10-users list for the CEO to contact, a pricing proposal, and a funnel in
  `docs/marketing/growth.md` with weekly targets. If the goal isn't revenue, it pushes the goal's
  number just as hard.

All three rank work against **the goal** in `CLAUDE.md`, which `/factory-init` asks for.

## Built on Matt Pocock's skills

The factory owns the roles, the hand-offs, the evidence bar and the push-back. How each role does its
work comes from [mattpocock/skills](https://github.com/mattpocock/skills), taken by concept rather than
by flow:

- **Grilling first** (`grilling`). Every new idea starts with rounds of questions, each with a
  recommended answer, until nothing is silently assumed. It's the cheapest moment to change direction.
- **Tracer-bullet slices with blocking edges** (from `to-tickets`). PRs cut through every layer, fit
  one fresh context, and run in parallel along GitHub's "blocked by" links.
- **Test seams and test-first** (`tdd`, and `to-spec`'s seams). The PRD names where a feature is
  tested; engineers have `tdd` preloaded.
- **Two-axis review** (`code-review`). Standards and spec are checked by two fresh subagents, so the
  CTO reads two reports instead of the diff: better review, smaller context.
- **Merge danger** (`pr`). One-way or two-way door, and blast radius, on every PR.
- **A glossary, ADRs and an out-of-scope record** (`domain-modeling`, `triage`). Agents use one
  vocabulary, and rejected ideas stay rejected until there's new evidence.
- **Research and wizards** (`research`, `wizard`). Evidence comes from primary sources in a cited note;
  steps only the CEO can do come as a guided script.

Two constraints shaped this. Many of Matt's skills are human-gated (`disable-model-invocation`):
agents can't start them, by design. So the factory doesn't run his end-to-end flow
(`to-spec` → `to-tickets` → `implement-spec`); leaders ask the CEO to run the gated ones that earn it
(`/retro`, `/triage`, `/wayfinder`) at the right moment. And a plugin can't depend on a plugin in
another marketplace without failing to load when it's missing, so his plugin is a documented
prerequisite that `/factory-init` and `factory-up` check for, and every agent has a fallback.

## One CTO, many short build runs

A long session is the expensive way to keep going: every turn re-reads everything before it. So the
CTO you chat with doesn't build in that chat. When the CEO asks (running `factory-up` does), it starts `factory-run`, which runs fresh,
non-interactive sessions of the same CTO, one per batch of unblocked work, with a plain `gh` check
between them. The chat stays small; each run starts empty. A question blocks only its own step: questions
become `ceo-decision` issues, instructions become `ceo-directive` issues, and a token-free watcher
(`factory-watch`) wakes the chat CTO to tell the CEO when there's something to say.

## The hand-off

```
CPO: PRD + issue ── ready-for-build ──▶ CTO: plan, brief, review, merge
         ▲                                         │
         └──── back with the failed criterion ◀── needs-acceptance
                                                   │ CPO walks the flow as a user would
                                                shipped ──▶ CMO: changelog, drafts
```

Two bars, on purpose. The CTO merges on evidence that the code works: commands and their output, a
real run, tests that fail when the code is broken on purpose. The CPO accepts on evidence that a user
can do the job: the PRD's flow walked through the real interface (a browser at phone and desktop widths
for a web app, the terminal for a CLI, real requests for an API). Code can pass the first
and fail the second.

## Choices, and why

- **Opus everywhere, effort where judgment is.** The CTO and CPO run at high effort; the CMO,
  designer and engineers at medium. Fable is opt-in per session (`factory-up -M fable cto`) for a hard
  plan or review. The first project ran its leaders and designer on Fable and used the whole weekly
  Fable allowance in two days: 55% in one long CTO session, 41% in the designer.
- **Tokens are mostly context, not output.** Every turn re-reads the conversation: on the first
  project, ~1.1B tokens of context against ~7M of output. So leaders delegate reading, read narrowly,
  never fork, and clear and continue from a short state file (`docs/company/state/<role>.md`) after two finished
  units of work. Briefs name the files to start from and cap the work at ~150 tool calls.
  `factory-usage` shows where a project's tokens went.
- **Short chats.** Leaders write to the CEO in four parts (Needs you, Done, Why, Next), with no
  commands, logs or narration: the evidence is in the PRs and the factory log.
- **Evidence over trust.** Agents write confident summaries whether or not the code works. Nothing
  merges on a claim.
- **Budgets in every brief.** API spend, committed file size and external requests. An unbounded brief
  is how a repo gains 16 MB of screenshots.
- **Real runs, not just tests.** Tests on fakes pass while the first real run fails (a different
  database client, a date type). Anything touching a database, network or file format brings a real run.
- **Break it to test the tests.** For risky code the CTO removes a guard and checks that a test fails.
- **One task, one agent, one worktree, one PR.** Small PRs are reviewable; parallel agents on the same
  files are not. Worktrees are removed after merge.
- **The log is the memory.** Every PR, rejection, escalation and dollar goes in
  `docs/company/factory-log.md`. When a brief caused a problem, the log says so, and the next brief is
  better.
- **Humans keep what's public and what costs money.** Agents never publish, post, create accounts or
  upgrade plans. They escalate with a recommendation.

## Where this came from

Built while shipping jobs-rag, a job-search app. Its factory log is the
record of what worked and what didn't. The CPO and CMO were added after the first eight PRs, once it was
clear the CTO was making product calls and nobody owned the launch.
