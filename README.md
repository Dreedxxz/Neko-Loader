<p align="center">
  <img src="assets/banner.png" alt="Neko Loader" width="100%">
</p>

<p align="center">
  <strong>Many apps. One loader.</strong><br>
  An unofficial LiveContainer + SideStore fork for iPhone and iPad, by Dreedxxz.
</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-iOS%20%7C%20iPadOS-blue">
  <img alt="License" src="https://img.shields.io/badge/license-AGPL--3.0-purple">
  <img alt="Release" src="https://img.shields.io/badge/release-v1.7.2-green">
</p>

> **Status:** v1.7.2 — beautiful install feedback on top of v1.7.1: a floating Liquid Glass
> install card (downloading / extracting / signing stages, animated progress) and a clear
> Installed message with Open / Add to Home Screen, plus the preview-matched Liquid Glass UI,
> in-app refresh, and fixed My Apps menu for the iPad 9th generation. The images below are
> design previews, not screenshots.

## What is Neko Loader?

Neko Loader is a rebranded fork of
[LiveContainer](https://github.com/LiveContainer/LiveContainer) with
[SideStore](https://github.com/SideStore/SideStore) built in. It runs other
apps ("guest apps") inside one host app, so a free Apple ID is no longer
limited to only a few sideloaded apps on the device.

It is an **unofficial fork**. It is not affiliated with or endorsed by the
LiveContainer, SideStore, or LocalDevVPN projects.

## Features

- **Practically unlimited guest apps** — install far more than the usual
  free-account limit. The real limit is your device storage.
- **Multiple versions and data containers** — keep separate copies of an
  app with separate data.
- **IPA import** — add `.ipa` files from the Files app, share sheet, or a
  direct link. A floating Liquid Glass install card shows the download /
  extracting / signing progress with percentage and stage, then an
  **Installed** message with **Open** and **Add to Home Screen** buttons
  (or a clear failure message with the error).
- **Sources (JSON catalogs)** — add AltStore/SideStore-format source JSON
  URLs, browse the catalog, search, and install or update apps from it.
- **Website to JSON** — tap **Convert Website** on the Website to JSON
  card in Sources, paste a public IPA website (a bare domain like
  `iosgods.com` works), direct .ipa link, GitHub repo, or source URL,
  then **Convert & Add**; Neko Loader converts it into a native catalog
  when possible. Sites that keep downloads behind an account, VIP,
  captcha, or paywall (tested: iOSGods, iosBoom, TryPlus) cannot be
  converted from their public pages and show a clear message instead
  of an empty source. Nothing is bypassed. It detects source
  JSON, direct `.ipa` links, RSS/API/sitemap feeds, GitHub releases, and
  public HTML catalog/download links, then refreshes by re-scanning. Sites
  behind login, captcha, paywalls, or JavaScript-only catalogs cannot be
  converted automatically; use the built-in browser instead. Nothing is
  bypassed.
- **Home Screen shortcuts** — after a guest app installs, the Installed
  card offers to add its real icon and name to the Home Screen;
  tapping it opens that app directly. You can also add any installed app
  later from **My Apps > three dots > Add to Home Screen** (or long-press
  the card), and copy its direct-launch link with **Copy Launch URL**.
  Tapping a Home Screen icon shows only a brief opening screen while
  the guest app launches — no My Apps UI flash (the host still runs
  underneath, since guest apps live inside Neko Loader).
  iOS asks for one **Add**/profile confirmation per shortcut; silent
  pinning is not possible on iOS.
- **Liquid Glass design** — light iridescent glass with cyan/violet/pink
  glow matching the design preview: glass sidebar with the Neko Loader logo,
  centered app and catalog cards, an Auto-Refresh Guardian screen, and
  preview-style Settings rows. Static gradients only, no live blur, so it
  stays smooth on older iPads.
- **In-app refresh** — Refresh runs the built-in SideStore refresh intent
  directly inside Neko Loader (iOS 17+) with progress and result in the
  Guardian screen, over Wi-Fi with LocalDevVPN connected (see below).
- **Storage and data management** — see what each guest app uses and manage
  its data containers.

## Design previews

These are design previews, not screenshots. App names and data shown are
samples.

![Sources design preview](assets/preview-sources.jpg)

![Library, refresh, and app details design preview](assets/preview-library.jpg)

## Honest limits

Please read these before installing. They come from iOS and free-account
signing, and no fork can remove them.

- **7-day expiry with a free Apple ID.** Apps signed with a free Apple ID
  expire after 7 days. Refreshing before expiry resets the timer; it does
  not remove the limit. A paid Apple Developer account signs for longer.
- **LocalDevVPN is a separate app.** Refresh works over Wi-Fi through
  [LocalDevVPN](https://github.com/jkcoxson/LocalDevVPN), which must be
  installed and connected separately. It cannot be bundled into Neko Loader
  under free-account signing.
- **First install needs a computer.** The first install and pairing file
  setup are done from a computer (for example with iloader), plus Trust and
  Developer Mode steps on the device. After that, refresh can be done on
  the device.
- **Guest apps are not fully separate apps.** They run inside Neko Loader
  and share its entitlements and sandbox. Widgets, app extensions, and
  remote push notifications generally do not work for guest apps, and some
  apps may not run correctly or at all.
- **Home Screen shortcuts are shortcuts.** They launch the guest app through
  Neko Loader, and each one needs one **Add** confirmation in iOS.

## Planned

Planned for later versions, not promised in the first release:

- Auto-refresh guardian with expiry countdown and guided Shortcuts
  automation setup
- Health check for Wi-Fi, pairing file, certificate, and expiry
- Backup and restore of guest apps, data, sources, and settings
- Library organizer (favorites and folders)
- Version rollback while keeping app data
- Exportable diagnostic logs

## Install

Download `NekoLoader+SideStore.ipa` from the
[latest release](https://github.com/Dreedxxz/Neko-Loader/releases/latest).
The IPA is unsigned and must be signed with your own Apple ID at install
time, the same way as upstream LiveContainer + SideStore (for example with
iloader from a computer, then Trust and Developer Mode on the device, and
place the pairing file).

Neko Loader keeps the upstream bundle ID, so installing it over an existing
LiveContainer with the same Apple ID/team is an in-place upgrade that
preserves guest apps and data. Do not delete the existing app first.

Refresh path: connect Wi-Fi and LocalDevVPN, open Neko Loader, and tap
Refresh Now in Guardian (or Connect LocalDevVPN + Refresh). LocalDevVPN
no longer opens automatically when Neko Loader launches. For daily
auto-refresh, create a Shortcuts automation that connects LocalDevVPN,
waits, runs Refresh All Apps (or opens `livecontainer://neko-refresh`),
then disconnects.

## Credits and license

Neko Loader is based on the work of:

- [LiveContainer](https://github.com/LiveContainer/LiveContainer) — the
  guest-app container this fork is built on
- [SideStore](https://github.com/SideStore/SideStore) — the built-in
  signing and refresh engine
- [LocalDevVPN](https://github.com/jkcoxson/LocalDevVPN) — the separate
  companion app used for on-device refresh

All credit for the underlying technology goes to those projects and their
contributors. Please support and report upstream bugs to them; report
Neko Loader branding and fork-specific issues here.

Neko Loader is free software under the
[GNU Affero General Public License v3.0](LICENSE), the same license as
upstream. The corresponding source code is available in this repository.

---

<p align="center">Neko Loader by Dreedxxz</p>
