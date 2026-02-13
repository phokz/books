defmodule LibraryApp.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :role, Ecto.Enum, values: [:user, :admin], default: :user
    field :email_confirmed_at, :naive_datetime

    timestamps(type: :utc_datetime)
  end

  @doc """
  Changeset for user registration.
  """
  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :role])
    |> validate_email()
  end

  @doc """
  Changeset for updating user information.
  """
  def update_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :role, :email_confirmed_at])
    |> validate_email()
  end

  # Private helpers

  defp validate_email(changeset) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must be a valid email")
    |> validate_length(:email, max: 160)
    |> unsafe_validate_unique(:email, LibraryApp.Repo)
    |> unique_constraint(:email)
    |> update_change(:email, &String.downcase/1)
  end
end
