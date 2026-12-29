import XCTest

struct TodoListScreen: Screen {
    let app: XCUIApplication

    var root: XCUIElement { app.textFields[AccessibilityID.TodoList.newTitleField] }
    var newTitleField: XCUIElement { app.textFields[AccessibilityID.TodoList.newTitleField] }
    var addButton: XCUIElement { app.buttons[AccessibilityID.TodoList.addButton] }
    var emptyState: XCUIElement { element(AccessibilityID.TodoList.emptyState) }
    var settingsButton: XCUIElement { app.buttons[AccessibilityID.TodoList.settingsButton] }

    func row(_ title: String) -> XCUIElement {
        app.buttons[AccessibilityID.TodoList.row(title)]
    }

    func add(_ title: String) {
        newTitleField.waitToAppear().tap()
        newTitleField.typeText(title)
        addButton.tap()
        row(title).waitToAppear()
    }

    func toggle(_ title: String) {
        row(title).waitToAppear().tap()
    }

    func delete(_ title: String) {
        let target = row(title).waitToAppear()
        target.swipeLeft()
        app.buttons["Delete"].waitToAppear().tap()
    }

    @discardableResult
    func openSettings() -> SettingsScreen {
        settingsButton.waitToAppear().tap()
        return SettingsScreen(app: app).waitUntilDisplayed()
    }
}
