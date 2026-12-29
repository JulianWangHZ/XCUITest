import CucumberSwift
import XCTest

enum LoginSteps: StepGroup {
    private static var context: TestContext { .shared }
    private static var loginScreen: LoginScreen { LoginScreen(app: context.app) }

    static func register() {
        Given("I am a registered user") { _, _ in
            context.launch(.freshInstall)
            loginScreen.waitUntilDisplayed()
        }

        When("I log in with valid credentials") { _, _ in
            loginScreen.signInAsTestAccount()
        }

        When("I log in with username {string} and password {string}") { match, _ in
            let username = try match.first(\.string)
            let password = try match.last(\.string)
            loginScreen.signIn(username: username, password: password)
        }

        Then("I see my to-do list") { _, _ in
            Expect.visible(TodoListScreen(app: context.app).root, "the todo list")
        }

        Then("I am told {string}") { match, _ in
            Expect.label(of: loginScreen.errorMessage, equals: try match.first(\.string))
        }

        Then("I am still on the login screen") { _, _ in
            Expect.visible(loginScreen.root, "the login screen")
            Expect.gone(TodoListScreen(app: context.app).root, "the todo list", timeout: Timeout.short)
        }
    }
}
