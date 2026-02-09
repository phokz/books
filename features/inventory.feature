Feature: Inventory Management
  As a library administrator
  I want to track book locations using QR codes
  So that I can maintain accurate shelf inventory

  Background:
    Given I am logged in as an administrator
    And the following shelves exist:
      | Shelf ID | Location        |
      | SHELF-A1 | Room A, Wall 1  |
      | SHELF-A2 | Room A, Wall 2  |
      | SHELF-B1 | Room B, Wall 1  |

  Scenario: Generate QR code for a shelf
    Given a shelf "SHELF-A1" exists
    When I request a QR code for shelf "SHELF-A1"
    Then a QR code should be generated
    And the QR code should encode the shelf ID "SHELF-A1"
    And I should be able to download or print the QR code

  Scenario: Batch inventory update using QR scanning
    Given the following books exist without shelf assignments:
      | Title       | ISBN              |
      | Clean Code  | 978-0-13-235088-4 |
      | Refactoring | 978-0-13-475759-9 |
    When I scan the QR code for shelf "SHELF-A1"
    And I scan ISBN "978-0-13-235088-4"
    And I scan ISBN "978-0-13-475759-9"
    And I complete the inventory session
    Then "Clean Code" should be assigned to shelf "SHELF-A1"
    And "Refactoring" should be assigned to shelf "SHELF-A1"
    And the shelf assignments should be saved

  Scenario: Mock QR scanning - shelf code
    When I mock scan QR code "SHELF-A1"
    Then the system should recognize it as a shelf identifier
    And the inventory session should start for shelf "SHELF-A1"

  Scenario: Mock QR scanning - ISBN barcode
    Given an inventory session is active for shelf "SHELF-A1"
    When I mock scan barcode "978-0-13-235088-4"
    Then the system should recognize it as an ISBN
    And the book "Clean Code" should be added to the current inventory batch

  Scenario: Return book to specific shelf
    Given I have borrowed the book "Clean Code"
    And shelf "SHELF-B1" has available space
    When I return the book "Clean Code"
    And I scan the QR code for shelf "SHELF-B1"
    Then the book should be marked as returned
    And the book should be assigned to shelf "SHELF-B1"
    And the book location should be updated in the system

  Scenario: View books by shelf location
    Given the following books are on shelf "SHELF-A1":
      | Title                    |
      | Clean Code              |
      | The Pragmatic Programmer |
      | Refactoring             |
    When I view the inventory for shelf "SHELF-A1"
    Then I should see 3 books listed
    And each book should show its title and availability status

  Scenario: Move book to different shelf
    Given "Clean Code" is currently on shelf "SHELF-A1"
    When I scan the QR code for shelf "SHELF-B1"
    And I scan ISBN "978-0-13-235088-4" for "Clean Code"
    And I complete the inventory session
    Then "Clean Code" should be moved to shelf "SHELF-B1"
    And the old location "SHELF-A1" should no longer list this book

  Scenario: Handle unknown ISBN during inventory
    Given an inventory session is active for shelf "SHELF-A1"
    When I mock scan barcode "978-1-11-111111-1"
    And the ISBN is not found in the system
    Then I should see a warning "Book not found in system"
    And I should be able to add the book manually
    Or skip and continue with the next scan
