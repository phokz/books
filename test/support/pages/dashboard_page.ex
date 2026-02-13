defmodule LibraryApp.Support.Pages.DashboardPage do
  @moduledoc """
  Page object for the user dashboard.
  """

  use Wallaby.DSL

  import Wallaby.Query, only: [button: 1, link: 1, css: 1, css: 2]

  # ========================================
  # Navigation
  # ========================================

  def visit(session) do
    visit(session, "/dashboard")
  end

  # ========================================
  # Interactions
  # ========================================

  def click_logout(session) do
    session
    |> click(button("Logout"))
  end

  # Alternative: if logout is in a dropdown menu
  def click_logout_from_menu(session) do
    session
    |> click(css("[data-test='user-menu']"))
    |> click(link("Logout"))
  end

  # ========================================
  # Assertions / Checks
  # ========================================

  def on_page?(session) do
    has?(session, css("[data-test='dashboard']")) ||
      current_path(session) == "/dashboard" ||
      has?(session, css("", text: "Dashboard"))
  end

  def has_user_email?(session, email) do
    has?(session, css("[data-test='user-email']", text: email)) ||
      has?(session, css("", text: email))
  end

  def has_user_name?(session, name) do
    has?(session, css("[data-test='user-name']", text: name))
  end
end
