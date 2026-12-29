@login
Feature: Log in
  As a registered user
  I want to log in to TodoLite
  So that I can manage my to-dos

  @smoke
  Scenario: Log in with valid credentials
    Given I am a registered user
    When I log in with valid credentials
    Then I see my to-do list

  @regression
  Scenario Outline: Invalid credentials are rejected
    Given I am a registered user
    When I log in with username "<username>" and password "<password>"
    Then I am told "<message>"
    And I am still on the login screen

    Examples:
      | username | password  | message                          |
      | tester   | wrong     | Incorrect username or password   |
      | nobody   | Passw0rd! | Incorrect username or password   |
      | tester   |           | Enter your username and password |
      |          |           | Enter your username and password |
