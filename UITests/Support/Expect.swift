import XCTest

/// Assertions shared by all steps. Each one waits first, so steps never need sleeps.
enum Expect {
    static func visible(_ element: XCUIElement, _ description: String,
                        timeout: TimeInterval = Timeout.standard,
                        file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout),
                      "Expected \(description) to be visible", file: file, line: line)
    }

    static func gone(_ element: XCUIElement, _ description: String,
                     timeout: TimeInterval = Timeout.standard,
                     file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitToDisappear(timeout: timeout),
                      "Expected \(description) to be gone", file: file, line: line)
    }

    static func label(of element: XCUIElement, equals expected: String,
                      file: StaticString = #filePath, line: UInt = #line) {
        element.waitToAppear(file: file, line: line)
        XCTAssertEqual(element.label, expected, file: file, line: line)
    }

    static func value(of element: XCUIElement, equals expected: String, _ description: String,
                      file: StaticString = #filePath, line: UInt = #line) {
        element.waitToAppear(file: file, line: line)
        XCTAssertTrue(element.waitForValue(expected),
                      "Expected \(description) to have value '\(expected)', got '\(element.value ?? "nil")'",
                      file: file, line: line)
    }
}
