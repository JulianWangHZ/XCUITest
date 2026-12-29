# TodoLite BDD XCUITest

A BDD-style iOS UI test framework for the TodoLite app. This repo holds only the tests; the app is built elsewhere and handed in as a simulator `.app`.
Scenarios are written as Gherkin `.feature` files, step definitions are written in Swift, and everything runs on the simulator through XCUITest.

## Quick start

```bash
# 1. Make sure Xcode-beta is selected
xcode-select -p   # should print /Applications/Xcode-beta.app/Contents/Developer

# 2. Put the simulator build of the app under test in apps/ (git ignores this folder)
cp -R /path/to/TodoLite.app apps/

# 3. Run every scenario on a booted iPhone simulator
scripts/run_tests.sh

# 4. Run only some tags (comma-separated, matched as "or")
scripts/run_tests.sh smoke
scripts/run_tests.sh regression,login
```

Requirements: Xcode-beta (iOS 27 SDK), at least one booted iPhone simulator, and a simulator build of TodoLite (`app.todolite.TodoLite`).
`TodoLiteUITests.xcodeproj` is committed, so a clean clone runs without installing any extra tools.

## Project layout

```
.
|-- project.yml                 # XcodeGen project definition (regenerate .xcodeproj after editing)
|-- TodoLiteUITests.xcodeproj   # Generated from project.yml
|-- apps/                       # The app under test, TodoLite.app (git-ignored, not committed)
|-- UITests/
|   |-- Features/               # Gherkin scenarios (bundled into the test bundle as a folder)
|   |-- Steps/                  # Step definitions, one StepGroup per feature area
|   |-- Screens/                # Page objects, one Screen per screen
|   `-- Support/                # App contract, launching, waiting, assertions, failure screenshots
`-- scripts/
    |-- common.sh               # Shared settings, simulator selection, app install
    `-- run_tests.sh            # Runs the tests, optionally filtered by tag
```

### Layer responsibilities

| Layer | Does | Does not |
|---|---|---|
| Features | Describe user intent and business outcomes | Mention taps, typing or waiting |
| Steps | Map a Gherkin sentence to Screen actions and `Expect` assertions | Query `XCUIElement` directly |
| Screens | Know which elements a screen has and how to operate them | Make business decisions |
| Support | Launch the app, wait, shared assertions, failure screenshots | Know about any specific screen |

## App under test: TodoLite

The tests drive the app by its bundle ID, `app.todolite.TodoLite`. What they know about it lives in `UITests/Support/`:

- `AppContract.swift`: the bundle ID, launch arguments and accessibility identifiers.
- `TestAccount.swift`: the test account.

Keep both the same as the app. When the app renames an identifier, change it here too.

- **Login screen**: username `tester`, password `Passw0rd!`. Empty fields show "Enter your username and password"; wrong credentials show "Incorrect username or password".
- **To-do list**: add, tap to toggle done, swipe left to delete, and an empty state when there are no to-dos.
- **Settings**: a "Hide Completed To-Dos" switch and Log Out.

### Launch arguments

| Argument | Effect |
|---|---|
| `-uiTesting` | Disables animations |
| `-resetData` | Clears to-dos, settings and login state before launch |
| `-loggedIn` | Signs in with the test account right away |

The tests build these arguments in `UITests/Support/AppLauncher.swift` and pin the system language to English, so the swipe-to-delete "Delete" button is the same on every simulator.

## Getting the .app

The tests need a **simulator** build of TodoLite (not an `.ipa`). Build it in the app project and copy it to `apps/TodoLite.app`. The script installs it with `xcrun simctl install` before the tests run.

Do not commit the `.app`. It is a binary that changes on every build, and `apps/` is in `.gitignore`.

## Running tests

```bash
scripts/run_tests.sh [tags]
```

| Variable | Meaning |
|---|---|
| `APP_PATH` | The TodoLite `.app` to install first. Default: `apps/TodoLite.app`. If neither exists, the app must already be installed, or the script stops. |
| `SIMULATOR_UDID` | The simulator to use. If you leave it out, the first booted iPhone is used. |

- The script never creates or boots a simulator; it fails right away if none is booted.
- `tags` may omit the `@`. Separate multiple tags with commas and no spaces. Tag matching is case-insensitive.
- Results go to `build/TestResults-<timestamp>.xcresult`, and the full output to `build/test.log`. Open the xcresult in Xcode to see each scenario and its attachments.

Current tags:

| Tag | Meaning |
|---|---|
| `@smoke` | Main flows; run these first after a change |
| `@regression` | Edge cases and error scenarios |
| `@login` / `@todos` / `@settings` | Feature areas (set on the Feature, applied to every scenario in it) |

### Failure screenshots

`Support/FailureScreenshotObserver.swift` observes every test issue. On failure it attaches a screenshot and the view hierarchy to the scenario and keeps them in the xcresult (`lifetime = .keepAlways`). Steps do not need to do anything.

In Xcode: Report navigator -> select the test run -> expand the failed scenario's Attachments.

Export from the command line:

```bash
xcrun xcresulttool export attachments --path build/TestResults-*.xcresult --output-path /tmp/attachments
```

## Adding a feature

### Principle: declarative

A feature describes **what the user wants to do and what they get**, not **how to operate the screen**.
Taps, typing and waiting belong in Screens and step definitions. When the UI changes, only the Screen needs updating, the feature stays the same, and non-engineers can still read it.

Good (declarative):

```gherkin
Scenario: Log in with valid credentials
  Given I am a registered user
  When I log in with valid credentials
  Then I see my to-do list
