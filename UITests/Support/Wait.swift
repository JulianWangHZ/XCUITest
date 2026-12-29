import XCTest

enum Timeout {
    static let short: TimeInterval = 2
    static let standard: TimeInterval = 10
}

extension XCUIElement {
    /// Waits until the element exists and returns it, failing the step with a readable message otherwise.
    @discardableResult
    func waitToAppear(timeout: TimeInterval = Timeout.standard,
                      file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        if !waitForExistence(timeout: timeout) {
            XCTFail("Timed out after \(timeout)s waiting for \(self)", file: file, line: line)
        }
        return self
    }

    /// Waits until the element no longer exists.
    func waitToDisappear(timeout: TimeInterval = Timeout.standard) -> Bool {
        waitForNonExistence(timeout: timeout)
    }

    /// Waits until the element reports the given accessibility value.
    func waitForValue(_ expected: String, timeout: TimeInterval = Timeout.standard) -> Bool {
        let predicate = NSPredicate(format: "value == %@", expected)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: self)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }
}
