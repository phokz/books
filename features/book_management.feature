Feature: Book Management
  As a library administrator
  I want to manage books in the system
  So that users can browse and borrow them

  Background:
    Given I am logged in as an administrator

  Scenario: Add a new book with ISBN and automatic metadata fetch
    When I add a book with ISBN "978-0-13-110362-7"
    Then the book metadata should be fetched automatically
    And the book should appear in the library catalog
    And the book details should include title, authors, publisher, and publication year

  Scenario: Add a new book with ISBN when API returns not found
    When I add a book with ISBN "978-1-11-111111-1"
    And the ISBN API returns not found
    Then I should be prompted to enter book details manually
    And I can save the book with manual metadata

  Scenario: Add a new book with ISBN when API fails
    When I add a book with ISBN "978-0-13-110362-7"
    And the ISBN API fails with an error
    Then I should see a warning about API failure
    And I should be able to enter book details manually
    And the book should be saved successfully

  Scenario: Add an older book with signature only
    When I add a book with signature "123-45-678"
    Then I should enter book details manually
    And the book should be saved with the signature
    And the book should appear in the library catalog

  Scenario: View book details
    Given a book exists with title "The Pragmatic Programmer"
    When I view the book details
    Then I should see the title, authors, ISBN, and availability status

  Scenario: Edit book information
    Given a book exists with title "Design Patterns"
    When I edit the book and change the publisher to "Addison-Wesley"
    Then the book information should be updated
    And the changes should be visible in the catalog

  Scenario: List all books in the catalog
    Given multiple books exist in the system
    When I view the book catalog
    Then I should see all books listed
    And each book should show its title, authors, and availability status
