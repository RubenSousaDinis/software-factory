#!/usr/bin/env bash
# What factory-up types into a macOS terminal, with stub `osascript` and `claude`: no window opens.
# Each typed line must stay well under the 1024 characters a starting terminal accepts.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/my proj"; export T="$tmp" FACTORY_HOME="$tmp/registry"
cat > "$tmp/bin/uname" <<'STUB'
#!/bin/sh
echo Darwin
STUB
cat > "$tmp/bin/osascript" <<'STUB'
#!/usr/bin/env bash
for a in "$@"; do last="$a"; done
printf '%s\n' "$last" >> "$T/typed"
STUB
cat > "$tmp/bin/claude" <<'STUB'
#!/usr/bin/env bash
if [ "$1" = plugin ]; then printf '  ❯ software-factory@software-factory\n    Status: ✔ enabled\n'; exit 0; fi
printf '%s\n' "$PWD" "$@" > "$T/started"
STUB
printf '#!/bin/sh\nshift; exec "$@"\n' > "$tmp/bin/caffeinate"
chmod +x "$tmp/bin/"*; export PATH="$tmp/bin:$PATH"
for how in iterm-project iterm-tabs windows; do
  rm -f "$tmp/typed" "$tmp/started"
  "$root/scripts/factory-up" -t "$how" -C "$tmp/my proj" cto >/dev/null
  [ "$(wc -L < "$tmp/typed" 2>/dev/null || awk '{ if (length > m) m = length } END { print m }' "$tmp/typed")" -lt 700 ] || { echo "FAIL: $how types a line too long for a starting terminal"; exit 1; }
done
# The typed line starts the leader in the project, with its whole opening message.
"$root/scripts/factory-up" -t iterm-project -C "$tmp/my proj" cto >/dev/null; bash -c "$(tail -1 "$tmp/typed")"
grep -q '/my proj$' "$tmp/started" && grep -qx 'my proj CTO' "$tmp/started" && grep -q 'factory-status.*kill the pid in the lock file\.$' "$tmp/started" || { echo "FAIL: started with:"; cat "$tmp/started"; exit 1; }
echo "test-factory-up-macos: ok"
