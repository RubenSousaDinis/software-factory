<!-- From mattpocock/skills (MIT), setup-matt-pocock-skills, adapted for the software factory. -->
# Triage Labels

Matt Pocock's skills speak in five canonical triage roles. This maps them to the factory's labels, so
`/triage`, `/to-tickets` and the rest apply ours instead of creating duplicates.

| Label in mattpocock/skills | Label in our tracker | Meaning |
| --- | --- | --- |
| `needs-triage` | `needs-triage` | Someone needs to evaluate this issue |
| `needs-info` | `needs-info` | Waiting on the reporter for more information |
| `ready-for-agent` | `ready-for-build` | Fully specified; the CTO can hand it to an engineer |
| `ready-for-human` | `ceo-decision` | Needs the CEO (a decision, access, or manual work) |
| `wontfix` | `wontfix` | Will not be actioned; enhancements get an `.out-of-scope/` entry |

Category roles: `bug` → `bug`, `enhancement` → `feature`.

The factory's own flow labels (`in-progress`, `needs-acceptance`, `shipped`, `marketing`) sit on top;
see the project rules.
