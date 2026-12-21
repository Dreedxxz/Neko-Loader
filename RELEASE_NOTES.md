**Many apps. One loader.**

Neko Loader v1.4.0 matches the approved design preview screen by screen and fixes the lag and refresh flow reported from the device:

- **Preview background** — light iridescent glass with cyan, violet and pink glow, exactly like the preview, rendered with static gradients (no live blur) so it stays smooth on the iPad 9th generation.
- **Real Neko Loader logo** — the Liquid Glass Neko logo now appears in the sidebar, Guardian, Settings and footer. The paw icon is gone.
- **My Apps** — preview layout: title with refresh pill and Install IPA, search, and centered glass cards with big icon, name, version and a pill Open button.
- **Sources** — preview layout: Sources title with JSON Source Connected pill and Add Website, search, category chips (All, Games, Apps, Emulators, Utilities, Updates), and centered catalog cards with icon, name, category and version, size, and Install/Update buttons. Website-to-JSON conversion is unchanged.
- **Auto-Refresh Guardian** — preview layout with the big logo card, daily 3:00 AM schedule, status rows and a full-width Refresh Now button.
- **Settings** — preview rows: Appearance, Home Screen Icons, Health Check, Backup & Restore, Storage, Crash Logs, Multitasking, Advanced Settings and About Neko Loader.
- **Lag fixes** — screens mount lazily once and stay alive, Tweaks is now a lightweight Neko screen (the upstream tweak manager opens on tap), and no screen uses live blur or materials.
- **In-app refresh** — Refresh and Refresh Now now run the built-in SideStore refresh intent directly inside Neko Loader with progress and result shown in the Guardian screen, instead of switching to the SideStore app UI (iOS 17+; older systems fall back to opening SideStore, and a manual Open SideStore option remains).

Neko Loader is an unofficial LiveContainer + SideStore fork by Dreedxxz, with the Liquid Glass Neko icon, direct-launch Home Screen shortcuts for guest apps, and Sources that can convert a public IPA website URL into a native catalog.

## Download
- `NekoLoader+SideStore.ipa` — unsigned; sign it with your own Apple ID at install time (for example with iloader).
- `NekoLoader+SideStore.ipa.sha256` — checksum.
- `NekoLoader-source.tar.gz` — corresponding source (pinned LiveContainer upstream plus Neko Loader patches).

It keeps the upstream bundle ID, so it installs as an in-place upgrade over LiveContainer/Neko Loader and preserves guest apps and data when signed with the same Apple ID/team. Do not delete your existing app first.

## Honest limits
- Free Apple ID signing expires after 7 days; refresh resets the timer, it does not remove it.
- Auto-refresh needs a one-time daily Shortcuts automation (connect LocalDevVPN, Refresh All Apps, disconnect); iOS does not let the app create it silently. The Guardian screen guides the setup.
- Refresh needs Wi-Fi and the separate LocalDevVPN app connected; it cannot be bundled under free signing.
- Guest apps are practically unlimited (storage-bound), but share the host sandbox; widgets, extensions and remote push generally do not work.
- Home Screen icons need one iOS Add/profile confirmation; silent pinning is not possible.
- Website Sources parse public catalogs only. Login, captcha, paywall or JavaScript-only sites cannot be converted automatically and fall back to the built-in browser; nothing is bypassed.

## Credits
Based on LiveContainer and SideStore (AGPL-3.0). Unofficial fork, not endorsed by those projects. Design previews in the README are previews, not screenshots.
