![Neko Loader](https://raw.githubusercontent.com/Dreedxxz/Neko-Loader/main/assets/banner.png)

**Many apps. One loader.**

Neko Loader v1.3.0 is an own-UI rewrite. The primary screens are now Neko Loader's own SwiftUI views following the design preview: glass sidebar (My Apps / Sources / Guardian / Tweaks / Settings, Install IPA and Refresh buttons, storage meter), My Apps as a grid of glass cards with big icons and Open buttons, Sources as catalog cards with Add Website, search, category chips and Install/Update buttons, a dedicated Auto-Refresh Guardian screen in the sidebar, and Settings as glass rows. The old top toolbar with the + and SideStore icons is gone. LiveContainer + SideStore remain the backend engine only, so guest apps, data, Sources website conversion, Home Screen shortcuts and refresh keep working, and the upstream settings form stays reachable as Advanced Settings. Performance on the iPad 9th generation (A13) is improved: static gradient background with no live blur, lazy grids, and all screens kept alive so sidebar switching is instant.

Neko Loader is an unofficial LiveContainer + SideStore fork by Dreedxxz, with the Liquid Glass Neko icon, direct-launch Home Screen shortcuts for guest apps, and Sources that can convert a public IPA website URL into a native catalog.

## Download
- `NekoLoader+SideStore.ipa` — unsigned; sign it with your own Apple ID at install time (for example with iloader).
- `NekoLoader+SideStore.ipa.sha256` — checksum.
- `NekoLoader-source.tar.gz` — corresponding source (pinned LiveContainer upstream plus Neko Loader patches).

It keeps the upstream bundle ID, so it installs as an in-place upgrade over LiveContainer/Neko Loader v1 and preserves guest apps and data when signed with the same Apple ID/team. Do not delete your existing app first.

## Honest limits
- Free Apple ID signing expires after 7 days; refresh resets the timer, it does not remove it.
- Auto-refresh needs a one-time daily Shortcuts automation (connect LocalDevVPN, Refresh All Apps, disconnect); iOS does not let the app create it silently. The Guardian screen guides the setup.
- Refresh needs Wi-Fi and the separate LocalDevVPN app connected; it cannot be bundled under free signing.
- Guest apps are practically unlimited (storage-bound), but share the host sandbox; widgets, extensions and remote push generally do not work.
- Home Screen icons need one iOS Add/profile confirmation; silent pinning is not possible.
- Website Sources parse public catalogs only. Login, captcha, paywall or JavaScript-only sites cannot be converted automatically and fall back to the built-in browser; nothing is bypassed.

## Credits
Based on LiveContainer and SideStore (AGPL-3.0). Unofficial fork, not endorsed by those projects. Design previews in the README are previews, not screenshots.
