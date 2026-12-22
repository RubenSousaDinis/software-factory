<!-- From mattpocock/skills (MIT), setup-matt-pocock-skills, adapted for the software factory. -->
# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues. Use the GitHub CLI for all operations.

## Conventions

- **Create an issue**: with a title and a body; multi-line bodies are fine.
- **Read an issue**: its number, title, body, labels and all its comments.
- **List issues**: the open (or closed) issues with their number, title, body, label names and comment bodies, filtered by label and state as needed.
- **Make an issue a sub-issue of a parent**: use GitHub's native sub-issues, either when creating the child or by adding it to the parent afterwards. Without sub-issues, put `Part of #<parent>` at the top of the child body.
- **Blocking**: GitHub's **native issue dependencies** ("blocked by"), the canonical, UI-visible representation. Add the blocking edges when creating the issue or afterwards. Where the API needs an issue's id rather than its number, it is the issue's numeric **database id**, _not_ the `#number` or the node id. Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line at the top of the child body. A ticket is unblocked when every blocker is closed.
- **Count open blockers**: the issue's dependency summary gives the number of open blockers (0 means startable). A plain list of an issue's blockers also includes closed ones, so count only the open ones.
- **Comment on an issue**: add a comment with the text.
- **Apply / remove labels**: add or remove the label on the issue.
- **Close**: post the explanation as a comment first, then close the issue. On an already-closed issue, closing with a comment drops the comment and still reports success.

The repo is this clone's GitHub remote; the GitHub CLI picks it up automatically when run inside the clone.

File issues only into this project's repo. Never file into `mattpocock/skills` or the software-factory repo from here (factory feedback goes through `/factory-feedback`, which the CEO runs). In a fork, the GitHub CLI can default to the upstream parent, so before the first issue you create in a session, check which repo it targets and confirm it with the user if it is not their repo.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

When set to `yes`, PRs run through the same labels and states as issues, using the PR equivalents:

- **Read a PR**: its body, then its comments, then its diff. Off a terminal, asking for the comments prints only the comments, not the body.
- **List external PRs for triage**: the open PRs whose author is not an owner, member or collaborator of the repo, with number, title, author, author association and labels.
- **Comment / label / close**: comment on the PR, add or remove its labels, close it.

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: try it as a PR first, and fall back to reading it as an issue.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. Create it with that label.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Where sub-issues aren't enabled, add the child to a task list in the map body and put `Part of #<map>` at the top of the child body. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: see **Blocking** under Conventions.
- **Frontier query**: list the map's open sub-issues with no assignee and no open blocker, in map order; the first wins. Without sub-issues, read the children from the map's task list instead, and drop any with an assignee or an open issue in its `Blocked by` line.
- **Claim**: assign the issue to yourself, the session's first write.
- **Resolve**: comment the answer on the issue, then close it, then add a context pointer (gist + link) under the map's `## Decisions so far` heading.