```

Bad (imperative):

```gherkin
Scenario: Login
  Given I open the app
  When I tap the username field
  And I type "tester"
  And I tap the password field
  And I type "Passw0rd!"
  And I tap the login button
  And I wait 2 seconds
  Then I see the "todoList.newTitleField" element
```

Self-check:

- The sentence mentions tap, type, swipe, button, field, wait or element -> it is probably too imperative.
- Would the sentence still hold for a different UI (for example, voice control)? If yes, it is declarative.
- Test data (usernames, to-do titles) can live in the feature, passed in with `"..."` or a Scenario Outline Examples table.

### Steps

1. Add `Xxx.feature` under `UITests/Features/`, written in English.
2. Tag the Feature with its feature area, and tag each Scenario with `@smoke` or `@regression`.
3. Run `scripts/run_tests.sh <your tag>` once: sentences without a step definition fail, and the message includes a Swift snippet you can paste in.

`UITests/Features` is a folder reference, so new files are bundled automatically; `project.yml` does not need to change.

## Adding a step

Steps are grouped by feature area. Each group is an `enum` that implements `StepGroup`:

```swift
import CucumberSwift
import XCTest

enum ProfileSteps: StepGroup {
    private static var context: TestContext { .shared }

    static func register() {
        When("I change my nickname to {string}") { match, _ in
            let name = try match.first(\.string)
            TodoListScreen(app: context.app).openSettings().rename(to: name)
        }

        Then("my nickname is shown as {string}") { match, _ in
            Expect.label(of: SettingsScreen(app: context.app).nicknameLabel,
                         equals: try match.first(\.string))
        }
    }
}
```

1. Put the new file in `UITests/Steps/`.
2. Add `ProfileSteps.self` to `stepGroups` in `UITests/Steps/StepRegistry.swift`.
3. Use Cucumber expressions for parameters: `{string}`, `{int}`, `{float}`. Read two parameters of the same type with `match.first(\.string)` and `match.last(\.string)`.
4. Steps only call Screen actions and `Expect` assertions. When you need to wait, use `Support/Wait.swift`, never `sleep`.
5. State shared across steps lives in `TestContext`, which is reset before every scenario.

## Adding a screen

1. Make sure the app's View has `.accessibilityIdentifier(...)`, then add the same identifier constants to `UITests/Support/AppContract.swift`.
2. Add `XxxScreen.swift` under `UITests/Screens/` and implement `Screen`:

```swift
import XCTest

struct ProfileScreen: Screen {
    let app: XCUIApplication

    var root: XCUIElement { app.textFields[AccessibilityID.Profile.nicknameField] }
    var nicknameField: XCUIElement { app.textFields[AccessibilityID.Profile.nicknameField] }

    func rename(to name: String) {
        nicknameField.waitToAppear().tap()
        nicknameField.typeText(name)
    }
}
```

3. Pick a `root` element whose presence means the screen is showing; `waitUntilDisplayed()` relies on it.
4. Actions that navigate return the next Screen (for example `openSettings() -> SettingsScreen`) so steps can chain them.

## Changing project settings

`TodoLiteUITests.xcodeproj` is generated from `project.yml`. When adding targets, packages or build settings:

```bash
brew install xcodegen   # once
xcodegen generate
```

Gherkin parsing and execution use the CucumberSwift SPM package, pinned in `project.yml`.
`setupSteps()` enables one test per scenario and stops a scenario at its first failing step.
