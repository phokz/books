defmodule LibraryApp.Books.Book do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "books" do
    field :isbn, :string
    field :signature, :string
    field :title, :string
    field :authors, {:array, :string}, default: []
    field :publication_year, :integer
    field :publisher, :string
    field :shelf_id, :string
    field :metadata, :map, default: %{}

    timestamps(type: :utc_datetime)
  end

  @doc """
  Changeset for creating or updating a book.
  """
  def changeset(book, attrs) do
    book
    |> cast(attrs, [:isbn, :signature, :title, :authors, :publication_year, :publisher, :shelf_id, :metadata])
    |> validate_required([:title])
    |> validate_isbn_or_signature()
    |> validate_format(:isbn, ~r/^97[89]-?\d{1,5}-?\d{1,7}-?\d{1,7}-?\d$/,
      message: "must be a valid ISBN-13 format"
    )
    |> unique_constraint(:isbn)
  end

  defp validate_isbn_or_signature(changeset) do
    isbn = get_field(changeset, :isbn)
    signature = get_field(changeset, :signature)

    if is_nil(isbn) && is_nil(signature) do
      add_error(changeset, :isbn, "either ISBN or signature must be provided")
    else
      changeset
    end
  end
end
