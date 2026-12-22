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
- Measure what you can instead of describing it: the token figures from the factory's usage script
  for today, if the CEO has run it (turns, context per turn by role), review rounds from the factory log.
- Versions: the Claude Code version and the installed plugin versions (software-factory,
  mattpocock-skills).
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
Designer, Frontend engineer, Backend engineer, AI engineer, factory-init, the start script, the usage script,
Several, Not role-specific (for the two scripts, use the names the feedback form gives them). Where you couldn't measure something, say so plainly rather than leaving
a placeholder.
Title: `[feedback] <role>: <what went wrong, in a few words>`.

Show the user the title and body, and the repo it goes to: the factory's repo
(RubenSousaDinis/software-factory, the `repository` in the software-factory plugin's manifest). Ask:
"File it?" Only on a clear yes, file it in that repo with the GitHub CLI: the title above, label
`feedback`, body from the draft file.

If the label doesn't exist there, retry without the label. Report the issue URL. If the GitHub CLI
isn't signed in, give the user the repo's new-issue URL and the body to paste instead.

Never file without the yes, never file into any other repo, and don't post comments on existing
issues.
