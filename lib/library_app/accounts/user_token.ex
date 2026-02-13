defmodule LibraryApp.Accounts.UserToken do
  use Ecto.Schema
  import Ecto.Query
  alias LibraryApp.Accounts.UserToken

  @hash_algorithm :sha256
  @rand_size 32

  # Magic link tokens expire in 2 hours
  @magic_link_validity_in_seconds 7200

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "user_tokens" do
    field :token, :binary
    field :context, :string
    field :sent_to, :string
    field :authenticated_at, :utc_datetime
    belongs_to :user, LibraryApp.Accounts.User

    timestamps(updated_at: false, type: :utc_datetime)
  end

  @doc """
  Generates a token that will be sent to the user's email.
  """
  def build_email_token(user, context) do
    build_hashed_token(user, context, user.email)
  end

  defp build_hashed_token(user, context, sent_to) do
    token = :crypto.strong_rand_bytes(@rand_size)
    hashed_token = :crypto.hash(@hash_algorithm, token)

    {Base.url_encode64(token, padding: false),
     %UserToken{
       token: hashed_token,
       context: context,
       sent_to: sent_to,
       user_id: user.id
     }}
  end

  @doc """
  Checks if the token is valid and returns its underlying lookup query.

  The query returns the user found by the token, if any.

  The given token is valid if it matches its hashed counterpart in the
  database and has not expired (based on the context). The context
  determines the expiration time.
  """
  def verify_email_token_query(token, context) do
    case Base.url_decode64(token, padding: false) do
      {:ok, decoded_token} ->
        hashed_token = :crypto.hash(@hash_algorithm, decoded_token)
        query = from token in token_and_context_query(hashed_token, context), join: user in assoc(token, :user), where: token.inserted_at > ago(@magic_link_validity_in_seconds, "second"), select: user

        {:ok, query}

      :error ->
        :error
    end
  end

  @doc """
  Returns the token struct for the given token value and context.
  """
  def token_and_context_query(token, context) do
    from UserToken, where: [token: ^token, context: ^context]
  end

  @doc """
  Gets all tokens for the given user for the given contexts.
  """
  def user_and_contexts_query(user, contexts) do
    from t in UserToken, where: t.user_id == ^user.id and t.context in ^contexts
  end

  @doc """
  Verifies a change email token and returns its underlying lookup query.
  """
  def verify_change_email_token_query(token, context) do
    verify_email_token_query(token, context)
  end

  @doc """
  Builds a session token for the user.
  """
  def build_session_token(user) do
    token = :crypto.strong_rand_bytes(@rand_size)
    authenticated_at = user.authenticated_at || DateTime.utc_now(:second)
    {token, %UserToken{token: token, context: "session", user_id: user.id, authenticated_at: authenticated_at}}
  end

  @doc """
  Verifies a session token and returns its underlying lookup query.

  Returns {user_with_authenticated_at, token_inserted_at}.
  The user struct includes the authenticated_at timestamp from the token.
  """
  def verify_session_token_query(token) do
    query =
      from token in by_token_and_context_query(token, "session"),
        join: user in assoc(token, :user),
        select: {%{user | authenticated_at: token.authenticated_at}, token.inserted_at}

    {:ok, query}
  end

  @doc """
  Verifies a magic link token and returns its underlying lookup query.
  Returns both the user and token for deletion purposes.
  """
  def verify_magic_link_token_query(token) do
    verify_email_token_with_user_query(token, "login")
  end

  @doc """
  Verifies an email token and returns query that selects both user and token.
  This is useful when you need to delete the token after verification.
  """
  def verify_email_token_with_user_query(token, context) do
    case Base.url_decode64(token, padding: false) do
      {:ok, decoded_token} ->
        hashed_token = :crypto.hash(@hash_algorithm, decoded_token)

        query =
          from token in token_and_context_query(hashed_token, context),
            join: user in assoc(token, :user),
            where: token.inserted_at > ago(@magic_link_validity_in_seconds, "second"),
            select: {user, token}

        {:ok, query}

      :error ->
        :error
    end
  end

  defp by_token_and_context_query(token, context) do
    from UserToken, where: [token: ^token, context: ^context]
  end
end
