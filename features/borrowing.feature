Feature: Book Borrowing
  As a library user
  I want to borrow and return books
  So that I can read them

  Background:
    Given I am logged in as "alice@example.com"

  Scenario: Borrow an available book
    Given a book "Clean Code" is available
    When I borrow the book "Clean Code"
    Then the book should be marked as borrowed by me
    And the book should appear in my borrowed books list
    And the book should not appear as available to other users

  Scenario: Cannot borrow an already borrowed book
    Given a book "Refactoring" is borrowed by another user
    When I try to borrow the book "Refactoring"
    Then I should see an error message that the book is unavailable
    And the book should not appear in my borrowed books list

  Scenario: View my borrowed books
    Given I have borrowed books "Clean Code" and "Design Patterns"
    When I view my borrowed books
    Then I should see "Clean Code" and "Design Patterns" in the list
    And each book should show the borrowing date

  Scenario: Return a borrowed book
    Given I have borrowed the book "Clean Code"
    When I return the book "Clean Code"
    Then the book should be removed from my borrowed books list
    And the book should become available to other users
    And the return should be recorded with a timestamp

  Scenario: Real-time availability update (multi-user)
    Given another user "bob@example.com" is viewing available books
    And a book "The Pragmatic Programmer" is available
    When I borrow the book "The Pragmatic Programmer"
    Then Bob should see the book status change to unavailable in real-time
    And the book should disappear from Bob's available books list

  Scenario: Real-time return update (multi-user)
    Given I have borrowed the book "Clean Code"
    And another user "bob@example.com" is viewing available books
    When I return the book "Clean Code"
    Then Bob should see the book appear as available in real-time
    And Bob should be able to borrow the book

  Scenario: Reminder for prolonged borrowing
    Given I have borrowed a book "Ancient Tome" 91 days ago
    When the reminder job runs
    Then I should receive an email reminder about the book
    And the email should include the book title and borrowing date
