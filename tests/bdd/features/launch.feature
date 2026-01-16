Feature: QuakePrism launch
  Scenario: Launch and basic interaction
    Given QuakePrism is running
    When I click the main window
    Then I capture a screenshot
