---
name: factory-status
description: Tell the CEO what the factory is doing on this machine across all their projects (what is running, what each engineer is on, what waits for them) and whether it's safe to restart. Use when the CEO types /factory-status or asks what's running or whether they can restart or shut down the machine.
---

# factory-status

Any leader can answer this, in any project. It only reads: change nothing, start nothing, stop nothing.

1. Run the factory's status script. It's a shell command with the same name as this skill, it takes no
   arguments, and it covers every project on the machine. Don't look through processes, logs or
   transcripts yourself.
2. Answer in the CEO's language, short enough for a phone:
   - First line: safe to restart, yes or no, and why, from the script's last line.
   - Then one line per project: working (on what, for how long), waiting for work, or stopped and why.
     Under a working project, one short line per engineer.
   - Last, what waits for the CEO, with issue numbers. Leave out open PRs, tasks in progress and files
     not committed, unless they ask.
3. If they want to restart and a cycle is going, say they can ask that project's CTO to stop after the
   current cycle, and that a cycle can take hours.

If the command isn't found, the factory's helper scripts aren't linked on this machine or are older than
0.20.0: say so and point to the README of the factory's repository, "Talk to the leaders from your
phone". Don't work the answer out another way.
