#!/usr/bin/env bash
# Exercise the watcher's private request protocol with a stub policy service.
set -eu
root=${PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export FIREWALL_STATE_DIR="$tmp" FIREWALLCTL="$tmp/firewallctl"
cat > "$FIREWALLCTL" <<'STUB'
#!/bin/sh
echo "$*" >> "$FIREWALL_STATE_DIR/calls"
[ "$2" != com.example.denied ]
STUB
chmod +x "$FIREWALLCTL"
sed '1c#!/bin/sh' "$root/magisk/system/bin/firewall-allow-app" > "$tmp/helper"
chmod +x "$tmp/helper"
# Load the functions without starting a daemon.
sed '/^case .* in$/,$d' "$root/magisk/system/bin/firewall-watcher" > "$tmp/functions"
sh -e <<'CHECK'
. "$FIREWALL_STATE_DIR/functions"
ALLOW_DIR=$FIREWALL_STATE_DIR
ALLOW_HELPER=$ALLOW_DIR/helper
cd "$ALLOW_DIR"
touch allow-a-com.example.good.request allow-b-com.example.denied.request
touch -t 200001010000 allow-c-com.example.old.request
ln -s allow-a-com.example.good.request allow-d-com.example.link.request
echo com.example.good > "$BLOCK_QUEUE"
process_allow_queue
test ! -e calls
: > "$BLOCK_QUEUE"
process_allow_queue
test -f allow-a-com.example.good.ok
test -f allow-b-com.example.denied.failed
test ! -e allow-c-com.example.old.request
test -L allow-d-com.example.link.request
process_allow_queue
diff -u - calls <<'EXPECTED'
set com.example.good -REJECT_ALL
set com.example.denied -REJECT_ALL
EXPECTED
CHECK
