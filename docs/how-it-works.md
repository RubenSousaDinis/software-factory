# How the software factory works

## Three leaders, three sessions

In Claude Code only the main session can start other agents. A leader who runs a team must therefore
be its own session: the CPO leads the designer, the CTO leads the engineers. The CMO is a session too,
so the CEO can talk to it directly. The leaders never call each other; they hand work over through
GitHub issues and the docs in the repo, which are durable, visible, and survive a session ending.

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

- **Judgment on the strongest model, execution on a faster one.** Planning, reviewing, product and
  design are open-ended (Fable, high effort). Implementing a written brief with acceptance criteria is
  well-scoped (Opus, medium). The CMO writes on Opus at high effort to keep Fable usage for the roles
  that review others' work.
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

Built while shipping [jobs-rag](https://github.com/RubenSousaDinis/jobs-rag). Its factory log is the
record of what worked and what didn't. The CPO and CMO were added after the first eight PRs, once it was
clear the CTO was making product calls and nobody owned the launch.
