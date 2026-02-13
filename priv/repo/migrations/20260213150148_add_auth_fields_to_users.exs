defmodule LibraryApp.Repo.Migrations.AddAuthFieldsToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :hashed_password, :string
      add :confirmed_at, :utc_datetime
    end

    # Rename email_confirmed_at to match phx.gen.auth expectations if needed
    # Since phx.gen.auth uses confirmed_at, we'll keep email_confirmed_at for now
    # and handle the mapping in the schema
  end
end
