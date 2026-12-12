# software-factory

A team of Claude Code agents that builds software with one human in charge. Three leaders, each its
own session, coordinate through GitHub issues; the people they lead do the work in PRs.

```
                      CEO (you)
          ┌──────────────┼──────────────┐
         CPO            CTO            CMO
   what & is it good   how it's built   who hears about it
       │           ┌─────┼─────┐
    Designer   Frontend Backend  AI
               engineer engineer engineer
```

| Agent | Model | Job |
|---|---|---|
| `cpo` | Fable, high | Users, PRDs with acceptance criteria, priorities; checks every merged feature the way a user would |
| `cto` | Fable, high | Technical plan, briefs, code review on evidence, merges |
| `cmo` | Opus 5.5, high | Positioning, README and landing copy, launch plan, drafts in your voice; never publishes |
| `designer` | Fable, high | Research and HTML mocks for the CPO's PRDs |
| `frontend-engineer`, `backend-engineer`, `ai-engineer` | Opus 5.5, medium | One PR each, in its own worktree |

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
