import XCTest

/// Adds a screenshot and the view hierarchy to the xcresult whenever a test records an issue.
/// Registered once from `setupSteps()`, so every scenario gets it without extra code.
final class FailureScreenshotObserver: NSObject, XCTestObservation {
    private static var isRegistered = false

    static func registerOnce() {
        guard !isRegistered else { return }
        isRegistered = true
        XCTestObservationCenter.shared.addTestObserver(FailureScreenshotObserver())
    }

    func testCase(_ testCase: XCTestCase, didRecord issue: XCTIssue) {
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Failure screenshot - \(testCase.name)"
        screenshot.lifetime = .keepAlways
        testCase.add(screenshot)

        let hierarchy = XCTAttachment(string: XCUIApplication().debugDescription)
        hierarchy.name = "Failure view hierarchy"
        hierarchy.lifetime = .keepAlways
        testCase.add(hierarchy)
    }
}
