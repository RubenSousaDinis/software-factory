---
name: factory-init
description: Set up the software factory (CPO, CTO and CMO agents leading a designer and three engineers) in the current repository. Use when the user says "set up the factory", "factory init", "add the agent team to this repo", or starts a new project with the software-factory plugin.
---

# factory-init

Sets up this repository for the software factory: the company rules every agent reads (`CLAUDE.md`),
the product, marketing and company docs, the technical plan, and the GitHub labels the leaders use to
hand work to each other. The agents themselves come from the plugin; nothing is copied unless the
plugin can't be loaded as `--agent` (step 6).

The templates are in `templates/` next to this file.

## 1. Look before writing

- Confirm this is a git repository, and run `gh auth status` and `gh repo view --json nameWithOwner`.
  Without a GitHub remote, labels are skipped and the user is told.
- List what already exists: `CLAUDE.md`, `docs/plan.md`, `docs/product/`, `docs/company/`,
  `docs/marketing/`, `.claude/agents/`. **Never overwrite.** For an existing `CLAUDE.md`, add the
  factory sections under a `## Software factory` heading and keep everything already there. For other
  existing files, leave them and say so.
- A project set up by an older version (factory sections in `CLAUDE.md`, but no "What the CEO allows"
  section): ask only question 2, add that section, and change nothing else.
- Read the README, the dependency manifests and any spec to pre-fill the answers below.
- Check Matt Pocock's skills are installed: `claude plugin list` shows `mattpocock-skills@mattpocock`
  enabled. If not, tell the user to run `claude plugin marketplace add mattpocock/skills` and
  `claude plugin install mattpocock-skills@mattpocock --scope project`, and continue: the agents fall
  back to their own instructions until it's there.

## 2. Ask (one AskUserQuestion round, at most 4 questions per round; offer recommended defaults)

1. **Project name and one line** on what it is (pre-filled from the README if there is one).
2. **Your grant.** Which pushes and merges the agents may do on their own. It's the CEO's decision;
   the agents ask for a yes on anything it doesn't cover. Options, no default:
   - "Nothing: ask me before every push and every merge."
   - "Agents may push their own branches and open PRs; I approve every merge."
   - "Agents may push their own branches and open PRs; the CTO may merge 🟢/🟡 PRs when the evidence
     proves they work; I approve 🔴."
   - "Agents may push their own branches and open PRs; the CTO may merge any PR when the evidence
     proves it works."
3. **Money.** Recommended: "Free tiers only; paid APIs only from included credits, with a monthly cap
   of $__." Alternative: a monthly budget per leader.
4. **The goal.** What success means for this product, so the leaders can rank work and push back.
   Options: "Revenue: first paying user by <date>", "Users: N weekly active users by <date>",
   "Portfolio / learning: shipped and public by <date>". Recommended: ask for a date and one number.
5. **Lessons.** Does each PR carry a lesson for a public learning resource (`docs/lessons/NN-topic.md`)?
   Default: no.

Infer the stack from the repo; ask only if there's nothing to infer from. Anything the user doesn't
answer gets the recommended default, and the summary at the end says so, except question 2: with no
answer, the grant is "Nothing: ask me before every push and every merge."

## 3. Write the files

Copy every file under `templates/` into the repo at the same relative path, except `claude-md.md`, which becomes `CLAUDE.md`. Then fill `CLAUDE.md`:

| Placeholder | Fill with |
|---|---|
| `{{PROJECT_NAME}}`, `{{ONE_LINE}}` | answer 1 |
| `{{CEO_NAME}}` | the user's first name from `git config user.name` |
| `{{GRANT}}` | answer 2, word for word |
| `{{GRANT_DATE}}` | today's date |
| `{{GOAL}}` | answer 4, as one sentence with the number and the date |
| `{{CEO_RESERVED}}` | "spending above the caps, accounts, anything public (posts, repo visibility, launches)" plus every push or merge answer 2 doesn't grant |
| `{{MONEY_RULES}}` | answer 3 as bullets |
| `{{STACK}}` | language, framework, package manager, test runner, linter, database, hosting, from the repo; "not decided yet: the CTO proposes it in `docs/plan.md`" if empty |
| `{{ACCEPTANCE_SURFACE}}` | how a user meets the product, inferred from the repo: "a browser at 360 and 1280 px" for a web app, "the terminal" for a CLI, "real HTTP requests" for an API, or a combination |
| `{{PROJECT_RULES}}` | project-specific hard rules the user mentioned (as `- ` bullets), else delete the line |
| `{{LESSON_SECTION}}` | if lessons (answer 5): `6. **📚 Lesson**: the concept, what was built, what was measured (including what lost), pitfalls, an exercise. It also lands as docs/lessons/NN-topic.md.`; else delete the line |

No placeholder may survive: `grep -n '{{' CLAUDE.md` must print nothing.

The templates include Matt Pocock's per-repo config (`docs/agents/issue-tracker.md`,
`triage-labels.md`, `domain.md`) and `.out-of-scope/README.md`; if `/setup-matt-pocock-skills` already
wrote `docs/agents/`, keep those files and only add a missing `triage-labels.md`. Don't create
`GLOSSARY.md` or `docs/adr/`: the skills create them when the first term or decision is settled.

Add `.claude/worktrees/`, `.claude/factory-run.*` and `.claude/factory-watch.*` to `.gitignore` (create it if missing; don't
duplicate lines).

## 4. Create the labels

If there is a GitHub remote, run for each label (`--force` makes it idempotent):

```bash
gh label create feature          --color 1f6feb --description "A PRD-backed feature (CPO)" --force
gh label create ready-for-build  --color 0e8a16 --description "Specified; the CTO can take it" --force
gh label create in-progress      --color fbca04 --description "The CTO has it in a PR" --force
gh label create needs-acceptance --color d93f0b --description "Merged; the CPO checks it as a user would" --force
gh label create shipped          --color 5319e7 --description "Accepted by the CPO" --force
gh label create bug              --color b60205 --description "Something is broken" --force
gh label create marketing        --color c5def5 --description "The CMO's queue" --force
gh label create ceo-decision     --color 000000 --description "Needs the CEO; carries a recommendation" --force
gh label create ceo-directive    --color 5a5a5a --description "An instruction from the CEO for the autopilot" --force
gh label create needs-triage     --color ededed --description "Someone needs to evaluate this" --force
gh label create needs-info       --color f9d0c4 --description "Waiting on the reporter" --force
gh label create wontfix          --color ffffff --description "Will not be actioned" --force
```

## 5. Don't commit

Leave the changes uncommitted, and show `git status --short`. The CEO reviews them, or the CTO commits
them as its first PR.

## 6. Check the leaders load

Run `claude -p --agent software-factory:cto "Setup check only: in two lines, your role and the agents you lead."`.
If it fails because the plugin's agents can't be used with `--agent`, copy `agents/*.md` from the
plugin into `.claude/agents/` and tell the user to start leaders as `claude --agent cto` instead.

## 7. Tell the user

- What was written, what was skipped because it existed, and which defaults were assumed.
- How to start: `factory-up` (all three leaders, reachable from the phone) or `claude --agent software-factory:cpo` to define the product, then the CTO to build and
  the CMO to plan the launch. Suggest starting with the CPO: there's nothing to build until
  `docs/product/vision.md` and a first PRD exist.
