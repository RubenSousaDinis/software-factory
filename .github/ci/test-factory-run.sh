#!/usr/bin/env bash
# factory-run's loop with stub `claude` and `gh`: no model and no GitHub. Runs on macOS and Linux.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
# The real interpreter: a version manager's python3 shim doesn't run with another HOME.
ln -s "$(python3 -c 'import sys; print(sys.executable)')" "$tmp/bin/python3"
export HOME="$tmp/home" FACTORY_AWAKE=1 FACTORY_HOME="$tmp/registry" T="$tmp"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
mkdir -p "$tmp/bin" "$HOME"
cat > "$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
filter=""; head=""; prev=""
for a in "$@"; do case "$prev" in --jq|-q) filter="$a" ;; --head) head="$a" ;; esac; prev="$a"; done
case "$1 $2" in
  "repo view") echo '{"nameWithOwner":"o/r"}' ;;
  "pr list") if [ -n "$head" ]; then cat "$T/pr-$head.json" 2>/dev/null || echo '[]'; else echo '[]'; fi ;;
  "issue list") echo '[]' ;;
  "api --paginate") cat "$T/issues.json"; exit 0 ;;
esac | if [ -n "$filter" ]; then jq -r "$filter"; else cat; fi
STUB
cat > "$tmp/bin/claude" <<'STUB'
#!/usr/bin/env bash
echo x >> "$T/claude-calls"
[ -f "$T/claude-hook" ] && . "$T/claude-hook"
cat "$T/claude-out"; exit "$(cat "$T/claude-rc")"
STUB
chmod +x "$tmp/bin/gh" "$tmp/bin/claude"; export PATH="$tmp/bin:$PATH"
run="$root/scripts/factory-run"
fail() { echo "FAIL: $*"; cat "$tmp/p/.claude/factory-run.log" 2>/dev/null; exit 1; }
work='[{"number":1,"labels":[{"name":"ready-for-build"}]}]'
reset() { rm -rf "$tmp/p" "$tmp/claude-calls" "$tmp/claude-hook"; git init -q -b main "$tmp/p"; cd "$tmp/p"; git commit -q --allow-empty -m init; echo "$work" > "$tmp/issues.json"; echo 0 > "$tmp/claude-rc"; }

# A usage limit is named, with its reset time.
reset; echo 1 > "$tmp/claude-rc"
echo '{"is_error":true,"api_error_status":429,"num_turns":3,"result":"You'"'"'ve hit your 5-hour limit · resets 4:40pm (Europe/Lisbon)"}' > "$tmp/claude-out"
"$run" >/dev/null
grep -q 'usage limit reached: stopping.*resets 4:40pm' .claude/factory-run.log || fail "limit not recognised"
! grep -q 'cycle failed' .claude/factory-run.log || fail "limit logged as a failure"

# Any other failure is still a failure.
reset; echo 1 > "$tmp/claude-rc"; echo 'boom' > "$tmp/claude-out"
"$run" >/dev/null; grep -q 'cycle failed: stopping' .claude/factory-run.log || fail "failure not logged"

# A finished cycle that mentions a rate limit carries on.
reset; printf '%s\n' '{"num_turns":3,"result":"Built the rate limit page.\nCYCLE: merged=1 rejected=0 ceo_questions=0 next=x"}' > "$tmp/claude-out"
"$run" -n 2 >/dev/null; grep -q '^.* cycle 2 done' .claude/factory-run.log || fail "stopped on a report that mentions a rate limit"

# Unfinished branches: a wip tip counts, unless its PR was merged or closed after it.
reset; echo '[]' > "$tmp/issues.json"
for b in left merged again; do git branch "$b"; git checkout -q "$b"; git commit -q --allow-empty -m "wip: $b"; git checkout -q main; done
echo '[{"closedAt":"2099-01-01T00:00:00Z"}]' > "$tmp/pr-merged.json"
echo '[{"closedAt":"2020-01-01T00:00:00Z"}]' > "$tmp/pr-again.json"
out="$("$run" --dry-run)"; grep -q 'unfinished branches: again left$' <<<"$out" || fail "unfinished: $out"

