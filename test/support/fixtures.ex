defmodule LibraryApp.Support.Fixtures do
  @moduledoc """
  Test data factories for creating database records.

  This module provides helper functions to quickly create test data
  with sensible defaults while allowing customization through attributes.
  """

  alias LibraryApp.Repo
  alias LibraryApp.Accounts.User
  alias LibraryApp.Books.Book
  alias LibraryApp.Loans.Loan
  alias LibraryApp.Inventory.Shelf

  # ========================================
  # User Fixtures
  # ========================================

  @doc """
  Create a regular user.

  ## Examples

      iex> user()
      %User{email: "user1@example.com", role: :user}

      iex> user(%{email: "alice@example.com"})
      %User{email: "alice@example.com", role: :user}
  """
  def user(attrs \\ %{}) do
    email = Map.get(attrs, :email, unique_email())

    {:ok, user} =
      attrs
      |> Enum.into(%{
        email: email,
        role: :user,
        email_confirmed_at: DateTime.utc_now()
      })
      |> LibraryApp.Accounts.create_user()

    user
  end

  @doc """
  Create an admin user.
  """
  def admin_user(attrs \\ %{}) do
    user(Map.put(attrs, :role, :admin))
  end

  # ========================================
  # Book Fixtures
  # ========================================

  @doc """
  Create a book with optional custom attributes.

  ## Examples

      iex> book()
      %Book{title: "Sample Book 1", isbn: "978-0-13-110362-7"}

      iex> book(%{title: "Clean Code"})
      %Book{title: "Clean Code", isbn: "978-0-13-235088-4"}
  """
  def book(attrs \\ %{}) do
    title = Map.get(attrs, :title, "Sample Book #{System.unique_integer([:positive])}")

    {:ok, book} =
      attrs
      |> Enum.into(%{
        title: title,
        isbn: Map.get(attrs, :isbn, generate_isbn()),
        authors: ["Sample Author"],
        publisher: "Sample Publisher",
        publication_year: 2024,
        available: true
      })
      |> LibraryApp.Books.create_book()

    book
  end

  @doc """
  Create a book with signature (no ISBN).
  """
  def book_with_signature(attrs \\ %{}) do
    attrs
    |> Map.delete(:isbn)
    |> Map.put(:signature, Map.get(attrs, :signature, generate_signature()))
    |> book()
  end

  @doc """
  Create a borrowed book (book + loan).
  """
  def borrowed_book(borrower, attrs \\ %{}) do
    book = book(attrs)
    {:ok, loan} = LibraryApp.Loans.create_loan(%{
      book_id: book.id,
      user_id: borrower.id,
      borrowed_at: DateTime.utc_now()
    })

    {book, loan}
  end

  # ========================================
  # Shelf Fixtures
  # ========================================

  @doc """
  Create a shelf for inventory management.
  """
  def shelf(attrs \\ %{}) do
    shelf_id = Map.get(attrs, :shelf_id, "SHELF-#{System.unique_integer([:positive])}")

    {:ok, shelf} =
      attrs
      |> Enum.into(%{
        shelf_id: shelf_id,
        location: "Room A, Wall 1"
      })
      |> LibraryApp.Inventory.create_shelf()

    shelf
  end

  # ========================================
  # Private Helpers
  # ========================================

  defp unique_email do
    "user#{System.unique_integer([:positive])}@example.com"
  end

  defp generate_isbn do
    # Generate a valid ISBN-13 with 978 prefix
    base = "978#{:rand.uniform(999999999) |> to_string() |> String.pad_leading(9, "0")}"
    checksum = calculate_isbn_checksum(base)
    "#{base}#{checksum}"
  end

  defp calculate_isbn_checksum(base) do
    sum =
      base
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.reduce(0, fn {digit, index}, acc ->
        multiplier = if rem(index, 2) == 0, do: 1, else: 3
        acc + String.to_integer(digit) * multiplier
      end)

    rem(10 - rem(sum, 10), 10)
  end

  defp generate_signature do
    "#{:rand.uniform(999)}-#{:rand.uniform(99)}-#{:rand.uniform(999)}"
  end
end
