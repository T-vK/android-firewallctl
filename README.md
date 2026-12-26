# android-firewallctl

**Block internet access for newly installed Android apps by default.** The
Magisk module watches for new user apps on a rooted phone. When it detects
one, it sends a notification and applies Android’s per-app network policy.
Apps already installed when the watcher starts keep their current settings.

<p align="center">
  <img src="docs/firewall-notification.png" width="300" alt="Firewall Notify reports that Regex Crossword was blocked and offers Allow network and Network settings">
</p>

In this example, **Regex Crossword** can stay offline. Leave the notification
alone to keep the block, tap **Allow network** to give the game internet
access, or tap **Network settings** to review its Android settings.

The watcher reacts **after installation**. It queues the block and sends
the alert asynchronously, so a new app may connect briefly. Blocking still works if you
silence notifications. You can change access later under **Settings → Apps →
the app → Mobile data & Wi-Fi** on LineageOS.

**Allow network** removes only the default block. Other restrictions, such
as a limit on background data over metered networks, stay in place. The
watcher checks Android’s policy before the notification disappears.
Firewall Notify does not need its own Magisk grant.

## Choose how to use it

All three options require root. They use Android’s network policies and leave
your VPN slot free.

| Option | Best for |
|---|---|
| [Magisk module](#magisk-module-recommended) | Automatically blocking new apps and getting a prompt for each one |
| [CLI over adb](#cli-adb) | Changing individual apps manually or from a script |
| [Termux package](#termux) | Running the same CLI on the phone |

**Tested with:** LineageOS 23 and Magisk on a Google Pixel 4. Other ROMs and
devices may work — we have not tried them yet. See
[docs/COMPATIBILITY.md](docs/COMPATIBILITY.md).

**Releases:** [github.com/T-vK/android-firewallctl/releases](https://github.com/T-vK/android-firewallctl/releases)

---

## Magisk module (recommended)

1. Download the **firewall_default_deny** ZIP from the
   [latest release](https://github.com/T-vK/android-firewallctl/releases/latest)
   onto your phone. Leave it zipped.
2. In Magisk, open **Modules → Install from storage**, select the ZIP and reboot.
3. Wait for Android to finish starting, then install a new app. Expand the
   **Firewall Notify** notification to see both actions.

To exempt specific apps, add their package names to
`/data/adb/firewall_default_deny/allowlist.txt` before installing them.
Use one package per line and `#` for comments. Tapping **Allow network**
changes the current policy without adding a permanent exemption.

See [how the watcher tracks apps](docs/STATE.md) or
[troubleshoot a missing notification](docs/TROUBLESHOOTING.md#notifications-missing).

---

## CLI (adb)

**1. Download** the latest dex jar and wrapper (on your PC):

```bash
curl -fsSL -o firewallctl.dex.jar \
  "$(curl -fsSL https://api.github.com/repos/T-vK/android-firewallctl/releases/latest \
    | grep -Eo '"browser_download_url": "[^"]+firewallctl-[^"]+\.dex\.jar"' \
    | head -1 | cut -d'"' -f4)"

curl -fsSL -o firewallctl \
  https://raw.githubusercontent.com/T-vK/android-firewallctl/main/scripts/firewallctl
chmod +x firewallctl
```

**2. Push** to the device and run as root:

```bash
adb push firewallctl.dex.jar firewallctl /data/local/tmp/
adb shell su -c 'chmod 0755 /data/local/tmp/firewallctl'

adb shell su -c '/data/local/tmp/firewallctl list-policies'
adb shell su -c '/data/local/tmp/firewallctl get com.android.chrome'
adb shell su -c '/data/local/tmp/firewallctl set com.android.chrome +REJECT_ALL'
adb shell su -c '/data/local/tmp/firewallctl clear com.android.chrome'
```

Common flags: `+REJECT_ALL` / `-REJECT_ALL`. Run `list-policies` on your device for names your ROM exposes.

---

## Termux

**1. Download** the latest `.deb` (on the phone or PC):

```bash
curl -fsSL -o firewallctl.deb \
  "$(curl -fsSL https://api.github.com/repos/T-vK/android-firewallctl/releases/latest \
    | grep -Eo '"browser_download_url": "[^"]+firewallctl_[^"]+_all\.deb"' \
    | head -1 | cut -d'"' -f4)"
```

**2. Install** in Termux:

```bash
dpkg -i firewallctl.deb
su -c 'firewallctl list-policies'
```

---

## Notifications not working?

On the device as root:

```bash
/system/bin/firewall-watcher --test-notify com.example.someapp
```

See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

---

## More documentation

| Doc | Contents |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | How the pieces fit together |
| [docs/BUILD.md](docs/BUILD.md) | Build from source (`make`, SDK, tests) |
| [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | What has been tested |
| [docs/STATE.md](docs/STATE.md) | State directory on the device |
| [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Logs and diagnostics |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | Contributing, CI, git hooks |

---

## License

Apache-2.0 — see [LICENSE](LICENSE).
