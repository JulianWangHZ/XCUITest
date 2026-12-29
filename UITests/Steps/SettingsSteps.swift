import CucumberSwift
import XCTest

enum SettingsSteps: StepGroup {
    private static var context: TestContext { .shared }
    private static var todoList: TodoListScreen { TodoListScreen(app: context.app) }

    static func register() {
        When("I log out") { _, _ in
            todoList.openSettings().logout()
        }

        When("I choose to hide completed to-dos") { _, _ in
            let settings = todoList.openSettings()
            settings.setHideCompleted(true)
            settings.goBack()
        }

        When("I reopen the app") { _, _ in
            context.relaunch()
        }

        Then("I am back on the login screen") { _, _ in
            Expect.visible(LoginScreen(app: context.app).root, "the login screen")
        }
    }
}
