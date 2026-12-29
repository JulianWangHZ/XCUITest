import Foundation

/// What the tests know about TodoLite from the outside: its bundle ID, its launch arguments
/// and its accessibility identifiers. Keep these values the same as the app's.
enum AppContract {
    static let bundleIdentifier = "app.todolite.TodoLite"
}

enum AccessibilityID {
    enum Login {
        static let screen = "login.screen"
        static let usernameField = "login.usernameField"
        static let passwordField = "login.passwordField"
        static let submitButton = "login.submitButton"
        static let errorMessage = "login.errorMessage"
    }

    enum TodoList {
        static let screen = "todoList.screen"
        static let newTitleField = "todoList.newTitleField"
        static let addButton = "todoList.addButton"
        static let emptyState = "todoList.emptyState"
        static let settingsButton = "todoList.settingsButton"
        static let rowPrefix = "todoList.row."

        static func row(_ title: String) -> String { rowPrefix + title }
    }

    enum Settings {
        static let screen = "settings.screen"
        static let hideCompletedToggle = "settings.hideCompletedToggle"
        static let usernameLabel = "settings.usernameLabel"
        static let logoutButton = "settings.logoutButton"
    }
}

/// Launch arguments TodoLite understands.
enum LaunchArgument {
    /// Disables animations so UI tests run faster and steadier.
    static let uiTesting = "-uiTesting"
    /// Wipes saved todos, settings and the login session before the first screen appears.
    static let resetData = "-resetData"
    /// Starts with the test account already signed in.
    static let loggedIn = "-loggedIn"
}

/// Values shown to a test reader in accessibilityValue.
enum TodoStateValue {
    static let done = "done"
    static let open = "open"
}
