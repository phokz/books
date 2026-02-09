Feature: User Authentication
  As a library user
  I want to securely access the system
  So that I can borrow and manage books

  Scenario: User registration
    When I register with email "user@example.com"
    Then my account should be created
    And I should receive a welcome message

  Scenario: Login with magic link
    Given I have an account with email "user@example.com"
    When I request a magic link login
    Then a magic link email should be sent to "user@example.com"
    When I click the magic link
    Then I should be logged in
    And I should see my dashboard

  Scenario: Magic link expires
    Given I have an account with email "user@example.com"
    And I requested a magic link 2 hours ago
    When I click the expired magic link
    Then I should see an error message about expiration
    And I should be able to request a new magic link

  Scenario: Session persistence
    Given I am logged in as "user@example.com"
    When I navigate to different pages
    Then I should remain logged in
    And I should see my user information

  Scenario: Logout
    Given I am logged in as "user@example.com"
    When I logout
    Then I should be logged out
    And I should be redirected to the login page
    And I should not be able to access protected pages
