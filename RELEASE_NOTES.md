![Neko Loader](https://raw.githubusercontent.com/Dreedxxz/Neko-Loader/main/assets/banner.png)

**Many apps. One loader.**

Neko Loader v1.1.0 applies the Liquid Glass interior design: dark navy gradient with cyan/violet/pink glow, translucent glass cards across My Apps, Sources, Tweaks and Settings, a branded My Apps header with refresh status, an adaptive app-card grid, and an Auto-Refresh Guardian screen (Settings > Auto-Refresh Guardian) with status rows, Refresh Now, and the Home Screen icon toggle. Blur is kept light so it stays smooth on the iPad 9th generation.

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
