# Neko Loader UI smoke test

Automated tap-through test so dead buttons are caught before
delivery, not on the iPad.

## What runs

`.github/workflows/ui-test.yml` on a macOS runner (the only place an
iOS Simulator can run; the dev VM is Linux and Eldridge is Windows):

1. Clones the pinned LiveContainer upstream and applies the same
   Neko patches as the release build.
2. `tests/add_uitest_target.py` adds an XCUITest target
   (`NekoLoaderUITests`) and an env-gated seed hook. CI only — the
   release workflow never runs this script, so neither the test
   target nor the seed hook is in the shipped IPA.
3. Boots an iPad simulator, builds for testing with signing
   disabled, and runs `tests/NekoLoaderUITests/NekoLoaderUITests.swift`.
   The seed creates one fake guest card ("Test Guest") and one
   local test source ("Neko Test Source") so menus and per-source
   pages have something to tap.
4. The simulator screen is recorded for the whole tap-through
   (`xcrun simctl io recordVideo`, H.264, downscaled to 720p when
   ffmpeg is available). Screenshots, logs, `recording.mp4` and the
   `.xcresult` bundle are uploaded as the `ui-test-results`
   artifact. The pass/fail summary is committed to
   `tests/last-run/RESULT.md`, and the recording is committed to
   `tests/last-run/recording.mp4` too when it is between 10 KB and
   40 MB (otherwise artifact-only, noted in RESULT.md).

Triggers: pushes touching `patches/**`, the test files, or
`VERSION`, plus manual `workflow_dispatch`. It is separate from the
release workflow — a red UI test never blocks or changes a release,
but it is never hidden either: the job fails and RESULT.md says why.

## What it proves

- The simulated install card shows installing (stage text) then
  Installed, and Dismiss works. The test polls for either phase:
  run 50785642535 missed the card entirely because the seed window
  (installing 1.5s-5s, success auto-dismiss +10s) expired during
  sequential fixed waits. Seed now holds installing 2s-16s.
- My Apps renders; the three-dot menu opens with Open, Open in
  Multitask, App Settings, Add to Home Screen, Copy Launch URL and
  Uninstall (presence asserted for destructive/launch items, never
  tapped); App Settings actually opens (the v1.6 dead-button
  regression) and back works; Copy Launch URL shows its
  confirmation; Add to Home Screen reaches the icon-style selector
  and Cancel returns; the long-press menu opens.
- Sources renders with Manage Sources; the Website to JSON card is
  visible and its sheet opens with URL field, Paste and Convert &
  Add, accepts a typed bare domain (Convert not tapped — live
  network/account-gated sites), and closes; a source card opens
  its own page with only its apps and back works.
- Guardian renders with the manual Connect LocalDevVPN + Refresh
  and Refresh Now buttons (presence only, never tapped); Settings
  renders and the Appearance, Health Check, Storage, Multitasking
  and Advanced Settings rows each navigate and go back; the Local
  User button opens the Profile sheet; the app is still alive in
  the foreground at the end (no crash).
- The screen recording shows all of the above as it happened.

## What it cannot prove

- Guest app launch (needs real device signing/entitlements).
- SideStore refresh, LocalDevVPN, or the Shortcuts automation.
- Home Screen webclip profile install (iOS Settings confirmation).
- Real iPadOS device behavior, performance, or layout on hardware.

The iPad remains final proof for those. A green run means "every
button we can tap in the simulator responded", not "everything
works on device". The recording proves UI behavior in the
simulator only — it is not footage of a real guest launch, refresh
or profile install on hardware.
