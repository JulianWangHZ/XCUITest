import CucumberSwift
import XCTest

enum TodoSteps: StepGroup {
    private static var context: TestContext { .shared }
    private static var todoList: TodoListScreen { TodoListScreen(app: context.app) }

    static func register() {
        registerGivens()
        registerWhens()
        registerThens()
    }

    private static func registerGivens() {
        Given("I am logged in") { _, _ in
            signInWithNoTodos()
        }

        Given("I have a to-do {string}") { match, _ in
            todoList.add(try match.first(\.string))
        }

        Given("I have a completed to-do {string} and an open to-do {string}") { match, _ in
            let done = try match.first(\.string)
            let open = try match.last(\.string)
            todoList.add(done)
            todoList.toggle(done)
            todoList.add(open)
        }
    }

    private static func registerWhens() {
        When("I add the to-do {string}") { match, _ in
            todoList.add(try match.first(\.string))
        }

        When("I complete {string}") { match, _ in
            todoList.toggle(try match.first(\.string))
        }

        When("I delete the to-do {string}") { match, _ in
            todoList.delete(try match.first(\.string))
        }
    }

    private static func registerThens() {
        Then("my to-do list includes {string}") { match, _ in
            let title = try match.first(\.string)
            Expect.visible(todoList.row(title), "todo '\(title)'")
        }

        Then("my to-do list does not include {string}") { match, _ in
            let title = try match.first(\.string)
            Expect.gone(todoList.row(title), "todo '\(title)'")
        }

        Then("{string} is shown as completed") { match, _ in
            let title = try match.first(\.string)
            Expect.value(of: todoList.row(title), equals: TodoStateValue.done, "todo '\(title)'")
        }

        Then("I am told I have no to-dos yet") { _, _ in
            Expect.visible(todoList.emptyState, "the empty state")
        }
    }

    private static func signInWithNoTodos() {
        context.launch(.signedIn)
        todoList.waitUntilDisplayed()
    }
}
