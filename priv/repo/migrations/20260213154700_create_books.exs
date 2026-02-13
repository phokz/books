defmodule LibraryApp.Repo.Migrations.CreateBooks do
  use Ecto.Migration

  def change do
    create table(:books, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :isbn, :string
      add :signature, :string
      add :title, :string, null: false
      add :authors, {:array, :string}, default: []
      add :publication_year, :integer
      add :publisher, :string
      add :shelf_id, :string
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:books, [:isbn])
    create index(:books, [:signature])
    create index(:books, [:title])
    create index(:books, [:shelf_id])
  end
end
