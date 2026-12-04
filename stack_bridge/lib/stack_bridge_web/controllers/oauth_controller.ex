defmodule StackBridgeWeb.OAuthController do
  @moduledoc "Single-use OAuth handshakes and explicit account linking, with no provider tokens in sessions."
  use StackBridgeWeb, :controller
  alias StackBridge.Accounts
  alias StackBridge.Accounts.{OAuth, Social}
  alias StackBridgeWeb.UserAuth

  @doc "Starts an allowlisted sign-in or explicitly requested, recently authenticated link."
  def request(conn, %{"provider" => provider} = params) do
    scope = conn.assigns.current_scope
    photo? = provider == "microsoft" and params["intent"] == "photo"
    linking? = params["intent"] in ["link", "photo"]

    photo_allowed? =
      not photo? or
        (not is_nil(scope) and
           Enum.any?(
             StackBridge.Accounts.Profile.identities(scope),
             &(&1.provider == "microsoft")
           ))

    if photo_allowed? and
         ((linking? and not is_nil(scope) and Accounts.sudo_mode?(scope.user)) or
            (not linking? and is_nil(scope))) do
      authorization =
        if photo?,
          do: client().authorize_photo(callback_url(provider)),
          else: client().authorize(provider, callback_url(provider))

      case authorization do
        {:ok, %{url: url, session_params: session_params}} ->
          attempt = %{
            provider: provider,
            params: session_params,
            issued_at: System.system_time(:second),
            link_user_id: if(linking?, do: scope.user.id),
            import_photo: photo?
          }

          conn |> put_session(:oauth_attempt, attempt) |> redirect(external: url)

        _ ->
          failed(conn)
      end
    else
      failed(conn)
    end
  end

  @doc "Consumes the handshake, verifies its browser/account binding, then creates an application session."
  def callback(conn, %{"provider" => provider} = params) do
    attempt = get_session(conn, :oauth_attempt)
    conn = delete_session(conn, :oauth_attempt)

    with %{provider: ^provider, params: stored, issued_at: issued, link_user_id: link_id} <-
           attempt,
         true <- (System.system_time(:second) - issued) in 0..600,
         {:ok, scope} <- linking_scope(conn.assigns.current_scope, link_id),
         {:ok, claims} <-
           callback_claims(provider, params, stored, Map.get(attempt, :import_photo, false)),
         {:ok, user} <- Social.authenticate(provider, claims, scope) do
      if scope do
        conn
        |> put_flash(
          :info,
          if(Map.get(attempt, :import_photo),
            do:
              "Microsoft photo import completed. If a photo was available, choose Microsoft photo below.",
            else: "Sign-in provider connected."
          )
        )
        |> redirect(to: ~p"/users/settings")
      else
        UserAuth.log_in_user(conn, user)
      end
    else
      {:error, {:confirm_email, user}} ->
        confirm_email(conn, user)

      {:error, :use_email_login} ->
        conn
        |> put_flash(
          :error,
          "Sign in by email first, then connect this provider in Account settings."
        )
        |> redirect(to: ~p"/users/log-in")

      _ ->
        failed(conn)
    end
  end

  # Optional photo permission is bound to the signed handshake, never callback query flags.
  defp callback_claims(provider, params, stored, true),
    do: client().callback(provider, callback_url(provider), params, stored, true)

  # Ordinary sign-in retains its original scope and discards all provider tokens.
  defp callback_claims(provider, params, stored, false),
    do: client().callback(provider, callback_url(provider), params, stored)

  # Signed-in linking cannot be replayed after another account takes over the browser.
  defp linking_scope(%{user: %{id: id}} = scope, id), do: {:ok, scope}
  # A sign-in attempt started anonymously cannot overwrite a newly signed-in account.
  defp linking_scope(nil, nil), do: {:ok, nil}
  # Any browser/account mismatch invalidates the entire handshake.
  defp linking_scope(_, _), do: {:error, :account_changed}

  # Provider claims without verified email require proof through our existing one-time links.
  defp confirm_email(conn, user) do
    case Accounts.deliver_login_instructions(user, &url(~p"/users/log-in/#{&1}")) do
      {:ok, _} ->
        conn
        |> put_flash(:info, "Check your email to confirm your account before signing in.")
        |> redirect(to: ~p"/users/log-in")

      _ ->
        failed(conn)
    end
  end

  # Callback addresses derive from trusted endpoint configuration, never Host headers or return URLs.
  defp callback_url(provider),
    do: StackBridgeWeb.Endpoint.url() <> "/auth/" <> provider <> "/callback"

  # Tests inject a local client; production always delegates protocol validation to Assent.
  defp client, do: Application.get_env(:stack_bridge, :oauth_client, OAuth)
  # Do not expose token responses or exception details in HTML, flash messages or logs.
  defp failed(conn),
    do:
      conn
      |> put_flash(
        :error,
        "Social sign-in could not be completed. Try again or use email sign-in."
      )
      |> redirect(to: ~p"/users/log-in")
end
