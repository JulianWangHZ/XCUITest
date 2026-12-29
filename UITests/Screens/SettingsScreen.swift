import XCTest

struct SettingsScreen: Screen {
    let app: XCUIApplication

    var root: XCUIElement { app.buttons[AccessibilityID.Settings.logoutButton] }
    var hideCompletedToggle: XCUIElement { app.switches[AccessibilityID.Settings.hideCompletedToggle] }
    var logoutButton: XCUIElement { app.buttons[AccessibilityID.Settings.logoutButton] }

    var isHidingCompleted: Bool {
        (hideCompletedToggle.waitToAppear().value as? String) == "1"
    }

    func setHideCompleted(_ enabled: Bool) {
        guard isHidingCompleted != enabled else { return }
        tapSwitch(hideCompletedToggle)
        XCTAssertTrue(hideCompletedToggle.waitForValue(enabled ? "1" : "0"),
                      "Hide-completed switch did not change to \(enabled)")
    }

    @discardableResult
    func logout() -> LoginScreen {
        logoutButton.waitToAppear().tap()
        return LoginScreen(app: app)
    }

    @discardableResult
    func goBack() -> TodoListScreen {
        app.navigationBars.buttons.element(boundBy: 0).waitToAppear().tap()
        return TodoListScreen(app: app).waitUntilDisplayed()
    }

    /// A SwiftUI Toggle's element spans the whole row; tapping its centre hits the label,
    /// so the tap goes to the inner switch, or to the row's trailing edge when there is none.
    private func tapSwitch(_ toggle: XCUIElement) {
        let innerSwitch = toggle.switches.firstMatch
        if innerSwitch.exists {
            innerSwitch.tap()
        } else {
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        }
    }
}
