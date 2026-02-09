# Test Structure Documentation

This directory contains the BDD feature tests using Cabbage (Gherkin) and Wallaby (browser automation).

## Directory Structure

```
test/
├── features/                           # Step definitions (Cabbage)
│   └── user_authentication_test.exs   # Auth feature steps
│
├── support/
│   ├── feature_case.ex                # Base case for feature tests
│   ├── fixtures.ex                    # Test data factories
│   │
│   ├── pages/                         # Page Objects (Wallaby)
│   │   ├── login_page.ex
│   │   └── dashboard_page.ex
│   │
│   ├── steps/                         # Reusable step modules
│   │   └── auth_steps.ex
│   │
│   └── assertions/                    # Custom assertions
│       └── email_assertions.ex
│
└── test_helper.exs
```

## Running Tests

### Run all feature tests
```bash
mix test --only feature
```

### Run specific feature
```bash
mix test test/features/user_authentication_test.exs
```

### Run with verbose output
```bash
mix test --trace test/features/user_authentication_test.exs
```

## Writing New Features

### 1. Create Feature File
First, create a `.feature` file in `features/` directory (already done):
```gherkin
# features/my_feature.feature
Feature: My Feature
  Scenario: My scenario
    Given some precondition
    When I do something
    Then something should happen
```

### 2. Create Step Definitions
Create corresponding `*_test.exs` in `test/features/`:

```elixir
defmodule LibraryApp.Features.MyFeatureTest do
  use LibraryApp.FeatureCase

  @moduletag :feature
  feature_file "features/my_feature.feature"

  defgiven ~r/^some precondition$/, state do
    # Setup code
    {:ok, state}
  end

  defwhen ~r/^I do something$/, %{session: session} = state do
    session = MyPage.do_something(session)
    {:ok, %{state | session: session}}
  end

  defthen ~r/^something should happen$/, %{session: session} = state do
    assert MyPage.has_result?(session)
    {:ok, state}
  end
end
```

### 3. Create Page Objects (if needed)
Page objects encapsulate UI interactions:

```elixir
defmodule LibraryApp.Support.Pages.MyPage do
  use Wallaby.DSL
  import Wallaby.Query

  def visit(session) do
    visit(session, "/my-page")
  end

  def do_something(session) do
    click(session, button("Do It"))
  end

  def has_result?(session) do
    has?(session, css(".result"))
  end
end
```

## State Management

Each step receives and returns a `state` map. Common state keys:

- `session` - Wallaby browser session
- `current_user` - Currently logged in user
- `last_book`, `last_isbn`, etc. - Context from previous steps

Example:
```elixir
defwhen ~r/^I create a book$/, %{session: session, current_user: user} = state do
  book = create_book(user)
  {:ok, %{state | last_book: book}}
end

defthen ~r/^the book should be visible$/, %{last_book: book, session: session} = state do
  assert BookPage.has_book?(session, book.id)
  {:ok, state}
end
```

## Reusable Steps

Common steps (like authentication) can be extracted into modules:

```elixir
# In your test file:
defmodule LibraryApp.Features.BookManagementTest do
  use LibraryApp.FeatureCase
  use LibraryApp.Support.Steps.AuthSteps  # Import common auth steps

  # Now "Given I am logged in" step is available
end
```

## Multi-User Scenarios

For testing real-time features with multiple users:

```elixir
setup %{session: session} do
  # Create second session
  metadata = Phoenix.Ecto.SQL.Sandbox.metadata_for(LibraryApp.Repo, self())
  {:ok, session_bob} = Wallaby.start_session(metadata: metadata)

  {:ok, %{session: session, session_bob: session_bob}}
end

defgiven ~r/^Bob is viewing the catalog$/, %{session_bob: bob} = state do
  bob = bob |> LoginPage.login_as(bob_user) |> CatalogPage.visit()
  {:ok, %{state | session_bob: bob}}
end
```

## Mocking External Services

Use Agent-based mocks for external APIs:

```elixir
# Before the scenario
ISBNApi.mock_response("978-0-13-110362-7", {:ok, %{title: "Sample Book"}})

# In your application code, check if in test mode
if Mix.env() == :test do
  ISBNApi.fetch_metadata(isbn)
else
  RealISBNService.fetch_metadata(isbn)
end
```

## Best Practices

1. **Keep steps focused** - Each step should do one thing
2. **Use page objects** - Don't put CSS selectors in step definitions
3. **Share common steps** - Extract reusable steps into modules
4. **Use fixtures** - Create test data with `Fixtures` module
5. **Test data attributes** - Use `data-test` attributes for stable selectors
6. **Avoid sleep** - Use `assert_has/3` with timeout instead of `Process.sleep/1`

## Debugging

### View browser during test
```elixir
# Add to your step:
IO.inspect(Element.text(session, css("body")))
Wallaby.Browser.take_screenshot(session, name: "debug")
```

### Check database state
```elixir
defthen ~r/^debug$/, state do
  require IEx; IEx.pry()
  {:ok, state}
end
```

### Run with --trace
```bash
mix test --trace test/features/user_authentication_test.exs
```
