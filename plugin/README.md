# software-factory

A team of Claude Code agents that builds software with one human in charge: a CPO, a CTO and a CMO
leading a designer and three engineers, coordinated through GitHub issues. The way they work follows
[Matt Pocock's skills](https://github.com/mattpocock/skills): grilling before building, tracer-bullet
slices, test-first, two-axis code review.

- **Install:** `/plugin install software-factory --marketplace RubenSousaDinis/software-factory`
- **Start:** in a git repo with a GitHub remote, run `/factory-init`, then
  `claude --agent software-factory:cpo --effort high`.
- **Agents:** `cpo`, `cto`, `cmo` (main sessions you talk to); `designer`, `frontend-engineer`,
  `backend-engineer`, `ai-engineer` (subagents the leaders brief).
- **Skills:** `/factory-init` sets up the repo; `/factory-feedback` drafts an issue about the factory.
- **Needs:** the GitHub CLI (`gh`) signed in. Recommended: Matt Pocock's skills plugin.

The optional helper scripts (start the leaders with Remote Control, non-stop build runs, token usage)
live in the repository, outside this plugin folder. Full guide, examples and what the agents may do on
your machine: https://github.com/RubenSousaDinis/software-factory
