defmodule LibraryApp.FeatureCase do
  @moduledoc """
  Base test case for all Cabbage feature tests.

  This module sets up the test environment including:
  - Database sandbox for isolated test data
  - Wallaby session for browser automation
  - Mock services reset
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      use Cabbage.Feature
      # use Wallaby.Feature  # Commented until ChromeDriver is installed

      import Ecto
      import Ecto.Changeset
      import Ecto.Query

      import LibraryApp.Support.Fixtures

      alias LibraryApp.Repo
      alias LibraryApp.Support.Pages.{
        LoginPage,
        DashboardPage,
        BookPage,
        CatalogPage,
        BorrowingPage,
        InventoryPage
      }

      # Make assertions available
      import ExUnit.Assertions
      import LibraryApp.Support.Assertions.EmailAssertions

      # Wallaby DSL
      import Wallaby.Browser
      import Wallaby.Query, only: [css: 1, css: 2, text: 1, button: 1, link: 1, fillable_field: 1]
    end
  end

  setup tags do
    # Database sandbox checkout
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(LibraryApp.Repo)

    unless tags[:async] do
      Ecto.Adapters.SQL.Sandbox.mode(LibraryApp.Repo, {:shared, self()})
    end

    # Start Wallaby session with sandbox metadata
    metadata = Phoenix.Ecto.SQL.Sandbox.metadata_for(LibraryApp.Repo, self())
    {:ok, session} = Wallaby.start_session(metadata: metadata)

    # Reset mocks before each scenario
    LibraryApp.Support.Mocks.ISBNApi.reset()
    LibraryApp.Support.Mocks.QRScanner.reset()

    # Clear any leftover emails
    clear_test_emails()

    # Return initial state
    {:ok, %{session: session}}
  end

  # Helper for clearing test emails (implementation depends on email library)
  defp clear_test_emails do
    # For Swoosh:
    # Swoosh.TestMailer.clear()

    # For Bamboo:
    # :ok
    :ok
  end
end
