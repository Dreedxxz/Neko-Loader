# Neko Loader v1.7.0

My Apps menu fix: App Settings now opens, and every app can be added to the Home Screen from its menu.

## What's new

- **App Settings works**: in v1.6.0, tapping **App Settings** in a My Apps card's three-dot menu did nothing. The menu item is now a real button wired to the same settings screen upstream LiveContainer opens. Tap path: **My Apps > three dots (top-right of the card) > App Settings**.
- **Add to Home Screen per app**: the three-dot menu now has **Add to Home Screen**, so you can create a direct-launch Home Screen icon for any already-installed guest app, not only right after installing. Tap path: **My Apps > three dots > Add to Home Screen**, pick the icon style if asked, then allow and install the shortcut profile when iOS prompts you in Settings.
- **Copy Launch URL**: the menu also has **Copy Launch URL**, which copies the app's direct-launch link and confirms with a "Launch URL copied" message. Paste it into a Shortcuts "Open URLs" action or a browser to launch that app directly.
- **Long-press menu**: long-pressing a My Apps card now shows the same options (Open, App Settings, Add to Home Screen, Copy Launch URL, Uninstall), matching upstream LiveContainer.
- **Open in Multitask**: the menu can launch the app in multitask/window mode where iOS 16+ and the app's multitask setting allow it. Tap path: **My Apps > three dots > Open in Multitask**.
- **Open Data Folder**: for non-shared apps with a data container, the menu opens that app's data folder in Files, matching upstream LiveContainer. Tap path: **My Apps > three dots > Open Data Folder**.
- **Clearer Home Screen toggle**: the Settings/Guardian toggle is now labeled **Ask to add new apps to Home Screen** (same setting, still on by default).
- **Website to JSON is now visible in Sources**: a **Website to JSON** card sits under the Sources header — no more hidden fallback. Tap path: **Sources > Convert Website > paste link > Convert & Add**. A bare domain works (for example `iosgods.com`, no https:// needed), as do direct .ipa links, GitHub repos, and source URLs. The sheet has a Paste button, progress state, and honest errors; a site that cannot be converted is not added as a broken source. **Manage Sources** (top-right) still adds/removes source URLs directly, and its wording now mentions website conversion too.
- **Each source has its own page**: Sources home now lists one card per source (icon, name, app count, loading/error state) instead of one mixed app grid. Tap path: **Sources > tap a source > only that source's apps**, with search and category chips scoped to that source; the **< Sources** button returns to the source list. Each source card's three-dot/long-press menu has Open Source, Refresh Source, Copy Source URL, and Remove Source (with confirmation). Converted website sources each appear as their own card/page.
- **Direct Home Screen launch**: tapping a guest app's Home Screen icon now shows only a brief opening screen (guest icon + "Opening…") while the app launches automatically — no My Apps screen, no sidebar, no extra tap. Guest apps run inside Neko Loader, so the host still runs underneath; what is gone is the visible Neko Loader UI flash. If launch fails, the opening screen dismisses and the error shows in My Apps.
- **LocalDevVPN no longer auto-opens**: opening Neko Loader (or Wi-Fi connecting) no longer jumps into LocalDevVPN. Daily refresh runs through the Shortcuts automation, which connects LocalDevVPN itself, or manually from **Guardian > Connect LocalDevVPN + Refresh** / **Refresh Now**. The Guardian auto toggle was removed because there is no automatic in-app trigger anymore; Guardian now shows status, due/expiry, and the refresh log.
- Menu order is now: Open, Open in Multitask, App Settings, Add to Home Screen, Copy Launch URL, Open Data Folder (when available), then the red Uninstall (still asks for confirmation, still hidden for shared apps). Hidden apps get the same fixed menu, and long-press shows the same options.

## Kept from v1.6

- Bigger 44-point three-dot button with clear filled menu icons, and red Uninstall with confirmation.
- Preview-matched iridescent background, Doto dot-matrix display font, profile button, Guardian automation center, and smoother page switching.
- Own Neko UI with the real Neko Loader logo, Sources website catalog, in-app refresh, and the automatic Home Screen prompt after a fresh install (Settings/Guardian "Ask to add new apps to Home Screen" toggle, same setting).
- All guest apps/data preserved on upgrade (same bundle ID). Install over v1.6.0; do not delete the app first.

## Honest limits

- **iOSGods / iosBoom / TryPlus tested honestly**: pasting `iosgods.com`, `app.iosgods.com`, `iosboom.com`, `iosboom.com/ipa-library`, or `tryipa.com` into Website to JSON was tested against their public pages. All three keep installable downloads behind an account/membership (iOSGods account/App+/ViP, iosBoom/TryPlus plans), and their public pages expose no public installable .ipa download URLs, so no installable repo JSON could be built from them. The app now says exactly that in the sheet instead of adding an empty source. Nothing is bypassed; signing in yourself in the built-in browser still lets tapped IPA downloads be detected. These sites are not pre-installed as sources — add any site yourself via Sources > Website to JSON.
- iOS does not allow silent Home Screen pinning: each shortcut still needs you to allow and install its profile in Settings. The shortcut launches the guest app through Neko Loader.
- Free Apple ID signing still expires after 7 days; daily auto-refresh needs the one-time Shortcuts automation described in the Guardian screen.
- Uninstall permanently deletes the selected guest app and its data; there is no undo.

Unofficial fork of LiveContainer + SideStore, AGPL-3.0. Not endorsed by the upstream projects.
