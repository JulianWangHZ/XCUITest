@settings
Feature: Log out and display settings
  As a logged-in user
  I want to log out and choose how my list is displayed
  So that I can protect my account and focus on what is still open

  Background:
    Given I am logged in

  @smoke
  Scenario: Logging out returns to the login screen
    When I log out
    Then I am back on the login screen

  @regression
  Scenario: Reopening the app after logging out still requires a login
    When I log out
    And I reopen the app
    Then I am back on the login screen

  @regression
  Scenario: Hide completed to-dos
    Given I have a completed to-do "Pay the electricity bill" and an open to-do "Buy milk"
    When I choose to hide completed to-dos
    Then my to-do list includes "Buy milk"
    And my to-do list does not include "Pay the electricity bill"
