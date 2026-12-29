import XCTest

struct LoginScreen: Screen {
    let app: XCUIApplication

    var root: XCUIElement { usernameField }
    var usernameField: XCUIElement { app.textFields[AccessibilityID.Login.usernameField] }
    var passwordField: XCUIElement { app.secureTextFields[AccessibilityID.Login.passwordField] }
    var submitButton: XCUIElement { app.buttons[AccessibilityID.Login.submitButton] }
    var errorMessage: XCUIElement { app.staticTexts[AccessibilityID.Login.errorMessage] }

    /// Fills in the form and submits it. Empty values leave the field untouched.
    func signIn(username: String, password: String) {
        type(username, into: usernameField)
        type(password, into: passwordField)
        submitButton.waitToAppear().tap()
    }

    @discardableResult
    func signInAsTestAccount() -> TodoListScreen {
        signIn(username: TestAccount.username, password: TestAccount.password)
        return TodoListScreen(app: app)
    }

    private func type(_ text: String, into field: XCUIElement) {
        guard !text.isEmpty else { return }
        field.waitToAppear().tap()
        field.typeText(text)
    }
}
