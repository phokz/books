defmodule LibraryApp.Support.Steps.AuthSteps do
  @moduledoc """
  Reusable authentication steps that can be imported into any feature test.

  This module provides common Given/When/Then steps for authentication
  that are used across multiple features (not just user_authentication.feature).

  ## Usage

      defmodule LibraryApp.Features.BookManagementTest do
        use LibraryApp.FeatureCase
        import LibraryApp.Support.Steps.AuthSteps

        # Now you can use steps like:
        # defgiven ~r/^I am logged in$/, ...
      end
  """

  import Cabbage.Helpers
  alias LibraryApp.Support.Pages.LoginPage

  @doc """
  Step: Given I am logged in

  Generic login without specifying user - creates a regular user.
  """
  defmacro given_i_am_logged_in do
    quote do
      defgiven ~r/^I am logged in$/,
               %{session: session} = state do
        user = LibraryApp.Support.Fixtures.user()
        session = LoginPage.login_as(session, user)

        {:ok, %{state | current_user: user, session: session}}
      end
    end
  end

  @doc """
  Step: Given I am logged in as "email@example.com"

  Login as a specific user by email.
  """
  defmacro given_i_am_logged_in_as_email do
    quote do
      defgiven ~r/^I am logged in as "(?<email>[^"]+)"$/,
               %{session: session} = state,
               %{email: email} do
        user = LibraryApp.Support.Fixtures.user(%{email: email})
        session = LoginPage.login_as(session, user)

        {:ok, %{state | current_user: user, session: session}}
      end
    end
  end

  @doc """
  Step: Given I am logged in as an administrator

  Login as an admin user.
  """
  defmacro given_i_am_logged_in_as_admin do
    quote do
      defgiven ~r/^I am logged in as an? administrator$/,
               %{session: session} = state do
        admin = LibraryApp.Support.Fixtures.admin_user()
        session = LoginPage.login_as(session, admin)

        {:ok, %{state | current_user: admin, session: session}}
      end
    end
  end

  @doc """
  Step: Given a user exists with email "email@example.com"

  Create a user but don't log in.
  """
  defmacro given_user_exists_with_email do
    quote do
      defgiven ~r/^a user exists with email "(?<email>[^"]+)"$/,
               state,
               %{email: email} do
        user = LibraryApp.Support.Fixtures.user(%{email: email})

        {:ok, Map.put(state, :user, user)}
      end
    end
  end

  @doc """
  Helper to use all common auth steps at once.
  """
  defmacro __using__(_opts) do
    quote do
      import LibraryApp.Support.Steps.AuthSteps

      given_i_am_logged_in()
      given_i_am_logged_in_as_email()
      given_i_am_logged_in_as_admin()
      given_user_exists_with_email()
    end
  end
end
