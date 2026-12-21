# Neko Loader v1.7.1

Button audit fixes: every button in the Neko UI was audited in code, and the problems found are fixed here.

## What's new

- **Hidden Apps can be unlocked again**: the own My Apps grid had removed upstream LiveContainer's hidden-apps unlock triggers, so locked/hidden apps had no way to be opened from My Apps. A **Hidden Apps** card now appears in **My Apps** when hidden apps exist — tap it to unlock with Face ID / passcode. With Strict Hiding on, triple-tap the app-count text at the bottom of My Apps to unlock, matching upstream.
- **Back buttons on pushed screens**: App Settings, Settings rows (Appearance, Health Check, Backup & Restore, Storage, Crash Logs, Multitasking, Advanced Settings), and Tweaks > Manage now explicitly show the navigation bar, so the back button cannot be missing after opening them from a screen that hides its own bar.
- **No silent menu failures**: **Copy Launch URL** and **Open Data Folder** now show a clear error message if they cannot complete, instead of doing nothing.
- **Refresh cannot get stuck**: if a refresh does not answer within 3 minutes, the Refresh buttons re-enable with a timeout message instead of staying disabled.
- **Guardian schedule label is honest**: the daily schedule text now follows the hour picker instead of always saying 3:00 AM.

## Kept from v1.7.0

- Fixed My Apps three-dot/long-press menu: Open, Open in Multitask, App Settings, Add to Home Screen, Copy Launch URL, Open Data Folder, red Uninstall with confirmation.
- LocalDevVPN no longer auto-opens on launch; manual Guardian refresh and the Shortcuts automation handler remain.
- Visible Website to JSON in Sources, per-source pages, direct Home Screen launch opening screen.
- All guest apps/data preserved on upgrade (same bundle ID). Install over v1.7.0; do not delete the app first.

## Honest limits

- This audit verified wiring in code and the build; it is not a device tap test. If any button does not respond on your iPad, send a screenshot/video of that screen.
- iOSGods / iosBoom / TryPlus downloads remain account/membership-gated with no public installable .ipa URLs, so Website to JSON still cannot build an installable repo JSON from their public pages. Nothing is bypassed.
- iOS does not allow silent Home Screen pinning: each shortcut still needs you to allow and install its profile in Settings.
- Free Apple ID signing still expires after 7 days; daily auto-refresh needs the one-time Shortcuts automation described in the Guardian screen.
- Uninstall permanently deletes the selected guest app and its data; there is no undo.

Unofficial fork of LiveContainer + SideStore, AGPL-3.0. Not endorsed by the upstream projects.
