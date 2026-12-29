import XCTest

/// A page object. Each screen knows its own elements and the actions a person can take on it.
/// Steps talk to screens; screens talk to XCUIElement. Feature files never see either.
protocol Screen {
    var app: XCUIApplication { get }
    /// The element that proves this screen is on display.
    var root: XCUIElement { get }
}

extension Screen {
    var isDisplayed: Bool { root.waitForExistence(timeout: Timeout.standard) }

    /// Waits for the screen and returns it, so calls can chain.
    @discardableResult
    func waitUntilDisplayed(file: StaticString = #filePath, line: UInt = #line) -> Self {
        root.waitToAppear(file: file, line: line)
        return self
    }

    func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }
}
