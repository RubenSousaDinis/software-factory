---
name: factory-feedback
description: Draft feedback on the software factory itself (an agent's behaviour, cost, chat quality, setup) as an issue in the factory's GitHub repo, in its feedback format. The CEO runs it; nothing is filed without their yes.
---

# factory-feedback

Run this only when the CEO typed `/factory-feedback` (optionally followed by one line on what went
wrong). Never start it on your own: if you loaded it without that command, stop and carry on.

Turns friction with the factory into an issue its maintainers can act on, in the format of
`.github/ISSUE_TEMPLATE/factory-feedback.yml` in the factory's repo. It's about the factory (agents,
`/factory-init`, the scripts), not the product being built.

## 1. Gather

- Start from the user's one-liner, if they gave one. Ask at most two questions, each with your
  recommended answer, only for what you can't infer: what should have happened, and which role.
- From this session, take the moment it went wrong: what was asked, what the agent did. One short
  excerpt at most.
- Measure what you can instead of describing it: `factory-usage --since <today>` from the project
  folder if it's on PATH (turns, context per turn by role), review rounds from the factory log.
- Versions: `claude plugin list` (software-factory, mattpocock-skills) and `claude --version`.
- If you can tell which instruction caused it, name the file and section (e.g. `agents/cto.md`,
  "Review"), and propose the wording you'd want instead.

## 2. Redact

Public issue, so remove: secrets and tokens, emails, people's names, the user's name, absolute paths
under their home folder, and anything private about the project (its name, URLs, customers, data)
unless the user says it's fine to include. Describe the project generically ("a Next.js RAG app").

## 3. Draft and confirm

Write the body to a temporary file with these headings, in order: `### Kind`, `### Role`,
`### What happened`, `### What should have happened`, `### Evidence`, `### Proposed change`,
`### Versions`, and a last line "- [x] I removed secrets, personal data and private project details."
Under Kind and Role, use exactly one of the form's options. Kind: "Wrong behaviour", "Cost",
"Chat quality", "Missing capability", "Setup or scripts", "Docs", "Other". Role: CPO, CTO, CMO,
Designer, Frontend engineer, Backend engineer, AI engineer, factory-init, factory-up, factory-usage,
Several, Not role-specific. Where you couldn't measure something, say so plainly rather than leaving
a placeholder.
Title: `[feedback] <role>: <what went wrong, in a few words>`.

Show the user the title and body, and the repo it goes to: the `repository` in the software-factory
plugin's `plugin.json` (`claude plugin list` shows where the plugin is read from). Ask: "File it?"
Only on a clear yes, run:

```bash
gh issue create --repo <owner/repo> --title "<title>" --body-file <file> --label feedback
```

If the label doesn't exist there, retry without `--label`. Report the issue URL. If `gh` isn't
authenticated, give the user the repo's new-issue URL and the body to paste instead.

Never file without the yes, never file into any other repo, and don't post comments on existing
issues.
