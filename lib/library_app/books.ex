defmodule LibraryApp.Books do
  @moduledoc """
  The Books context for managing the library catalog.
  """

  import Ecto.Query, warn: false
  alias LibraryApp.Repo
  alias LibraryApp.Books.Book

  @doc """
  Returns the list of books.

  ## Examples

      iex> list_books()
      [%Book{}, ...]

  """
  def list_books do
    Repo.all(Book)
  end

  @doc """
  Gets a single book.

  Raises `Ecto.NoResultsError` if the Book does not exist.

  ## Examples

      iex> get_book!(123)
      %Book{}

      iex> get_book!(456)
      ** (Ecto.NoResultsError)

  """
  def get_book!(id), do: Repo.get!(Book, id)

  @doc """
  Gets a book by ISBN.

  ## Examples

      iex> get_book_by_isbn("978-0-13-110362-7")
      %Book{}

      iex> get_book_by_isbn("999-9-99-999999-9")
      nil

  """
  def get_book_by_isbn(isbn) when is_binary(isbn) do
    Repo.get_by(Book, isbn: isbn)
  end

  @doc """
  Gets a book by signature.

  ## Examples

      iex> get_book_by_signature("123-45-678")
      %Book{}

      iex> get_book_by_signature("999-99-999")
      nil

  """
  def get_book_by_signature(signature) when is_binary(signature) do
    Repo.get_by(Book, signature: signature)
  end

  @doc """
  Creates a book.

  ## Examples

      iex> create_book(%{field: value})
      {:ok, %Book{}}

      iex> create_book(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_book(attrs \\ %{}) do
    %Book{}
    |> Book.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a book.

  ## Examples

      iex> update_book(book, %{field: new_value})
      {:ok, %Book{}}

      iex> update_book(book, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_book(%Book{} = book, attrs) do
    book
    |> Book.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a book.

  ## Examples

      iex> delete_book(book)
      {:ok, %Book{}}

      iex> delete_book(book)
      {:error, %Ecto.Changeset{}}

  """
  def delete_book(%Book{} = book) do
    Repo.delete(book)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking book changes.

  ## Examples

      iex> change_book(book)
      %Ecto.Changeset{data: %Book{}}

  """
  def change_book(%Book{} = book, attrs \\ %{}) do
    Book.changeset(book, attrs)
  end

  @doc """
  Searches for books by title, author, ISBN, or signature.

  ## Examples

      iex> search_books("pragmatic")
      [%Book{title: "The Pragmatic Programmer"}, ...]

  """
  def search_books(query) when is_binary(query) do
    search_term = "%#{query}%"

    from(b in Book,
      where:
        ilike(b.title, ^search_term) or
        ilike(b.isbn, ^search_term) or
        ilike(b.signature, ^search_term) or
        fragment("? @> ARRAY[?]::varchar[]", b.authors, ^query)
    )
    |> Repo.all()
  end

  @doc """
  Returns available books (not currently borrowed).
  This will be implemented after the Loans context is created.
  """
  def list_available_books do
    # TODO: Join with loans table and filter out borrowed books
    list_books()
  end
end
