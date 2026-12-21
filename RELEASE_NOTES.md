# Neko Loader v1.7.2

Beautiful install feedback: you can now see an IPA downloading and installing, and you get a clear message when it is done.

## What's new

- **Floating Liquid Glass install card**: installing an IPA now shows a glass card at the bottom of the screen (over any tab) with the app icon inside a rotating gradient ring, a shimmering cyan/violet/pink progress bar, a big dot-matrix percentage, and the current stage — **Downloading IPA…** (with downloaded size and a Cancel button), **Extracting IPA…**, **Signing app…**, then **Finishing up…**. It replaces the invisible navigation-bar progress (the own UI hides the navigation bar, which is why installs looked like nothing was happening) and the stock download alert.
- **Clear Installed message**: when the install finishes, the card turns into an animated green checkmark with **Installed <AppName>** (or **Updated <AppName>** when replacing an existing guest app), an **Open** button, an **Add to Home Screen** button on fresh installs (when that Settings toggle is on — this replaces the old separate prompt, so there is one clear signal), and **Dismiss**. It auto-dismisses after 10 seconds if untouched.
- **Clear failure message**: if an install fails, a red/orange glass card shows **Install failed** with the actual error and a Dismiss button, instead of a bare alert or silence. Signing warnings are shown on the Installed card. Cancelling a download or the replace prompt dismisses the card cleanly — no stuck progress.
- **Tap path**: **My Apps > Install IPA** (or install from Sources / a link) > watch the install card > **Installed** message > **Open**.

## Kept from v1.7.1

- Button-audit fixes: Hidden Apps unlock card, back buttons on pushed screens, no silent menu failures, refresh watchdog, honest Guardian schedule label.
- Fixed My Apps three-dot/long-press menu, per-source pages, visible Website to JSON, direct Home Screen launch opening screen.
- LocalDevVPN no longer auto-opens on launch; manual Guardian refresh and the Shortcuts automation handler remain.
- All guest apps/data preserved on upgrade (same bundle ID). Install over v1.7.1; do not delete the app first.

## Honest limits

- The simulator UI test asserts the install card's installing and installed states with a simulated install; a real guest install (signing/entitlements) still needs your iPad to prove. If the card does not appear or move on your device, send a screenshot/video.
- iOSGods / iosBoom / TryPlus downloads remain account/membership-gated with no public installable .ipa URLs, so Website to JSON still cannot build an installable repo JSON from their public pages. Nothing is bypassed.
- iOS does not allow silent Home Screen pinning: each shortcut still needs you to allow and install its profile in Settings.
- Free Apple ID signing still expires after 7 days; daily auto-refresh needs the one-time Shortcuts automation described in the Guardian screen.
- Uninstall permanently deletes the selected guest app and its data; there is no undo.

Unofficial fork of LiveContainer + SideStore, AGPL-3.0. Not endorsed by the upstream projects.
