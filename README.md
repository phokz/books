# Library Management Application

A Phoenix LiveView application for managing a personal book library with real-time borrowing and inventory tracking.

## Overview

This application helps track book availability, manage borrowing, and maintain inventory of a personal library collection. Built with Elixir/Phoenix and designed for trusted users.

## Key Features

- **Book Management** - ISBN lookup with automated metadata fetching
- **Magic Link Authentication** - Passwordless email-based login
- **Borrowing System** - Real-time book availability and loan tracking
- **Search & Filtering** - Mobile-friendly book search and filtering
- **QR Inventory** - Shelf-based inventory management with QR codes

## Technology Stack

- Elixir + Phoenix Framework
- Phoenix LiveView (real-time UI)
- PostgreSQL (with logical replication)
- phoenix_sync + Electric (real-time data synchronization)
- Oban (background jobs)
- Tailwind CSS

## PostgreSQL Configuration

For real-time synchronization to work, PostgreSQL must be configured for logical replication.

**Note:** PostgreSQL 17+ has `wal_level = logical` by default, so no configuration change is needed.

For PostgreSQL 16 and earlier, the sysadmin should ensure `wal_level = logical` in `postgresql.conf` (requires restart).

### Database User Permissions

The database user also needs replication permissions. Grant these privileges:

```sql
ALTER USER library WITH REPLICATION;
```

Or when creating the user:

```sql
CREATE USER library WITH PASSWORD 'your_password' REPLICATION;
```

## Documentation

See [CLAUDE.md](CLAUDE.md) for detailed architecture and development guidelines.

## Project Transcripts

Original project planning discussion transcripts are available in `docs/transcripts/`.
