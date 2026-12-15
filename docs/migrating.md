# Moving an existing factory onto the plugin

For a repo that already runs a CTO and engineers from its own `.claude/agents/` files (like jobs-rag
before the plugin). Do it between PRs, never with an engineer mid-task. The CTO does it as one PR.

1. **Install** for the project: `claude plugin install software-factory@software-factory --scope project`
   (the marketplace must be added first: `claude plugin marketplace add RubenSousaDinis/software-factory`).
2. **Run `/factory-init`.** It never overwrites: it adds the factory sections to the existing
   `CLAUDE.md` and creates only the docs that are missing. Then merge by hand:
   - Keep every project-specific rule (budgets, data rules, lessons) in `CLAUDE.md`.
   - Remove what the plugin's agents now say (the generic review loop, the generic PR format), so
     there is one source for each rule.
   - Move or link the existing log and decisions into `docs/company/` (keep the history).
3. **Seed the new leaders' docs from what exists:**
   - `docs/product/vision.md` and one PRD per open feature, from the spec. Until then the CPO owns the
     product sections of the spec.
   - `docs/marketing/positioning.md` from the spec's goals and the numbers in the log.
4. **Open issues** for the work already planned, labelled `feature` + `ready-for-build` (or
   `in-progress` for what's in flight), so the hand-off labels start from the truth.
5. **Delete `.claude/agents/`** copies of agents the plugin provides. Leaders start as
   `claude --agent software-factory:cto` (and `cpo`, `cmo`). Design work moves to the CPO; an
   in-flight design round finishes under the CTO first.
6. **Add the shared-checkout rule** to `CLAUDE.md`'s hard rules if `/factory-init` merged around it:
   "The main checkout stays on `main`: never switch its branch. Every change, a leader's included, is
   made in a worktree under `.claude/worktrees/`."
7. **Log the switch** in the factory log, with what changed in the rules.
