# Privacy

software-factory is a Claude Code plugin: agent and skill instructions that run inside your own Claude
Code sessions. It has no server, no account, no analytics and no telemetry. Its maintainer receives
nothing from your sessions.

## What it reads

- Your project's repository and its GitHub issues and PRs, through your GitHub CLI (`gh`) login.
- What you tell the agents in chat.
- Public web pages, when an agent researches a question.
- Claude Code's local transcripts, only when `scripts/factory-usage` or `scripts/factory-status` runs
  (they count tokens and list what agents are working on; nothing leaves your machine).

## What it stores, and where

Everything is written to your own repository: product, marketing and company docs, and the agents'
state files. The one exception is a list of your factory projects' folders, kept on your machine in
`~/.local/state/software-factory/projects`. The docs can include personal data you give the CMO about people to contact
(`docs/marketing/first-users.md`: a name or segment and where to reach them) and drafts addressed to
them. The agents are told to keep only what's needed to reach someone, and never to read, print or
commit secrets. You control that data: edit or delete it like any file in your repo.

## What it sends, and to whom

- **GitHub**, with your login: issues, PRs, comments and labels in your project's repository. GitHub's
  privacy policy applies.
- **Websites**, when researching: page requests and web searches made by Claude Code's tools.
- **This repository**, only through `/factory-feedback` and only after you approve the draft: a public
  issue with secrets, names, emails and private project details removed.
- **Anthropic**, as with any Claude Code session: your conversations are processed under the terms of
  your Claude plan. The plugin adds nothing to that.

The agents never post, publish, send email or messages, or create accounts. The CMO drafts; you send.

## Retention

The plugin keeps nothing outside your repository, so there is nothing for it to retain or delete.

## Contact

Questions or requests: open an issue at https://github.com/RubenSousaDinis/software-factory/issues.

Last updated: 15 December 2026.
