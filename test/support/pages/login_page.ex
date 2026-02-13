defmodule LibraryApp.Support.Pages.LoginPage do
  @moduledoc """
  Page object for login, registration, and magic link authentication.
  """

  use Wallaby.DSL

  import Wallaby.Query, only: [text_field: 1, button: 1, css: 1, css: 2]

  # ========================================
  # Navigation
  # ========================================

  def visit(session) do
    visit(session, "/login")
  end

  def visit_register(session) do
    visit(session, "/register")
  end

  # ========================================
  # Form Interactions
  # ========================================

  def fill_email(session, email) do
    fill_in(session, text_field("Email"), with: email)
  end

  def submit_registration(session) do
    click(session, button("Register"))
  end

  def request_magic_link(session) do
    click(session, button("Send Magic Link"))
  end

  # ========================================
  # Authentication Helpers
  # ========================================

  @doc """
  Directly log in as a user (bypasses magic link flow for test setup).

  This is useful for "Given I am logged in" steps where we don't need
  to test the actual login flow.
  """
  def login_as(session, user) do
    # Generate a valid token
    token = LibraryApp.Accounts.generate_magic_link_token(user)

    # Visit the magic link URL
    visit(session, "/auth/magic/#{token}")
  end

  # ========================================
  # Assertions / Checks
  # ========================================

  def logged_in?(session) do
    # Check for presence of logout button or user menu
    has?(session, css("[data-test='user-menu']")) ||
      has?(session, button("Logout"))
  end

  def on_page?(session) do
    # Check we're on the login page
    has?(session, css("[data-test='login-page']")) ||
      has?(session, css("", text: "Log In")) ||
      current_path(session) =~ ~r/\/(login|auth)/
  end

  def has_flash_message?(session, message) when is_binary(message) do
    has?(session, css(".flash-info", text: message))
  end

  def has_flash_message?(session, message_regex) when is_struct(message_regex, Regex) do
    session
    |> find(css(".flash-info"), fn element ->
      element
      |> Element.text()
      |> then(&Regex.match?(message_regex, &1))
    end)
    |> case do
      {:ok, _} -> true
      {:error, _} -> false
    end
  end

  def has_error_message?(session, message) when is_binary(message) do
    has?(session, css(".flash-error", text: message)) ||
      has?(session, css(".alert-error", text: message))
  end

  def has_error_message?(session, message_regex) when is_struct(message_regex, Regex) do
    error_selectors = [".flash-error", ".alert-error", ".error-message"]

    Enum.any?(error_selectors, fn selector ->
      case find(session, css(selector)) do
        {:ok, element} ->
          element
          |> Element.text()
          |> then(&Regex.match?(message_regex, &1))

        {:error, _} ->
          false
      end
    end)
  end

  def has_magic_link_form?(session) do
    has?(session, text_field("Email")) &&
      has?(session, button("Send Magic Link"))
  end
end
