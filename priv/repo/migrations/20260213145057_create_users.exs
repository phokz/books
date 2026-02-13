defmodule LibraryApp.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    # Create role enum type
    execute "CREATE TYPE user_role AS ENUM ('user', 'admin')", "DROP TYPE user_role"

    create table(:users, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :email, :citext, null: false
      add :role, :user_role, null: false, default: "user"
      add :email_confirmed_at, :naive_datetime

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])
  end
end
