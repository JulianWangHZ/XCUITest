import CucumberSwift
import XCTest

/// Entry point the Gherkin runner calls once before any scenario runs.
/// Every step group registers itself here; add new groups to `stepGroups`.
extension Cucumber: StepImplementation {
    public var bundle: Bundle { Bundle(for: TestContext.self) }

    /// A UI scenario cannot recover from a failed step, so stop the scenario at the first failure.
    public var continueTestingAfterFailure: Bool { false }

    public func setupSteps() {
        Cucumber.oneTestPerScenario = true
        FailureScreenshotObserver.registerOnce()
        ScenarioHooks.register()
        stepGroups.forEach { $0.register() }
    }

    private var stepGroups: [StepGroup.Type] {
        [LoginSteps.self, TodoSteps.self, SettingsSteps.self]
    }
}

/// A set of related step definitions, usually one per feature area.
protocol StepGroup {
    static func register()
}
