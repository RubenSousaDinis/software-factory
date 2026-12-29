#!/usr/bin/env bash
# Linux smoke test for factory-up and factory-run, with a stub `claude` so no model is called.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"; trap 'tmux kill-server 2>/dev/null || true; rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/my.proj"
cat > "$tmp/bin/claude" <<'STUB'
#!/usr/bin/env bash
if [ "${1:-}" = plugin ]; then
  printf '  ❯ software-factory@software-factory\n    Status: ✔ enabled\n'; exit 0
fi
sleep 600
STUB
chmod +x "$tmp/bin/claude"
export PATH="$tmp/bin:$PATH"
up="$root/scripts/factory-up"

out="$("$up" -C "$tmp/my.proj" cpo cto)"; echo "$out"
grep -q "tmux attach -t factory-my-proj" <<<"$out"
sleep 1
[ "$(tmux list-windows -t '=factory-my-proj' -F '#W' | sort | tr '\n' ' ')" = "cpo cto " ] || { echo "FAIL: windows"; tmux list-windows -a; exit 1; }
pgrep -f -- '--agent software-factory:cto .*--remote-control my.proj CTO' >/dev/null || { echo "FAIL: cto not running"; exit 1; }
pgrep -fa -- 'bin/claude --agent software-factory:cto ' | grep -q 'nohup factory-run -w 15.*factory-status.*--stop-after-cycle' || { echo "FAIL: CTO opening message lacks the run commands"; pgrep -fa claude; exit 1; }
pgrep -fa -- 'bin/claude --agent software-factory:cpo ' | grep -q 'nohup' && { echo "FAIL: CPO got run commands"; exit 1; }
pgrep -fa -- 'bin/claude --agent software-factory:cto ' | grep -qF 'Bash(gh pr merge' && { echo "FAIL: merge allowed without a grant"; exit 1; }

out="$("$up" -C "$tmp/my.proj" cto)"; echo "$out"
grep -q "already running: my.proj CTO" <<<"$out" || { echo "FAIL: duplicate start"; exit 1; }

printf '## What the CEO allows\n\n- Agents may push their own branches and open PRs; the CTO may merge any PR when the evidence proves it works.\n' > "$tmp/my.proj/CLAUDE.md"
out="$("$up" -r -C "$tmp/my.proj" cto)"; echo "$out"
grep -q "stopped: my.proj CTO" <<<"$out" && grep -q "started: my.proj CTO" <<<"$out" || { echo "FAIL: restart"; exit 1; }
sleep 1
[ "$(pgrep -fc -- 'bin/claude --agent software-factory:cto ')" = 1 ] && [ "$(tmux list-windows -t '=factory-my-proj' -F '#W' | sort | tr '\n' ' ')" = "cpo cto " ] || { echo "FAIL: restart left extra CTOs or windows"; tmux list-windows -a; pgrep -fa claude; echo ""; exit 1; }

pgrep -fa -- 'bin/claude --agent software-factory:cto ' | grep -qF 'allowedTools Bash(factory-status) Bash(gh pr merge:*) --remote-control' || { echo "FAIL: the grant didn't allow the merge command"; pgrep -fa claude; exit 1; }
pgrep -fa -- 'bin/claude --agent software-factory:cpo ' | grep -qF 'Bash(gh pr merge' && { echo "FAIL: CPO got the merge command"; exit 1; }

grep -qF -- '"${args[@]}" -- "$prompt"' "$root/scripts/factory-run" || { echo "FAIL: factory-run's prompt must follow --, or --allowedTools reads it as a tool"; exit 1; }
"$root/scripts/factory-run" -h | grep -q 'Usage: factory-run'
out="$("$up" -t terminal cto 2>&1 || true)"; grep -q 'needs macOS' <<<"$out" || { echo "FAIL: terminal on Linux"; exit 1; }
echo "smoke-linux: ok"
