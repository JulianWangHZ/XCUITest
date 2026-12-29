import XCTest

/// State shared by the steps of one scenario. Reset before every scenario.
final class TestContext {
    static let shared = TestContext()

    private var currentApp: XCUIApplication?

    private init() {}

    /// The app under test. Fails the step when a scenario forgot to launch it.
    var app: XCUIApplication {
        guard let currentApp else {
            XCTFail("App is not launched yet. Start the scenario with a Given step that launches it.")
            return XCUIApplication()
        }
        return currentApp
    }

    func launch(_ options: LaunchOptions) {
        currentApp = AppLauncher.launch(options)
    }

    /// Restarts the app and keeps its saved data, as a person reopening the app would.
    func relaunch() {
        currentApp?.terminate()
        launch(LaunchOptions(resetData: false, loggedIn: false))
    }

    func tearDown() {
        currentApp?.terminate()
        currentApp = nil
    }
}
