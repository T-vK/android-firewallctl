#!/usr/bin/env bash
# Exercise the real --test-notify path without root or Android services.
set -eu
root=${PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export FIREWALL_STATE_DIR="$tmp" PATH="$tmp:$PATH"
# Keep the IPC files local, even on a host with /data/local/tmp.
sed "s|/data/local/tmp/|\$STATE_DIR/|g" "$root/magisk/system/bin/firewall-watcher" > "$tmp/watcher"
touch "$tmp/notify.apk"
cat > "$tmp/pm" <<'STUB'
#!/bin/sh
case "$1" in
    path) echo "package:$FIREWALL_STATE_DIR/notify.apk" ;;
    list) echo 'package:app.firewall.notify uid:10286' ;;
esac
STUB
cat > "$tmp/su" <<'STUB'
#!/bin/sh
export RUN_UID="$1"
shift
exec sh "$@"
STUB
cat > "$tmp/app_process" <<'STUB'
#!/bin/sh
echo "${RUN_UID:-watcher} $4" >> "$FIREWALL_STATE_DIR/calls"
case "$4" in
    __firewall_notify_init__) echo 'NotifyRunner: channel ready' ;;
    *) echo 'NotifyRunner: posted' ;;
esac
STUB
chmod +x "$tmp/pm" "$tmp/su" "$tmp/app_process"
sh "$tmp/watcher" --test-notify com.example.test
diff -u - "$tmp/calls" <<'EXPECTED'
10286 __firewall_notify_init__
watcher com.example.test
EXPECTED
