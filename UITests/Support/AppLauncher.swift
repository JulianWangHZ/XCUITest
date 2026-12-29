import XCTest

struct LaunchOptions {
    var resetData = true
    var loggedIn = false

    static let freshInstall = LaunchOptions()
    static let signedIn = LaunchOptions(resetData: true, loggedIn: true)
}

/// Builds and starts XCUIApplication with the launch arguments the app understands.
enum AppLauncher {
    /// Keeps system strings (such as the swipe "Delete" button) in English on any simulator.
    private static let localeArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]

    static func arguments(for options: LaunchOptions) -> [String] {
        var arguments = [LaunchArgument.uiTesting] + localeArguments
        if options.resetData { arguments.append(LaunchArgument.resetData) }
        if options.loggedIn { arguments.append(LaunchArgument.loggedIn) }
        return arguments
    }

    static func launch(_ options: LaunchOptions) -> XCUIApplication {
        let app = XCUIApplication(bundleIdentifier: AppContract.bundleIdentifier)
        app.launchArguments = arguments(for: options)
        app.launch()
        return app
    }
}
