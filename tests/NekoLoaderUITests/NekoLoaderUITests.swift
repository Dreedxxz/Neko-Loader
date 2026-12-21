import XCTest

/// Neko Loader UI smoke tests.
///
/// Runs in the iOS Simulator on a macOS GitHub Actions runner
/// (.github/workflows/ui-test.yml). The app under test is the real
/// patched build; the only CI-only change is a seed hook injected by
/// tests/add_uitest_target.py that creates one fake guest app card
/// ("Test Guest") and one local test source ("Neko Test Source")
/// when NEKO_UI_TEST_SEED=1, so menus and per-source pages have
/// something to tap. That hook is never in the release IPA.
///
/// What this proves: screens render, sidebar navigation works,
/// three-dot/long-press menus open, App Settings opens, the
/// Website to JSON sheet opens, per-source pages open and go back,
/// Guardian/Settings render, Settings rows navigate, Local User
/// opens the profile sheet.
/// What it cannot prove: guest app launch, SideStore refresh,
/// LocalDevVPN, Home Screen webclip profile install, or real
/// iPadOS device behavior. The iPad remains final proof for those.
final class NekoLoaderUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchEnvironment["NEKO_UI_TEST_SEED"] = "1"
        try launchWithRetry()
    }

    /// Run 50789693611: the app "crashed" at launch with
    /// "Failed to get background assertion for target app with
    /// pid 0" while simctl recordVideo was running — the same
    /// build/test launched and tapped through fine in run
    /// 50785642535 without recording. That assertion is a known
    /// XCUITest/simulator launch flake (the app process never
    /// gets a pid), not an app-code crash: no crash report, and
    /// failure lands at t=0.19s before any seed timer fires.
    /// Retry the launch up to 3 times; the non-strict expected
    /// failure absorbs the flake's recorded failure, and the
    /// state assertion after the loop still fails the test for
    /// real if the app never reaches the foreground.
    private func launchWithRetry() throws {
        for attempt in 1...3 {
            let options = XCTExpectedFailure.Options()
            options.isStrict = false
            XCTExpectFailure(
                "Simulator launch assertion flake (attempt \(attempt))",
                options: options
            ) {
                app.launch()
            }
            if app.wait(for: .runningForeground, timeout: 20) {
                print("App launched on attempt \(attempt)")
                return
            }
            print("Launch attempt \(attempt) did not reach foreground "
                  + "(state \(app.state.rawValue)); retrying")
            app.terminate()
            Thread.sleep(forTimeInterval: 3)
        }
        // Fail fast: run 50801686715 burned 347s asserting on an
        // app that never launched. Throwing in setUp aborts the
        // test immediately with the real cause.
        throw NSError(
            domain: "NekoLoaderUITests", code: 1,
            userInfo: [NSLocalizedDescriptionKey:
                "App never reached foreground after 3 launches "
                + "(state \(app.state.rawValue))"])
    }

    // MARK: - Helpers

    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @discardableResult
    private func waitFor(_ element: XCUIElement, _ label: String,
                         timeout: TimeInterval = 20) -> Bool {
        let ok = element.waitForExistence(timeout: timeout)
        XCTAssertTrue(ok, "Missing element: \(label)")
        return ok
    }

    private func tapButton(_ label: String, timeout: TimeInterval = 20) {
        let button = app.buttons[label].firstMatch
        if waitFor(button, "button \(label)", timeout: timeout) {
            XCTAssertTrue(button.isHittable, "Button not hittable: \(label)")
            button.tap()
        }
    }

    private func tapSidebar(_ label: String) {
        // Sidebar (iPad) and bottom bar (compact) both expose the
        // tab name as a button label.
        tapButton(label)
    }

    private func dismissMenu() {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
        Thread.sleep(forTimeInterval: 0.6)
    }

    // MARK: - Smoke flow

    func testSmokeFlow() throws {
        // --- Install feedback card: installing -> installed ---
        // (Simulated state via the seed hook; a real guest install
        // cannot sign/run in the simulator.)
        // Poll for EITHER phase: run 50785642535 missed the card by
        // waiting sequentially — installing window (seed 2s->16s)
        // and the success card's 10s auto-dismiss both expired
        // during fixed waits. Polling catches whichever phase is
        // on screen first.
        let installing = app.staticTexts["Installing Test Guest"].firstMatch
        let installed = app.staticTexts["Installed Test Guest"].firstMatch
        var sawInstalling = false
        var sawInstalled = false
        let cardDeadline = Date().addingTimeInterval(35)
        while Date() < cardDeadline && !sawInstalled {
            if installing.exists && !sawInstalling {
                sawInstalling = true
                let stageShown =
                    app.staticTexts["Extracting IPA…"].firstMatch.exists
                    || app.staticTexts["Signing app…"].firstMatch.exists
                    || app.staticTexts["Preparing…"].firstMatch.exists
                XCTAssertTrue(stageShown, "install stage text missing")
                screenshot("00a-InstallProgress")
            }
            if installed.exists { sawInstalled = true; break }
            Thread.sleep(forTimeInterval: 0.5)
        }
        XCTAssertTrue(sawInstalling || sawInstalled,
                      "install feedback card never appeared")
        XCTAssertTrue(sawInstalled, "seed install finished card missing")
        if sawInstalled {
            screenshot("00b-InstalledSuccess")
            tapButton("Dismiss")
        }

        // --- My Apps renders with the seeded guest card ---
        waitFor(app.staticTexts["My Apps"].firstMatch, "My Apps heading")
        waitFor(app.staticTexts["Test Guest"].firstMatch, "seeded guest card")
        screenshot("01-MyApps")

        // --- Three-dot menu opens with every action ---
        tapButton("App options for Test Guest")
        for label in ["Open", "App Settings", "Add to Home Screen",
                      "Copy Launch URL", "Uninstall"] {
            waitFor(app.buttons[label].firstMatch, "menu item \(label)", timeout: 8)
        }
        // Present on iOS 16+; assert presence only, never tap
        // (guest launch cannot run in the simulator).
        waitFor(app.buttons["Open in Multitask"].firstMatch,
                "menu item Open in Multitask", timeout: 8)
        // Open Data Folder only shows with a selected container,
        // which the seeded guest may not have; presence is optional.
        print("Open Data Folder present: "
              + "\(app.buttons["Open Data Folder"].firstMatch.exists)")
        screenshot("02-ThreeDotMenu")

        // --- App Settings actually opens (v1.6 dead-button regression) ---
        tapButton("App Settings", timeout: 8)
        let settingsOpened = app.staticTexts["com.neko.testguest"].firstMatch
            .waitForExistence(timeout: 15)
            || app.navigationBars.firstMatch.waitForExistence(timeout: 5)
        XCTAssertTrue(settingsOpened, "App Settings screen did not open")
        screenshot("03-AppSettings")
        // Back to My Apps.
        if app.navigationBars.buttons.firstMatch.exists {
            app.navigationBars.buttons.firstMatch.tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.5))
                .press(forDuration: 0.05,
                       thenDragTo: app.coordinate(
                           withNormalizedOffset: CGVector(dx: 0.6, dy: 0.5)))
        }
        waitFor(app.staticTexts["Test Guest"].firstMatch, "back to My Apps")

        // --- Copy Launch URL gives feedback ---
        tapButton("App options for Test Guest")
        tapButton("Copy Launch URL", timeout: 8)
        if app.alerts.firstMatch.waitForExistence(timeout: 8) {
            screenshot("04-CopyLaunchURL")
            app.alerts.buttons["OK"].firstMatch.tap()
        } else {
            XCTFail("Copy Launch URL produced no confirmation alert")
        }

        // --- Add to Home Screen entry point (icon-style selector) ---
        // Tap through to the selector alert and cancel; the actual
        // webclip profile install is iOS Settings territory and
        // cannot complete in the simulator.
        tapButton("App options for Test Guest")
        tapButton("Add to Home Screen", timeout: 8)
        if app.alerts.firstMatch.waitForExistence(timeout: 10) {
            screenshot("04b-AddToHomeScreenSelector")
            let cancel = app.alerts.buttons["Cancel"].firstMatch
            if cancel.exists { cancel.tap() }
        } else if app.buttons["Done"].firstMatch
            .waitForExistence(timeout: 5) {
            // Safari profile cover appeared directly; close it.
            screenshot("04b-AddToHomeScreenCover")
            app.buttons["Done"].firstMatch.tap()
        } else {
            XCTFail("Add to Home Screen produced no selector or cover")
        }
        waitFor(app.staticTexts["Test Guest"].firstMatch,
                "back to My Apps after Add to Home Screen cancel")

        // --- Long-press menu opens the same actions ---
        let card = app.staticTexts["Test Guest"].firstMatch
        card.press(forDuration: 1.2)
        if app.buttons["App Settings"].firstMatch.waitForExistence(timeout: 8) {
            screenshot("05-LongPressMenu")
            dismissMenu()
        } else {
            XCTFail("Long-press context menu did not open")
        }

        // --- Sources: Website to JSON is visible and opens ---
        tapSidebar("Sources")
        waitFor(app.buttons["Manage Sources"].firstMatch,
                "Manage Sources button")
        waitFor(app.staticTexts["Website to JSON"].firstMatch,
                "Website to JSON card")
        screenshot("06-Sources")
        tapButton("Convert Website")
        waitFor(app.textFields["https://example.com"].firstMatch,
                "Website to JSON URL field")
        waitFor(app.buttons["Convert & Add"].firstMatch, "Convert & Add button")
        waitFor(app.buttons["Paste"].firstMatch, "Paste button")
        screenshot("07-WebsiteToJSON")
        // Type a bare domain like Dreedxxz would paste. Convert is
        // NOT tapped: conversion needs the live network and those
        // sites are account-gated; field entry is what we prove.
        let urlField = app.textFields["https://example.com"].firstMatch
        urlField.tap()
        urlField.typeText("iosgods.com")
        XCTAssertEqual(urlField.value as? String, "iosgods.com",
                       "URL field did not accept typed domain")
        screenshot("07b-WebsiteToJSONTyped")
        tapButton("Close")

        // --- Per-source page: seeded source, only its apps, back ---
        waitFor(app.staticTexts["Neko Test Source"].firstMatch,
                "seeded source card")
        app.staticTexts["Neko Test Source"].firstMatch.tap()
        waitFor(app.staticTexts["Catalog Test App"].firstMatch,
                "catalog app on source page")
        screenshot("08-SourcePage")
        tapButton("Sources") // custom back button on the source page
        waitFor(app.staticTexts["Website to JSON"].firstMatch,
                "back to Sources home")

        // --- Guardian renders, manual buttons present ---
        tapSidebar("Guardian")
        waitFor(app.staticTexts["Auto-Refresh Guardian"].firstMatch,
                "Guardian heading")
        waitFor(app.buttons["Connect LocalDevVPN + Refresh"].firstMatch,
                "manual connect button")
        // Presence only: tapping refresh/VPN in the simulator would
        // test SideStore/LocalDevVPN, which do not exist here.
        waitFor(app.buttons["Refresh Now"].firstMatch,
                "Refresh Now button")
        screenshot("09-Guardian")

        // --- Settings renders and a row navigates ---
        tapSidebar("Settings")
        waitFor(app.staticTexts["Customize Neko Loader"].firstMatch,
                "Settings heading")
        screenshot("10-Settings")
        for row in ["Appearance", "Health Check", "Storage",
                    "Multitasking", "Advanced Settings"] {
            let rowButton = app.buttons[row].firstMatch
            var scrolls = 0
            while !rowButton.isHittable && scrolls < 4 {
                app.swipeUp()
                scrolls += 1
                Thread.sleep(forTimeInterval: 0.5)
            }
            if rowButton.waitForExistence(timeout: 5) && rowButton.isHittable {
                rowButton.tap()
                Thread.sleep(forTimeInterval: 1.0)
                screenshot("11-Settings-\(row.replacingOccurrences(of: " ", with: ""))")
                if app.navigationBars.buttons.firstMatch.exists {
                    app.navigationBars.buttons.firstMatch.tap()
                    Thread.sleep(forTimeInterval: 0.6)
                }
            } else {
                XCTFail("Settings row not reachable: \(row)")
            }
        }
        waitFor(app.staticTexts["Customize Neko Loader"].firstMatch,
                "back to Settings home")

        // --- Local User opens the profile sheet (iPad sidebar) ---
        let localUser = app.buttons.containing(
            NSPredicate(format: "label CONTAINS 'Local User'")).firstMatch
        if localUser.waitForExistence(timeout: 8) {
            localUser.tap()
            waitFor(app.staticTexts["Profile"].firstMatch, "Profile sheet")
            screenshot("12-Profile")
        } else {
            // Compact layout has no sidebar footer; not a failure.
            print("Local User button not present (compact layout), skipped")
        }

        // --- App is still alive at the end ---
        XCTAssertEqual(app.state, .runningForeground,
                       "App is not running in foreground at end of smoke flow")
    }
}
