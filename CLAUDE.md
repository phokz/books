# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Library Management Application** for tracking book availability and borrowing. The application is designed for invited users in a trusted environment (no vandalism concerns).

## Technology Stack

### Core Technologies
- **Language:** Elixir
- **Framework:** Phoenix with LiveView for real-time updates
- **Database:** PostgreSQL
- **Background Jobs:** Oban
- **Styling:** Tailwind CSS (Phoenix LiveView default)

### Real-time Updates
- **TODO:** Implement phoenix_sync (https://hexdocs.pm/phoenix_sync/readme.html)
  - Use manual embedded mode for PostgreSQL logical replication
  - Synchronizes data between PostgreSQL and Phoenix LiveView in real-time
  - Leverages PostgreSQL WAL (write-ahead log) for change detection
  - See GitHub issue #1 for implementation details
- Electric SQL to parse the binary transaction log
- Provides real-time synchronization across clients

### Code Quality & Testing
- **Quality Tools:** XCheck library (includes linters, style checkers, security tools)
  - Use baseline settings for automated checks
- **Testing Approach:**
  - Standard Phoenix LiveView tests for UI components
  - **PropCheck** package for property-based testing of core logic

## Data Models

### Book Model
Required fields:
- **ISBN** (EN13 format with 978/979 prefix) - for newer books
- **Signature** (3-4 numbers connected by dash) - for older books without ISBN
- **Title** (string)
- **Authors** (list - initially can be serialized; normalization optional for v1)
- **Publication Year** (or full date if available)
- **Publisher Name** (string)
- **Shelf ID** (string, nullable) - for inventory tracking
- **Metadata** (jsonb) - raw metadata from external APIs

### User Model
- Standard Phoenix authentication
- Email (for magic link login)
- Registration support

### Borrowing/Loan Model
- User ID (foreign key)
- Book ID (foreign key)
- Borrowed At (timestamp)
- Returned At (timestamp, nullable)

## Core Features

### 1. Book Management
- **ISBN Lookup:** Automated metadata fetching from external APIs:
  - Czech National Library API
  - Google Books API
  - (Additional APIs as configured in existing script)
- Books searchable by title, author, ISBN, signature
- All parsed metadata stored in database for quick search

### 2. User Authentication
- Magic link login (passwordless)
- Email-based registration
- Session management via Phoenix

### 3. Borrowing System
**User workflows:**
- Browse all books in the system
- Filter to show only available books
- Borrow a book (if not currently borrowed)
- View personal list of borrowed books
- Return books with single button click

**Bonus feature:** Email reminders for books borrowed >3 months

### 4. Search & Filtering
- Simple text field search rendering table of results
- Views needed:
  - All books (complete catalog)
  - Available books only (filtered view)
  - My borrowed books (user-specific)
- Mobile-friendly responsive design

### 5. Inventory Management (Bonus Feature)
**QR Code System:**
- Generate/print QR codes for each shelf
- Scan workflow: Shelf QR → ISBN codes → batch inventory update
- Stores shelf location (shelf_id) for each book
- Used during:
  - Initial inventory setup
  - Book returns (scan shelf where book is placed)
  - Quick inventory audits

## Development Guidelines

### Authentication
- **Use `mix phx.gen.auth` for authentication scaffolding**
  - Generates User schema, Accounts context, sessions, and authentication flows
  - Provides industry-standard security practices
  - Includes email confirmation and password reset (adapt for magic link)
  - Command: `mix phx.gen.auth Accounts User users`
  - Customize generated code to use magic links instead of passwords

### Phoenix LiveView Patterns
- Use LiveView for all interactive pages requiring real-time updates
- Leverage PubSub for cross-user synchronization (e.g., book availability changes)
- Mobile-first responsive design with Tailwind CSS

### Database Considerations
- Use Ecto for all database interactions
- Leverage PostgreSQL-specific features (jsonb for metadata)
- Set up WAL integration for real-time updates early in development

### Testing Requirements
- Write LiveView tests for all interactive components
- Use PropCheck for property-based tests on:
  - Borrowing logic (ensure no double-borrows)
  - Inventory tracking logic
  - ISBN validation and parsing

### Code Structure
- Follow standard Phoenix project structure
- Keep business logic in context modules (Books, Accounts, Loans, Inventory)
- Use LiveView components for reusable UI elements

## Common Development Tasks

### Running the Application
```bash
mix phx.server
```

### Running Tests
```bash
# All tests
mix test

# Property-based tests only
mix test --only property

# LiveView tests
mix test test/my_app_web/live/
```

### Database Operations
```bash
# Create database
mix ecto.create

# Run migrations
mix ecto.migrate

# Reset database
mix ecto.reset
```

### Code Quality Checks
```bash
# Run all XCheck validations
mix xcheck
```

## External API Integration

A script exists for fetching book metadata from multiple sources. When implementing book creation:
1. Check if ISBN is provided
2. Call metadata fetch script/function
3. Parse and store relevant fields (title, authors, year, publisher)
4. Store complete raw metadata in jsonb field for future reference

## UI/UX Considerations

- **Mobile-First:** All views must be mobile-friendly
- **Simple Search:** Text input + table results (LiveView handles filtering)
- **Real-Time Updates:** When a book is borrowed/returned, all users see updates immediately
- **QR Scanning:** Consider using browser-based QR scanner libraries for inventory feature

## Project Context

This application is for a **personal/small community library**:
- Trusted user base (invited users only)
- No payment processing needed
- Focus on simplicity and usability over extensive features
- Book preservation and location tracking are priorities
