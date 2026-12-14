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
- Read the README, the dependency manifests and any spec to pre-fill the answers below.

## 2. Ask (one AskUserQuestion round, at most 4 questions per round; offer recommended defaults)

1. **Project name and one line** on what it is (pre-filled from the README if there is one).
2. **Who merges.** Recommended: "The CTO merges every PR, 🔴 included, when the evidence proves it
   works, and rejects it otherwise." Alternative: "The CTO merges 🟢/🟡; the CEO merges 🔴."
3. **Money.** Recommended: "Free tiers only; paid APIs only from included credits, with a monthly cap
   of $__." Alternative: a monthly budget per leader.
4. **The goal.** What success means for this product, so the leaders can rank work and push back.
   Options: "Revenue: first paying user by <date>", "Users: N weekly active users by <date>",
   "Portfolio / learning: shipped and public by <date>". Recommended: ask for a date and one number.
5. **Lessons.** Does each PR carry a lesson for a public learning resource (`docs/lessons/NN-topic.md`)?
   Default: no.

Infer the stack from the repo; ask only if there's nothing to infer from. Anything the user doesn't
answer gets the recommended default, and the summary at the end says so.

## 3. Write the files

Copy every file under `templates/` into the repo at the same relative path, then fill `CLAUDE.md`:

| Placeholder | Fill with |
|---|---|
| `{{PROJECT_NAME}}`, `{{ONE_LINE}}` | answer 1 |
| `{{CEO_NAME}}` | the user's first name from `git config user.name` |
| `{{MERGE_RULE}}` | answer 2, word for word |
| `{{GOAL}}` | answer 4, as one sentence with the number and the date |
| `{{CEO_RESERVED}}` | "spending above the caps, accounts, anything public (posts, repo visibility, launches)" plus "merging 🔴 PRs" if answer 2 says so |
| `{{MONEY_RULES}}` | answer 3 as bullets |
| `{{STACK}}` | language, framework, package manager, test runner, linter, database, hosting, from the repo; "not decided yet: the CTO proposes it in `docs/plan.md`" if empty |
| `{{ACCEPTANCE_SURFACE}}` | how a user meets the product, inferred from the repo: "a browser at 360 and 1280 px" for a web app, "the terminal" for a CLI, "real HTTP requests" for an API, or a combination |
| `{{PROJECT_RULES}}` | project-specific hard rules the user mentioned (as `- ` bullets), else delete the line |
| `{{LESSON_SECTION}}` | if lessons (answer 5): `6. **📚 Lesson**: the concept, what was built, what was measured (including what lost), pitfalls, an exercise. It also lands as docs/lessons/NN-topic.md.`; else delete the line |

No placeholder may survive: `grep -n '{{' CLAUDE.md` must print nothing.

Add `.claude/worktrees/` to `.gitignore` (create it if missing; don't duplicate the line).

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
