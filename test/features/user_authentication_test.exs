defmodule LibraryApp.Features.UserAuthenticationTest do
  use LibraryApp.FeatureCase

  alias LibraryApp.Support.Pages.{LoginPage, DashboardPage}
  alias LibraryApp.Support.Steps.AuthSteps

  # Link to the feature file (for documentation only)
  # See: features/user_authentication.feature
  @moduletag :feature

  # ====================
  # Scenario: User registration
  # ====================

  defwhen ~r/^I register with email "(?<email>[^"]+)"$/,
          %{session: session} = state,
          %{email: email} do
    session =
      session
      |> LoginPage.visit_register()
      |> LoginPage.fill_email(email)
      |> LoginPage.submit_registration()

    {:ok, %{state | session: session, registered_email: email}}
  end

  defthen ~r/^my account should be created$/,
          %{registered_email: email} = state do
    user = LibraryApp.Accounts.get_user_by_email(email)
    assert user != nil
    assert user.email == email

    {:ok, state}
  end

  defthen ~r/^I should receive a welcome message$/,
          %{session: session} = state do
    assert LoginPage.has_flash_message?(session, "Welcome! Please check your email for the magic link.")

    {:ok, state}
  end

  # ====================
  # Scenario: Login with magic link
  # ====================

  defgiven ~r/^I have an account with email "(?<email>[^"]+)"$/,
           state,
           %{email: email} do
    user = Fixtures.user(%{email: email})

    {:ok, Map.put(state, :user, user)}
  end

  defwhen ~r/^I request a magic link login$/,
          %{session: session, user: user} = state do
    session =
      session
      |> LoginPage.visit()
      |> LoginPage.fill_email(user.email)
      |> LoginPage.request_magic_link()

    {:ok, %{state | session: session}}
  end

  defthen ~r/^a magic link email should be sent to "(?<email>[^"]+)"$/,
          state,
          %{email: email} do
    # Check that email was sent (using Swoosh.TestAssertions or Bamboo.Test)
    assert_email_sent(to: email, subject: ~r/Magic link/i)

    {:ok, state}
  end

  defwhen ~r/^I click the magic link$/,
          %{session: session, user: user} = state do
    # Generate magic link token
    token = LibraryApp.Accounts.generate_magic_link_token(user)

    session = visit(session, "/auth/magic/#{token}")

    {:ok, %{state | session: session}}
  end

  defthen ~r/^I should be logged in$/,
          %{session: session} = state do
    assert LoginPage.logged_in?(session)

    {:ok, state}
  end

  defthen ~r/^I should see my dashboard$/,
          %{session: session} = state do
    assert DashboardPage.on_page?(session)

    {:ok, state}
  end

  # ====================
  # Scenario: Magic link expires
  # ====================

  defand ~r/^I requested a magic link (?<hours>\d+) hours? ago$/,
         %{user: user} = state,
         %{hours: hours} do
    hours_int = String.to_integer(hours)

    # Create expired token
    expired_token = LibraryApp.Accounts.generate_magic_link_token(
      user,
      expires_in: -hours_int * 3600
    )

    {:ok, Map.put(state, :expired_token, expired_token)}
  end

  defwhen ~r/^I click the expired magic link$/,
          %{session: session, expired_token: token} = state do
    session = visit(session, "/auth/magic/#{token}")

    {:ok, %{state | session: session}}
  end

  defthen ~r/^I should see an error message about expiration$/,
          %{session: session} = state do
    assert LoginPage.has_error_message?(session, ~r/expired|invalid/i)

    {:ok, state}
  end

  defthen ~r/^I should be able to request a new magic link$/,
          %{session: session} = state do
    assert LoginPage.has_magic_link_form?(session)

    {:ok, state}
  end

  # ====================
  # Scenario: Session persistence
  # ====================

  defgiven ~r/^I am logged in as "(?<email>[^"]+)"$/,
           %{session: session} = state,
           %{email: email} do
    user = Fixtures.user(%{email: email})
    session = LoginPage.login_as(session, user)

    {:ok, %{state | current_user: user, session: session}}
  end

  defwhen ~r/^I navigate to different pages$/,
          %{session: session} = state do
    # Navigate to multiple pages
    session =
      session
      |> visit("/books")
      |> visit("/books/new")
      |> visit("/my-books")

    {:ok, %{state | session: session}}
  end

  defthen ~r/^I should remain logged in$/,
          %{session: session} = state do
    assert LoginPage.logged_in?(session)

    {:ok, state}
  end

  defthen ~r/^I should see my user information$/,
          %{session: session, current_user: user} = state do
    assert DashboardPage.has_user_email?(session, user.email)

    {:ok, state}
  end

  # ====================
  # Scenario: Logout
  # ====================

  defwhen ~r/^I logout$/,
          %{session: session} = state do
    session = DashboardPage.click_logout(session)

    {:ok, %{state | session: session}}
  end

  defthen ~r/^I should be logged out$/,
          %{session: session} = state do
    refute LoginPage.logged_in?(session)

    {:ok, state}
  end

  defthen ~r/^I should be redirected to the login page$/,
          %{session: session} = state do
    assert LoginPage.on_page?(session)

    {:ok, state}
  end

  defthen ~r/^I should not be able to access protected pages$/,
          %{session: session} = state do
    session = visit(session, "/my-books")

    # Should be redirected to login
    assert LoginPage.on_page?(session)
    assert LoginPage.has_error_message?(session, ~r/must be logged in/i)

    {:ok, state}
  end
end
