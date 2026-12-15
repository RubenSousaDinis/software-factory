# software-factory

A team of Claude Code agents that builds software with one human in charge. Three leaders, each its
own session, coordinate through GitHub issues; the people they lead do the work in PRs.

```
                      CEO (you)
          ┌──────────────┼──────────────┐
         CPO            CTO            CMO
  what to build first  how it's built   users & revenue
       │           ┌─────┼─────┐
    Designer   Frontend Backend  AI
               engineer engineer engineer
```

| Agent | Model | Job |
|---|---|---|
| `cpo` | Opus 5.5, high | Brainstorms every new idea with you before anything is built; PRDs, priorities; checks every merged feature the way a user would |
| `cto` | Opus 5.5, high | Technical plan, briefs, code review on evidence, merges; proposes cheaper and safer ways to build |
| `cmo` | Opus 5.5, medium | Pushes for users and revenue: first users, pricing, growth numbers, positioning, launch, drafts in your voice; never publishes |
| `designer` | Opus 5.5, medium | Research and HTML mocks for the CPO's PRDs |
| `frontend-engineer`, `backend-engineer`, `ai-engineer` | Opus 5.5, medium | One PR each, in its own worktree |

The three leaders are partners, not order-takers: they push back on requests and propose improvements
you didn't ask for, each backed by evidence (your data, sources with links, or reasoning labelled as
such) and a confidence. If you overrule them, they commit and log their dissent in
`docs/company/decisions.md`.

## Talk to the leaders from your phone

`bin/factory-up` opens each leader on your Mac in its own Terminal window with Remote Control on.
Then open the Claude app → Code (or claude.ai/code) and pick "<project> CPO", "CTO" or "CMO".

```bash
ln -s ~/path/to/software-factory/bin/factory-{up,usage} ~/.local/bin/   # once
cd ~/Code/my-project
factory-up                 # all three leaders
factory-up -m auto cto     # just the CTO, in auto permission mode
```

The Mac must stay on (the script keeps it awake with `caffeinate` while leaders run). Closing a window
stops that leader. The first run asks macOS to let your terminal control Terminal: allow it.

- Leaders ask for `/clear` after two finished units of work: send it, then `continue`, and they pick up
  from `docs/company/state/<role>.md` instead of a huge context.
- `factory-up -r cto` restarts a leader: needed after a plugin update (a running session keeps the old
  agent) or if it drops off Remote Control.
- `factory-up -M fable cto` runs one session on another model (agents default to Opus).
- `factory-usage` shows tokens by model, role and session for the current project.

Leaders write to you in four short parts: **Needs you** (numbered asks with a recommendation),
**Done** (what and why), **Why** (only for choices you could disagree with), **Next**. Commands and
logs stay in the PRs.

## Install

```bash
claude plugin marketplace add RubenSousaDinis/software-factory
claude plugin install software-factory@software-factory
```

## Use

In a repo, run `/factory-init`. It asks four questions (who merges, money, lessons, the one-liner),
writes `CLAUDE.md` with the company rules, the product, marketing and company docs, and creates the
GitHub labels. Then start a leader:

```bash
claude --agent software-factory:cpo   # define the product first
claude --agent software-factory:cto   # build it
claude --agent software-factory:cmo   # plan the launch
```

How it works, and why it's built this way: [docs/how-it-works.md](docs/how-it-works.md).
The first project built with it: [jobs-rag](https://github.com/RubenSousaDinis/jobs-rag).

## Requirements

Claude Code with access to the models above (or edit `model:` in `agents/*.md`), the GitHub CLI (`gh`)
signed in, and Playwright for web projects (the CPO's acceptance checks and the designer's screenshots).

## License

MIT.
