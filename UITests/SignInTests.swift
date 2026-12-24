import XCTest

/// Walks through the app against a real server with data in it. Set METRIX_TEST_SERVER, METRIX_TEST_EMAIL and
/// METRIX_TEST_PASSWORD, and METRIX_TEST_APP to the name of an app with events and errors (each prefixed with TEST_RUNNER_ when passed to xcodebuild).
final class SignInTests: XCTestCase {
    @MainActor
    func testSignsInOnceShowsEveryTabAndEditsAnApp() throws {
        continueAfterFailure = false
        let environment = ProcessInfo.processInfo.environment
        guard let server = environment["METRIX_TEST_SERVER"], let email = environment["METRIX_TEST_EMAIL"],
              let password = environment["METRIX_TEST_PASSWORD"], let appName = environment["METRIX_TEST_APP"]
        else { throw XCTSkip("No test server given") }

        let app = XCUIApplication()
        // Overrides the app chosen in an earlier run, so it starts on one with events.
        app.launchArguments = ["-selectedAppID", "none"]
        app.launch()
        if !app.buttons["signIn"].waitForExistence(timeout: 5) {
            signOut(app)
        }
        type(server, into: app.textFields["server"])
        type(email, into: app.textFields["email"])
        type(password, into: app.secureTextFields["password"])
        snap("sign-in")
        app.secureTextFields["password"].typeText("\n")

        XCTAssert(app.staticTexts["Median Session"].waitForExistence(timeout: 20))
        // iOS may offer to save the password, over the app.
        let notNow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Not Now"]
        if notNow.waitForExistence(timeout: 3) { notNow.tap() }

        // The sign-in outlives the process.
        app.terminate()
        app.launch()
        XCTAssert(app.staticTexts["Median Session"].waitForExistence(timeout: 20))
        sleep(2)
        snap("dashboard")
        app.swipeUp()
        sleep(1)
        snap("dashboard-lower")
        app.buttons["Event Properties"].firstMatch.tap()
        sleep(2)
        snap("properties")

        for tab in ["Live", "Sessions", "Errors"] {
            app.buttons[tab].firstMatch.tap()
            sleep(2)
            snap(tab.lowercased())
        }
        app.buttons.containing(NSPredicate(format: "label CONTAINS 'Error'")).matching(NSPredicate(format: "label CONTAINS 'ago'")).firstMatch.tap()
        XCTAssert(app.buttons["Session"].waitForExistence(timeout: 5))
        snap("error-detail")
        app.buttons["Session"].firstMatch.tap()
        XCTAssert(app.staticTexts["Started"].waitForExistence(timeout: 10))
        snap("session-detail")
        app.buttons["Dashboard"].firstMatch.tap()
        app.navigationBars.buttons["BackButton"].firstMatch.tap()
        editAnApp(app, original: appName)
        signOut(app)
    }

    /// Creates an app, changes everything about it, and deletes it again.
    @MainActor
    private func editAnApp(_ app: XCUIApplication, original: String) {
        app.navigationBars.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", original)).firstMatch.tap()
        app.buttons["New App"].firstMatch.tap()
        enter("UI Test App", in: app, confirm: "Create")
        XCTAssert(app.navigationBars["UI Test App"].waitForExistence(timeout: 10))

        open("Feature Flags", in: app)
        app.buttons["New Flag"].firstMatch.tap()
        type("dark_mode", into: app.textFields["flagKey"])
        snap("new-flag")
        app.buttons["Save"].firstMatch.tap()
        let flag = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'dark_mode'")).firstMatch
        XCTAssert(flag.waitForExistence(timeout: 10))
        flag.tap()
        let value = app.descendants(matching: .any)["flagValue"].firstMatch
        XCTAssert(value.waitForExistence(timeout: 5))
        value.tap()
        // Lands before or after the old text, depending on where the tap put the cursor.
        value.typeText("ish")
        app.buttons["Save"].firstMatch.tap()
        XCTAssert(app.buttons.matching(NSPredicate(format: "label CONTAINS 'ish'")).firstMatch.waitForExistence(timeout: 10))
        snap("flags")
        flag.swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        XCTAssert(app.staticTexts["No Feature Flags"].waitForExistence(timeout: 10))
        app.navigationBars.buttons["BackButton"].firstMatch.tap()

        open("Manage App", in: app)
        app.buttons["Members"].firstMatch.tap()
        // Whoever creates an app is its admin.
        XCTAssert(app.buttons["Admin"].waitForExistence(timeout: 10))
        app.buttons["Add Member"].firstMatch.tap()
        type("nobody@example.com", into: app.textFields["Email"])
        app.buttons["Add"].firstMatch.tap()
        XCTAssert(app.alerts["Couldn't Save"].waitForExistence(timeout: 10))
        snap("member-refused")
        app.alerts.buttons["OK"].tap()
        app.buttons["Cancel"].firstMatch.tap()
        app.navigationBars.buttons["BackButton"].firstMatch.tap()

        app.buttons["Rename"].firstMatch.tap()
        enter("ish", in: app, confirm: "Rename")
        XCTAssert(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'UI Test Appish'")).firstMatch.waitForExistence(timeout: 10))
        snap("manage")
        app.buttons["Delete App"].firstMatch.tap()
        enter("UI Test Appish", in: app, confirm: "Delete")
        XCTAssert(app.navigationBars[original].waitForExistence(timeout: 10))
    }

    @MainActor
    private func open(_ link: String, in app: XCUIApplication) {
        let button = app.buttons[link].firstMatch
        XCTAssert(button.waitForExistence(timeout: 10))
        if !button.isHittable { app.swipeUp() }
        button.tap()
    }

    @MainActor
    private func enter(_ text: String, in app: XCUIApplication, confirm: String) {
        let field = app.alerts.textFields.firstMatch
        XCTAssert(field.waitForExistence(timeout: 5))
        field.typeText(text)
        app.alerts.buttons[confirm].tap()
    }

    @MainActor
    private func signOut(_ app: XCUIApplication) {
        app.buttons["Settings"].firstMatch.tap()
        XCTAssert(app.buttons["Sign Out"].waitForExistence(timeout: 5))
        snap("settings")
        app.buttons["Sign Out"].firstMatch.tap()
        sleep(1)
        app.buttons.matching(identifier: "Sign Out").allElementsBoundByIndex.last?.tap()
        XCTAssert(app.buttons["signIn"].waitForExistence(timeout: 20))
    }

    @MainActor
    private func type(_ text: String, into field: XCUIElement) {
        field.tap()
        if let old = field.value as? String, !old.isEmpty, old != field.placeholderValue {
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old.count))
        }
        field.typeText(text)
    }

    @MainActor
    private func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
