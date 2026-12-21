# Neko Loader v1.6.0

My Apps card menu fix.

## What's new

- **Bigger options button**: each My Apps card now has a clearly visible 44-point circular three-dot button in the card's top-right corner, away from the app icon, with a full-size tap target.
- **Clear menu icons**: Open, App Settings (filled gear), and Uninstall (trash) now use high-contrast filled icons.
- **Uninstall guest apps**: My Apps cards now include a red Uninstall option. It asks for confirmation naming the app, then deletes that guest app and its data using the same removal path as upstream LiveContainer. Other apps and their data are not affected, and the grid refreshes immediately.

## Kept from v1.5

- Preview-matched iridescent background, Doto dot-matrix display font, profile button, Guardian automation center, and smoother page switching.
- Own Neko UI with the real Neko Loader logo, Sources website catalog, in-app refresh, and Home Screen direct-launch prompt.
- All guest apps/data preserved on upgrade (same bundle ID).

## Honest limits

- Free Apple ID signing still expires after 7 days; daily auto-refresh needs the one-time Shortcuts automation described in the Guardian screen.
- Uninstall permanently deletes the selected guest app and its data; there is no undo.

Unofficial fork of LiveContainer + SideStore, AGPL-3.0. Not endorsed by the upstream projects.
