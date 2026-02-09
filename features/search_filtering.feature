Feature: Search and Filtering
  As a library user
  I want to search and filter books
  So that I can quickly find what I'm looking for

  Background:
    Given I am logged in as "user@example.com"
    And the following books exist:
      | Title                      | Authors           | ISBN              | Status    |
      | Clean Code                 | Robert C. Martin  | 978-0-13-235088-4 | available |
      | The Pragmatic Programmer   | Hunt, Thomas      | 978-0-13-110362-7 | available |
      | Design Patterns            | Gang of Four      | 978-0-20163361-0  | borrowed  |
      | Refactoring                | Martin Fowler     | 978-0-13-475759-9 | available |

  Scenario: Search books by title
    When I search for "Clean"
    Then I should see "Clean Code" in the results
    And I should not see "Design Patterns" in the results

  Scenario: Search books by author
    When I search for "Martin"
    Then I should see "Clean Code" in the results
    And I should see "Refactoring" in the results
    And I should not see "The Pragmatic Programmer" in the results

  Scenario: Search books by ISBN
    When I search for "978-0-13-110362-7"
    Then I should see "The Pragmatic Programmer" in the results
    And I should see only 1 result

  Scenario: Filter to show only available books
    When I filter by "available only"
    Then I should see "Clean Code" in the results
    And I should see "The Pragmatic Programmer" in the results
    And I should see "Refactoring" in the results
    And I should not see "Design Patterns" in the results

  Scenario: Filter to show only my borrowed books
    Given I have borrowed "Design Patterns"
    When I filter by "my borrowed books"
    Then I should see "Design Patterns" in the results
    And I should see only 1 result

  Scenario: Real-time search results update
    Given I am viewing search results for "Clean"
    And another user borrows the book "Clean Code"
    Then I should see the status change to "borrowed" in real-time
    And if I have "available only" filter active, the book should disappear from results

  Scenario: Empty search returns all books
    When I search for ""
    Then I should see all 4 books in the results

  Scenario: Search with no results
    When I search for "NonexistentBook"
    Then I should see a message "No books found"
    And I should see an empty results list
