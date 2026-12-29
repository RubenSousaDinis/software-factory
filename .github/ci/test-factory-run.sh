#!/usr/bin/env bash
# factory-run's loop with stub `claude` and `gh`: no model and no GitHub. Runs on macOS and Linux.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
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
chmod +x "$tmp/bin/"*; export PATH="$tmp/bin:$PATH"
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
echo "test-factory-run: ok"
