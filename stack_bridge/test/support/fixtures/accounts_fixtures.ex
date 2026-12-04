defmodule StackBridge.AccountsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `StackBridge.Accounts` context.
  """

  import Ecto.Query

  alias StackBridge.Accounts
  alias StackBridge.Accounts.Scope

  @doc "Generate an isolated synthetic address so account tests cannot collide."
  def unique_user_email, do: "user#{System.unique_integer()}@example.com"
  @doc "Provide a synthetic password meeting the generated account rules."
  def valid_user_password, do: "hello world!"

  @doc "Merge explicit fixture overrides with valid synthetic account attributes."
  def valid_user_attributes(attrs \\ %{}) do
    Enum.into(attrs, %{
      email: unique_user_email()
    })
  end

  @doc "Create an account that has not yet proved ownership of its email."
  def unconfirmed_user_fixture(attrs \\ %{}) do
    {:ok, user} =
      attrs
      |> valid_user_attributes()
      |> Accounts.register_user()

    user
  end

  @doc "Create and confirm a synthetic account through the real one-time token flow."
  def user_fixture(attrs \\ %{}) do
    user = unconfirmed_user_fixture(attrs)

    token =
      extract_user_token(fn url ->
        Accounts.deliver_login_instructions(user, url)
      end)

    {:ok, {user, _expired_tokens}} =
      Accounts.login_user_by_magic_link(token)

    user
  end

  @doc "Wrap a synthetic account in the same scope used by authenticated requests."
  def user_scope_fixture do
    user = user_fixture()
    user_scope_fixture(user)
  end

  # Wrap a synthetic account in the same scope used by authenticated requests.
  def user_scope_fixture(user) do
    Scope.for_user(user)
  end

  @doc "Enable password sign-in on a confirmed fixture through the account context."
  def set_password(user) do
    {:ok, {user, _expired_tokens}} =
      Accounts.update_user_password(user, %{password: valid_user_password()})

    user
  end

  @doc "Capture a synthetic email token in memory without requiring an external mailbox."
  def extract_user_token(fun) do
    {:ok, captured_email} = fun.(&"[TOKEN]#{&1}[TOKEN]")
    [_, token | _] = String.split(captured_email.text_body, "[TOKEN]")
    token
  end

  @doc "Set a synthetic authentication timestamp for expiry and sudo-mode tests."
  def override_token_authenticated_at(token, authenticated_at) when is_binary(token) do
    StackBridge.Repo.update_all(
      from(t in Accounts.UserToken,
        where: t.token == ^token
      ),
      set: [authenticated_at: authenticated_at]
    )
  end

  @doc "Persist a synthetic hashed login token and return its test-only bearer value."
  def generate_user_magic_link_token(user) do
    {encoded_token, user_token} = Accounts.UserToken.build_email_token(user, "login")
    StackBridge.Repo.insert!(user_token)
    {encoded_token, user_token.token}
  end

  @doc "Shift fixture token timestamps to exercise expiration without sleeping."
  def offset_user_token(token, amount_to_add, unit) do
    dt = DateTime.add(DateTime.utc_now(:second), amount_to_add, unit)

    StackBridge.Repo.update_all(
      from(ut in Accounts.UserToken, where: ut.token == ^token),
      set: [inserted_at: dt, authenticated_at: dt]
    )
  end
end
