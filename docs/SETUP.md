# Development Setup Guide

This guide will help you set up the Library Management Application for development.

## Prerequisites

### Required Software
- **Elixir 1.15+** and **Erlang/OTP 26+**
- **PostgreSQL 14+**
- **Node.js 18+** (for asset compilation)
- **ChromeDriver** (for Wallaby browser tests)

### Installation

#### Ubuntu/Debian
```bash
# PostgreSQL
sudo apt-get install postgresql postgresql-contrib

# Elixir and Erlang
wget https://packages.erlang-solutions.com/erlang-solutions_2.0_all.deb
sudo dpkg -i erlang-solutions_2.0_all.deb
sudo apt-get update
sudo apt-get install esl-erlang elixir

# Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# ChromeDriver
sudo apt-get install chromium-chromedriver
```

#### macOS
```bash
# Using Homebrew
brew install postgresql elixir node chromedriver

# Start PostgreSQL
brew services start postgresql
```

## Database Setup

### 1. Configure PostgreSQL

The default configuration expects:
- Username: `postgres`
- Password: `postgres`
- Host: `localhost`
- Port: `5432` (default)

#### Option A: Use default credentials

If you have PostgreSQL with default `postgres` user:

```bash
# Set password for postgres user
sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'postgres';"
```

#### Option B: Customize credentials

Edit `config/dev.exs` and `config/test.exs` with your PostgreSQL credentials:

```elixir
config :library_app, LibraryApp.Repo,
  username: "your_username",
  password: "your_password",
  hostname: "localhost",
  database: "library_app_dev",  # or library_app_test for test.exs
  # ...
```

### 2. Create Database

```bash
mix ecto.create
```

## Application Setup

### 1. Install Dependencies

```bash
# Install Elixir dependencies
mix deps.get

# Install Node.js dependencies for assets
cd assets && npm install && cd ..
```

### 2. Compile Application

```bash
mix compile
```

### 3. Run Migrations

```bash
# Once we create migrations
mix ecto.migrate
```

### 4. (Optional) Seed Database

```bash
mix run priv/repo/seeds.exs
```

## Running the Application

### Start Development Server

```bash
mix phx.server
```

Or inside IEx (Interactive Elixir):

```bash
iex -S mix phx.server
```

Visit http://localhost:4000

## Running Tests

### All Tests

```bash
mix test
```

### Feature Tests Only (Cabbage/Wallaby)

```bash
mix test --only feature
```

### Specific Test File

```bash
mix test test/features/user_authentication_test.exs
```

### With Coverage

```bash
mix test --cover
```

## Development Workflow

### Code Formatting

```bash
# Check formatting
mix format --check-formatted

# Auto-format
mix format
```

### Linting (when configured)

```bash
mix credo
```

### Pre-commit Checks

```bash
mix precommit
```

This runs: compile with warnings as errors, format check, and tests.

## Troubleshooting

### PostgreSQL Connection Issues

**Error:** `password authentication failed for user "postgres"`

**Solution:**
1. Check PostgreSQL is running: `sudo service postgresql status`
2. Verify credentials in `config/dev.exs`
3. Try resetting postgres password:
   ```bash
   sudo -u postgres psql
   ALTER USER postgres PASSWORD 'postgres';
   \q
   ```

### ChromeDriver Issues

**Error:** `Could not find chromedriver`

**Solution:**
```bash
# Ubuntu
sudo apt-get install chromium-chromedriver

# macOS
brew install chromedriver

# Or specify path in config/test.exs:
config :wallaby, driver: Wallaby.Chrome, chromedriver: "path/to/chromedriver"
```

### Port Already in Use

**Error:** `(eaddrinuse) address already in use`

**Solution:**
```bash
# Find process using port 4000
lsof -i :4000

# Kill the process
kill -9 <PID>
```

### Database Already Exists

```bash
# Drop and recreate
mix ecto.reset
```

## Next Steps

1. Run `mix ecto.gen.migration create_users` to start creating database schema
2. Implement authentication (accounts context)
3. Run feature tests to guide development
4. See `CLAUDE.md` for architecture guidelines

## Useful Commands

```bash
# Interactive shell with app loaded
iex -S mix

# Database console
mix ecto.psql  # or just: psql library_app_dev

# Generate new migration
mix ecto.gen.migration migration_name

# Rollback last migration
mix ecto.rollback

# Check routes
mix phx.routes

# Start without LiveReload
mix run --no-halt
```
