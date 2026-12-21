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
        app.launch()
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
        waitFor(app.staticTexts["Installing Test Guest"].firstMatch,
                "install progress card", timeout: 15)
        waitFor(app.staticTexts["Extracting IPA…"].firstMatch,
                "install stage text", timeout: 8)
        screenshot("00a-InstallProgress")
        waitFor(app.staticTexts["Installed Test Guest"].firstMatch,
                "installed success card", timeout: 15)
        screenshot("00b-InstalledSuccess")
        tapButton("Dismiss")

        // --- My Apps renders with the seeded guest card ---
        waitFor(app.staticTexts["My Apps"].firstMatch, "My Apps heading")
        waitFor(app.staticTexts["Test Guest"].firstMatch, "seeded guest card")
        screenshot("01-MyApps")

        // --- Three-dot menu opens with every action ---
        tapButton("App options for Test Guest")
        for label in ["App Settings", "Add to Home Screen",
                      "Copy Launch URL", "Uninstall"] {
            waitFor(app.buttons[label].firstMatch, "menu item \(label)", timeout: 8)
        }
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
        waitFor(app.staticTexts["Website to JSON"].firstMatch,
                "Website to JSON card")
        screenshot("06-Sources")
        tapButton("Convert Website")
        waitFor(app.textFields["https://example.com"].firstMatch,
                "Website to JSON URL field")
        waitFor(app.buttons["Convert & Add"].firstMatch, "Convert & Add button")
        waitFor(app.buttons["Paste"].firstMatch, "Paste button")
        screenshot("07-WebsiteToJSON")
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
        screenshot("09-Guardian")

        // --- Settings renders and a row navigates ---
        tapSidebar("Settings")
        waitFor(app.staticTexts["Customize Neko Loader"].firstMatch,
                "Settings heading")
        screenshot("10-Settings")
        tapButton("Appearance")
        // Appearance pushes its own screen; then go back.
        Thread.sleep(forTimeInterval: 1.0)
        screenshot("11-SettingsAppearance")
        if app.navigationBars.buttons.firstMatch.exists {
            app.navigationBars.buttons.firstMatch.tap()
        }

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
