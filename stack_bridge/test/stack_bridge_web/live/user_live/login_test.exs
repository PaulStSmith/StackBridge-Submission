defmodule StackBridgeWeb.UserLive.LoginTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest
  import StackBridge.AccountsFixtures
  alias StackBridge.Accounts

  # Exercise the same email-first transition as the browser before using second-step controls.
  defp choose_email(view, email) do
    view |> form("#login_form_email", user: %{email: email}) |> render_submit()
  end

  test "email comes first and changing email clears the password step", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/users/log-in")
    assert has_element?(view, "#login_form_email input[type=email]")
    refute has_element?(view, "input[type=password]")
    choose_email(view, "learner@example.com")
    assert has_element?(view, "#selected-email", "learner@example.com")
    assert has_element?(view, "#login_form_password input[type=checkbox]")
    assert has_element?(view, "button", "Verify password")
    assert has_element?(view, "button", "Send login link")
    view |> element("button", "Change email") |> render_click()
    assert has_element?(view, "#login-email[value='learner@example.com']")
    refute has_element?(view, "input[type=password]")
    choose_email(view, "another@example.com")
    assert has_element?(view, "#selected-email", "another@example.com")
  end

  test "malformed email cannot advance, while unknown valid email can", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/users/log-in")
    choose_email(view, "invalid")
    assert has_element?(view, "#login_form_email")
    choose_email(view, "unknown@example.com")
    assert has_element?(view, "#login_form_password")
  end

  test "login link uses selected email despite a forged hidden value", %{conn: conn} do
    user = user_fixture()
    other = user_fixture()
    {:ok, view, _} = live(conn, ~p"/users/log-in")
    choose_email(view, user.email)

    {:ok, _, html} =
      view
      |> form("#login_form_magic")
      |> render_submit(%{"user" => %{"email" => other.email}})
      |> follow_redirect(conn, ~p"/users/log-in")

    assert html =~ "If your email is in our system"
    assert StackBridge.Repo.get_by!(Accounts.UserToken, user_id: user.id).context == "login"
    refute StackBridge.Repo.get_by(Accounts.UserToken, user_id: other.id)
  end

  test "unknown email gets the same link response without requiring a password", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/users/log-in")
    choose_email(view, "unknown@example.com")

    {:ok, _, html} =
      view
      |> form("#login_form_magic")
      |> render_submit()
      |> follow_redirect(conn, ~p"/users/log-in")

    assert html =~ "If your email is in our system"
  end

  test "password login honors remember me and establishes a session", %{conn: conn} do
    user = user_fixture() |> set_password()
    {:ok, view, _} = live(conn, ~p"/users/log-in")
    choose_email(view, user.email)

    password_form =
      form(view, "#login_form_password",
        user: %{
          email: user.email,
          password: valid_user_password(),
          remember_me: true
        }
      )

    conn = submit_form(password_form, conn)
    assert redirected_to(conn) == ~p"/"
    assert conn.resp_cookies["_stack_bridge_web_user_remember_me"]
  end

  test "invalid password restores selected email for retry", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/users/log-in")
    choose_email(view, "test@example.com")

    password_form =
      form(view, "#login_form_password", user: %{email: "test@example.com", password: "wrong"})

    render_submit(password_form)
    conn = follow_trigger_action(password_form, conn)
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "Invalid email or password"
    {:ok, view, _} = live(recycle(conn), ~p"/users/log-in")
    assert has_element?(view, "#selected-email", "test@example.com")
  end

  test "reauthentication is pinned even when email-change events are forged", %{conn: conn} do
    user = user_fixture()
    {:ok, view, _} = live(log_in_user(conn, user), ~p"/users/log-in")
    refute has_element?(view, "button", "Change email")
    render_click(view, "change_email")
    assert has_element?(view, "#selected-email", user.email)
    refute has_element?(view, "#login_form_email")
  end

  test "all configured providers have local artwork after the email form", %{conn: conn} do
    original = Application.get_env(:stack_bridge, :oauth_providers, %{})

    config =
      Map.new(~w(google github microsoft), fn provider ->
        # Synthetic configuration enables button rendering without contacting providers.
        {provider, [client_id: "test-client", client_secret: "test-secret"]}
      end)

    Application.put_env(:stack_bridge, :oauth_providers, config)
    # Restore process-global configuration so later tests retain their own provider boundary.
    on_exit(fn -> Application.put_env(:stack_bridge, :oauth_providers, original) end)
    {:ok, view, _} = live(conn, ~p"/users/log-in")

    for provider <- ~w(google github microsoft) do
      assert has_element?(
               view,
               "#oauth-login-#{provider} img.provider-logo[src='/images/auth/#{provider}.svg']"
             )
    end
  end
end
