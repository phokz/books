# Required Dependencies

Add these to your `mix.exs` file:

## Production Dependencies

```elixir
defp deps do
  [
    {:phoenix, "~> 1.7.0"},
    {:phoenix_ecto, "~> 4.4"},
    {:ecto_sql, "~> 3.10"},
    {:postgrex, ">= 0.0.0"},
    {:phoenix_html, "~> 4.0"},
    {:phoenix_live_reload, "~> 1.4", only: :dev},
    {:phoenix_live_view, "~> 0.20.0"},
    {:heroicons,
     github: "tailwindlabs/heroicons",
     tag: "v2.1.1",
     sparse: "optimized",
     app: false,
     compile: false,
     depth: 1},
    {:swoosh, "~> 1.14"},                    # Email sending
    {:finch, "~> 0.13"},
    {:telemetry_metrics, "~> 0.6"},
    {:telemetry_poller, "~> 1.0"},
    {:gettext, "~> 0.20"},
    {:jason, "~> 1.2"},
    {:dns_cluster, "~> 0.1.1"},
    {:bandit, "~> 1.2"},
    {:oban, "~> 2.17"},                      # Background jobs

    # Development and test dependencies
    {:phoenix_live_dashboard, "~> 0.8.3", only: [:dev, :test]},
    {:esbuild, "~> 0.8", runtime: Mix.env() == :dev},
    {:tailwind, "~> 0.2", runtime: Mix.env() == :dev},

    # Test-only dependencies
    {:cabbage, "~> 0.4.0", only: :test},     # BDD/Gherkin
    {:wallaby, "~> 0.30.0", only: :test},    # Browser automation
    {:ex_machina, "~> 2.7", only: :test},    # Alternative to fixtures (optional)
    {:floki, ">= 0.30.0", only: :test}       # HTML parsing (for Wallaby)
  ]
end
```

## Configuration

### config/test.exs

```elixir
config :library_app, LibraryApp.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "library_app_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10

# Wallaby configuration
config :wallaby,
  driver: Wallaby.Chrome,
  # Run tests in headless mode
  headless: true,
  # Screenshot directory
  screenshot_dir: "tmp/screenshots",
  screenshot_on_failure: true

# Swoosh email testing
config :library_app, LibraryApp.Mailer,
  adapter: Swoosh.Adapters.Test

# Disable Oban during tests
config :library_app, Oban, testing: :manual

# Speed up password hashing in tests
config :bcrypt_elixir, :log_rounds, 1
config :pbkdf2_elixir, :rounds, 1
```

### config/dev.exs

```elixir
# For local email testing (optional)
config :library_app, LibraryApp.Mailer,
  adapter: Swoosh.Adapters.Local

# Enable Swoosh local inbox UI
config :swoosh, :api_client, Swoosh.ApiClient.Finch
```

## Installation Steps

```bash
# Install dependencies
mix deps.get

# Install ChromeDriver for Wallaby (Linux)
sudo apt-get install chromium-chromedriver

# Install ChromeDriver for Wallaby (macOS)
brew install chromedriver

# Create and migrate test database
MIX_ENV=test mix ecto.create
MIX_ENV=test mix ecto.migrate

# Run feature tests
mix test --only feature
```

## Alternative: Using Docker for ChromeDriver

If you prefer containerized browser testing:

```yaml
# docker-compose.test.yml
version: '3.8'
services:
  chrome:
    image: selenium/standalone-chrome:latest
    ports:
      - "4444:4444"
    shm_size: 2gb
```

Then configure Wallaby to use remote driver:

```elixir
# config/test.exs
config :wallaby,
  driver: Wallaby.Selenium,
  hackney_options: [timeout: :infinity, recv_timeout: :infinity],
  capabilities: %{
    browserName: "chrome",
    chromeOptions: %{
      args: [
        "--headless",
        "--disable-gpu",
        "--no-sandbox",
        "--disable-dev-shm-usage"
      ]
    }
  }
```

Run with:
```bash
docker-compose -f docker-compose.test.yml up -d
mix test --only feature
```
