defmodule LibraryAppWeb.UserAuthTest do
  use LibraryAppWeb.ConnCase, async: true

  alias LibraryApp.Accounts

  @moduledoc """
  Tests for user authentication based on features/user_authentication.feature
  """

  describe "user registration" do
    test "creates account with valid email", %{conn: conn} do
      email = "user@example.com"

      # Register user
      {:ok, user} = Accounts.register_user(%{email: email})

      # Verify account was created
      assert user.email == email
      assert user.id != nil
    end
  end

  describe "magic link authentication" do
    setup do
      {:ok, user} = Accounts.register_user(%{email: "test@example.com"})
      %{user: user}
    end

    test "generates magic link token", %{user: user} do
      token = Accounts.generate_magic_link_token(user)

      assert is_binary(token)
      assert byte_size(token) > 0
    end

    test "verifies valid magic link token", %{user: user} do
      token = Accounts.generate_magic_link_token(user)

      assert {:ok, verified_user} = Accounts.verify_magic_link_token(token)
      assert verified_user.id == user.id
    end

    test "rejects expired magic link token", %{user: user} do
      # Generate token that's already expired (3 hours old, validity is 2 hours)
      token = Accounts.generate_magic_link_token(user, expires_in: -10800)

      assert {:error, :invalid_token} = Accounts.verify_magic_link_token(token)
    end

    test "token can only be used once", %{user: user} do
      token = Accounts.generate_magic_link_token(user)

      # First use should succeed
      assert {:ok, _user} = Accounts.verify_magic_link_token(token)

      # Second use should fail (token deleted)
      assert {:error, :invalid_token} = Accounts.verify_magic_link_token(token)
    end
  end

  describe "session management" do
    setup do
      {:ok, user} = Accounts.register_user(%{email: "session@example.com"})
      %{user: user}
    end

    test "generates session token for user", %{user: user} do
      token = Accounts.generate_user_session_token(user)

      assert is_binary(token)
      assert byte_size(token) > 0
    end

    test "retrieves user by valid session token", %{user: user} do
      token = Accounts.generate_user_session_token(user)

      assert {session_user, _inserted_at} = Accounts.get_user_by_session_token(token)
      assert session_user.id == user.id
    end

    test "deletes session token on logout", %{user: user} do
      token = Accounts.generate_user_session_token(user)

      # Verify token works
      assert {_user, _time} = Accounts.get_user_by_session_token(token)

      # Delete token
      Accounts.delete_user_session_token(token)

      # Verify token no longer works
      assert Accounts.get_user_by_session_token(token) == nil
    end
  end
end
