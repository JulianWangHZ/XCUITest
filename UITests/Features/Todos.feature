@todos
Feature: Manage to-dos
  As a logged-in user
  I want to add, complete and remove to-dos
  So that I know what I need to do today

  Background:
    Given I am logged in

  @smoke
  Scenario: A new user is told the list is empty
    Then I am told I have no to-dos yet

  @smoke
  Scenario: Add a to-do
    When I add the to-do "Buy milk"
    Then my to-do list includes "Buy milk"

  @regression
  Scenario: Complete a to-do
    Given I have a to-do "Pay the electricity bill"
    When I complete "Pay the electricity bill"
    Then "Pay the electricity bill" is shown as completed

  @regression
  Scenario: Deleting the only to-do leaves the list empty
    Given I have a to-do "Reply to emails"
    When I delete the to-do "Reply to emails"
    Then my to-do list does not include "Reply to emails"
    And I am told I have no to-dos yet
