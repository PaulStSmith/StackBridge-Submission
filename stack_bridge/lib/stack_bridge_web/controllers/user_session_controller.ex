defmodule StackBridgeWeb.UserSessionController do
  use StackBridgeWeb, :controller

  alias StackBridge.Accounts
  alias StackBridgeWeb.UserAuth

  @doc "Authenticate submitted credentials or a one-time link through the shared session boundary."
  def create(conn, %{"_action" => "confirmed"} = params) do
    create(conn, params, "User confirmed successfully.")
  end

  # Authenticate submitted credentials or a one-time link through the shared session boundary.
  def create(conn, params) do
    create(conn, params, "Welcome back!")
  end

  # magic link login
  # Authenticate submitted credentials or a one-time link through the shared session boundary.
  defp create(conn, %{"user" => %{"token" => token} = user_params}, info) do
    case Accounts.login_user_by_magic_link(token) do
      {:ok, {user, tokens_to_disconnect}} ->
        UserAuth.disconnect_sessions(tokens_to_disconnect)

        conn
        |> put_flash(:info, info)
        |> UserAuth.log_in_user(user, user_params)

      _ ->
        conn
        |> put_flash(:error, "The link is invalid or it has expired.")
        |> redirect(to: ~p"/users/log-in")
    end
  end

  # email + password login
  # Authenticate submitted credentials or a one-time link through the shared session boundary.
  defp create(conn, %{"user" => user_params}, info) do
    %{"email" => email, "password" => password} = user_params

    if user = Accounts.get_user_by_email_and_password(email, password) do
      conn
      |> put_flash(:info, info)
      |> UserAuth.log_in_user(user, user_params)
    else
      # In order to prevent user enumeration attacks, don't disclose whether the email is registered.
      conn
      |> put_flash(:error, "Invalid email or password")
      |> put_flash(:email, String.slice(email, 0, 160))
      |> redirect(to: ~p"/users/log-in")
    end
  end

  @doc "Require recent authentication and revoke older sessions after a password change."
  def update_password(conn, %{"user" => user_params}) do
    user = conn.assigns.current_scope.user
    validation = Accounts.change_settings_password(user, user_params, hash_password: false)

    if Accounts.sudo_mode?(user) and validation.valid? do
      case Accounts.update_user_password(user, user_params) do
        {:ok, {updated, expired_tokens}} ->
          # Revoke all older sessions; derive the replacement identity from the server,
          # never a hidden email field supplied by the browser.
          UserAuth.disconnect_sessions(expired_tokens)

          conn
          |> put_session(:user_return_to, ~p"/users/settings")
          |> put_flash(:info, "Password updated successfully!")
          |> UserAuth.log_in_user(%{updated | authenticated_at: DateTime.utc_now(:second)})

        {:error, _} ->
          password_failure(conn)
      end
    else
      password_failure(conn)
    end
  end

  # Forged direct POSTs and stale credentials fail without changing a password or raising.
  defp password_failure(conn),
    do:
      conn
      |> put_flash(
        :error,
        "Password not changed. Check your current password and new password, then try again."
      )
      |> redirect(to: ~p"/users/settings")

  @doc "Revoke the current session, disconnect its LiveViews and remove browser authentication cookies."
  def delete(conn, _params) do
    conn
    |> put_flash(:info, "Logged out successfully.")
    |> UserAuth.log_out_user()
  end
end
