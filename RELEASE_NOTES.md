# Neko Loader v1.5.0

Preview-matched background, dot-matrix typography, and smoother page switching.

## What's new

- **Background matched to the design preview**: deeper iridescent glass with cyan, violet, and pink glow sampled from the approved preview, with more translucent cards and stronger contrast.
- **Nothing-style dot font**: headings, sidebar, buttons, and card names now use a dot-matrix display font. The original NDot typeface has no open license, so Neko Loader embeds **Doto Bold** instead, licensed under the SIL Open Font License 1.1 (see `patches/DOTO-OFL.txt`). Body text stays in the system font for readability.
- **Profile button**: the Local User footer in the sidebar now opens a profile screen with plan, signing, refresh expiry, and storage, plus shortcuts to Guardian and Settings.
- **Guardian automation center** (default on): Wi-Fi detection, daily schedule setting, automatic LocalDevVPN connect + in-app refresh when due while the app is active or opened, result log and notifications, one retry, and a guided one-time Shortcuts setup for fully unattended daily refresh. iOS does not allow a free-signed app to connect another VPN or run daily while closed by itself, so the Shortcuts automation is required for hands-off refresh.
- **Smoother switching**: screens pre-mount after launch, source icons are cached after first load, and page switches no longer refetch or rebuild.

## Kept from v1.4

- Own Neko UI: glass sidebar with the real Neko Loader logo, My Apps card grid, Sources catalog, Guardian, and Settings.
- Refresh runs directly inside Neko Loader with progress and result, no visible switch to SideStore. Wi-Fi and LocalDevVPN must be connected.
- Website-to-catalog Sources, Home Screen direct-launch prompt, and all guest apps/data preserved on upgrade (same bundle ID).

## Honest limits

- Free Apple ID signing still expires after 7 days; daily auto-refresh needs the Shortcuts automation described in the Guardian screen.
- Doto is a display font, so small text intentionally remains system font.

Unofficial fork of LiveContainer + SideStore, AGPL-3.0. Not endorsed by the upstream projects.