# --stop-after-cycle during a cycle: that cycle finishes, no other starts, and factory-status sees it all.
reset; printf '%s\n' '{"num_turns":3,"result":"CYCLE: merged=1 rejected=0 ceo_questions=0 next=x"}' > "$tmp/claude-out"
cat > "$tmp/claude-hook" <<HOOK
sid=""; prev=""; for a in "\$@"; do [ "\$prev" = --session-id ] && sid="\$a"; prev="\$a"; done
s="\$HOME/.claude/projects/p/\$sid/subagents"; mkdir -p "\$s"
line() { printf '{"type":"%s","timestamp":"%s","message":{"content":%s}}\n' "\$1" "\$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" "\$2"; }
back='[{"type":"tool_use","name":"SubagentHandback","id":"h"}]'
for a in busy finished woken; do line user '"brief"' > "\$s/agent-\$a.jsonl"; printf '{"agentType":"software-factory:ai-engineer","description":"%s","spawnDepth":1}' "\$a" > "\$s/agent-\$a.meta.json"; done
line assistant "\$back" >> "\$s/agent-finished.jsonl"
line assistant "\$back" >> "\$s/agent-woken.jsonl"; line user '"The coordinator sent a message while you were working: fix"' >> "\$s/agent-woken.jsonl"
"$root/scripts/factory-status" > "\$T/status-before" 2>&1
"$run" --stop-after-cycle > "\$T/stop-said"
"$root/scripts/factory-status" > "\$T/status-after"
HOOK
"$run" -n 5 >/dev/null
[ "$(wc -l < "$tmp/claude-calls" | tr -d ' ')" = 1 ] || fail "another cycle started after the stop request"
grep -q 'asked to stop after the cycle: stopping' .claude/factory-run.log || fail "stop not logged"
grep -q 'stop when cycle 1 ends' "$tmp/stop-said" || fail "stop said: $(cat "$tmp/stop-said")"
left=(.claude/*); [ "${left[*]}" = .claude/factory-run.log ] || fail "left behind: ${left[*]}"
s="$(cat "$tmp/status-before")"
grep -q '^p: working: cycle 1, for 0 min$' <<<"$s" && grep -q 'ai-engineer: busy (0 min)' <<<"$s" && grep -q 'ai-engineer: woken (rework, 0 min)' <<<"$s" &&
  ! grep -q 'finished' <<<"$s" && grep -q 'Safe to restart: no, because p is mid-cycle with 2 agents working' <<<"$s" || fail "status in a cycle: $s"
grep -q 'stops after this cycle' "$tmp/status-after" || fail "status doesn't show the stop request"
s="$("$root/scripts/factory-status")"; grep -q '^p: stopped 2' <<<"$s" && grep -q 'Safe to restart: yes' <<<"$s" || fail "status when stopped: $s"

# --stop-after-cycle while waiting for work: stops within seconds, not at the next check.
reset; echo '[]' > "$tmp/issues.json"
"$run" -w 15 >/dev/null & pid=$!
for _ in $(seq 50); do grep -qs phase=waiting .claude/factory-run.state && break; sleep 0.2; done
s="$("$root/scripts/factory-status")"; grep -q '^p: waiting for work' <<<"$s" && grep -q 'Start the runs again afterwards: p\.' <<<"$s" || fail "status when waiting: $s"
"$run" --stop-after-cycle >/dev/null
for _ in $(seq 50); do kill -0 "$pid" 2>/dev/null || break; sleep 0.2; done
kill -0 "$pid" 2>/dev/null && { kill "$pid"; fail "still waiting 10 s after the stop request"; }

# Runs from an older version have no state file: say so instead of leaving a request nobody reads.
bash -c 'exec -a factory-run sleep 30' & old=$!; sleep 0.3; mkdir -p .claude; echo "$old" > .claude/factory-run.lock
if out="$("$run" --stop-after-cycle)"; then kill "$old"; fail "an old run accepted the stop request"; fi
kill "$old"; grep -q 'older version' <<<"$out" && [ ! -f .claude/factory-run.stop ] || fail "old run: $out"
echo "test-factory-run: ok"
