defmodule LibraryApp.Repo.Migrations.AddAuthenticatedAtToUserTokens do
  use Ecto.Migration

  def change do
    alter table(:user_tokens) do
      add :authenticated_at, :utc_datetime
    end
  end
end
