import CucumberSwift
import XCTest

enum ScenarioHooks {
    static func register() {
        BeforeScenario { _ in
            TestContext.shared.tearDown()
        }
        AfterScenario { _ in
            TestContext.shared.tearDown()
        }
    }
}
