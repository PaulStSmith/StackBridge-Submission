defmodule StackBridgeWeb.UserLive.SettingsTest do
  use StackBridgeWeb.ConnCase
  alias StackBridge.Accounts
  import Phoenix.LiveViewTest
  import StackBridge.AccountsFixtures

  test "avatar menu, drop affordance and optional password editor", %{conn: conn} do
    user = user_fixture()
    {:ok, view, _} = conn |> log_in_user(user) |> live(~p"/users/settings")
    assert has_element?(view, "#profile-menu summary")
    assert has_element?(view, "#profile-menu a", "Edit Profile")
    assert has_element?(view, "#profile-menu a[data-method=delete]", "Logout")
    assert has_element?(view, "[data-drop-zone]", "Drop an image here")
    assert has_element?(view, "#password-toggle", "Set Password")
    refute has_element?(view, "#password_form")
    view |> element("#password-toggle") |> render_click()
    assert has_element?(view, "#password_form")
    refute has_element?(view, "input[name='user[current_password]']")
    view |> element("#password-toggle") |> render_click()
    refute has_element?(view, "#password_form")
  end

  test "name saves with unchanged email and picture selection preserves unsaved edits", %{
    conn: conn
  } do
    user = user_fixture()
    {:ok, view, _} = conn |> log_in_user(user) |> live(~p"/users/settings")

    view
    |> form("#profile-form", user: %{name: "Ada Lovelace", email: user.email})
    |> render_change()

    view |> form("#avatar-source-form", avatar: %{source: "gravatar"}) |> render_change()
    assert has_element?(view, "#profile-form input[name='user[name]'][value='Ada Lovelace']")
    assert has_element?(view, ".profile-avatar img[src^='https://www.gravatar.com/avatar/']")
    assert Accounts.get_user!(user.id).avatar_source == "gravatar"
    assert Accounts.get_user!(user.id).name == nil

    view
    |> form("#profile-form", user: %{name: "Ada Lovelace", email: user.email})
    |> render_submit()

    assert Accounts.get_user!(user.id).name == "Ada Lovelace"
    assert Accounts.get_user!(user.id).email == user.email
  end

  test "one profile save queues email confirmation while retaining the active address", %{
    conn: conn
  } do
    user = user_fixture()
    new_email = unique_user_email()
    {:ok, view, _} = conn |> log_in_user(user) |> live(~p"/users/settings")

    result =
      view
      |> form("#profile-form", user: %{name: "Grace Hopper", email: new_email})
      |> render_submit()

    assert result =~ "A link to confirm your email change"
    assert has_element?(view, "#pending-email", new_email)
    assert Accounts.get_user!(user.id).name == "Grace Hopper"
    assert Accounts.get_user_by_email(user.email).id == user.id
    refute Accounts.get_user_by_email(new_email)
  end

  test "invalid email prevents the name from being saved", %{conn: conn} do
    user = user_fixture()
    {:ok, view, _} = conn |> log_in_user(user) |> live(~p"/users/settings")

    result =
      view
      |> form("#profile-form", user: %{name: "Unsaved", email: "with spaces"})
      |> render_submit()

    assert result =~ "must have the @ sign and no spaces"
    assert Accounts.get_user!(user.id).name == nil
  end

  test "existing password requires current password before trigger action", %{conn: conn} do
    user = user_fixture() |> set_password()
    conn = log_in_user(conn, user)
    {:ok, view, _} = live(conn, ~p"/users/settings")
    assert has_element?(view, "#password-toggle", "Change Password")
    view |> element("#password-toggle") |> render_click()
    assert has_element?(view, "input[name='user[current_password]']")

    result =
      view
      |> form("#password_form",
        user: %{
          current_password: "wrong",
          password: "a new secure password",
          password_confirmation: "a new secure password"
        }
      )
      |> render_submit()

    assert result =~ "is incorrect"
    refute has_element?(view, "#password_form[phx-trigger-action]")
    assert Accounts.get_user_by_email_and_password(user.email, valid_user_password())

    form =
      form(view, "#password_form",
        user: %{
          current_password: valid_user_password(),
          password: "a new secure password",
          password_confirmation: "a new secure password"
        }
      )

    render_submit(form)
    changed = follow_trigger_action(form, conn)
    assert redirected_to(changed) == ~p"/users/settings"
    assert Accounts.get_user_by_email_and_password(user.email, "a new secure password")
  end

  test "passwordless account may set a password", %{conn: conn} do
    user = user_fixture()
    conn = log_in_user(conn, user)
    {:ok, view, _} = live(conn, ~p"/users/settings")
    view |> element("#password-toggle") |> render_click()

    form =
      form(view, "#password_form",
        user: %{
          password: "a first secure password",
          password_confirmation: "a first secure password"
        }
      )

    render_submit(form)
    changed = follow_trigger_action(form, conn)
    assert redirected_to(changed) == ~p"/users/settings"
    assert Accounts.get_user_by_email_and_password(user.email, "a first secure password")
  end

  test "provider logos have visible names and three linked indicators", %{conn: conn} do
    previous = Application.get_env(:stack_bridge, :oauth_providers, %{})
    # Restore provider settings after isolated synthetic linking assertions.
    on_exit(fn -> Application.put_env(:stack_bridge, :oauth_providers, previous) end)

    Application.put_env(
      :stack_bridge,
      :oauth_providers,
      Map.new(~w(google github microsoft), &{&1, [client_id: "test", client_secret: "test"]})
    )

    user = user_fixture() |> Map.put(:authenticated_at, DateTime.utc_now(:second))

    for provider <- ~w(google github microsoft) do
      assert {:ok, _} =
               StackBridge.Accounts.Social.authenticate(
                 provider,
                 %{"sub" => "named-#{provider}", "tid" => "tenant"},
                 StackBridge.Accounts.Scope.for_user(user)
               )
    end

    {:ok, view, _} = conn |> log_in_user(user) |> live(~p"/users/settings")

    for {id, name} <- [{"github", "GitHub"}, {"google", "Google"}, {"microsoft", "Microsoft"}] do
      assert has_element?(view, "#oauth-link-#{id} .provider-label", name)
      assert has_element?(view, "#oauth-link-#{id} .provider-check")
    end
  end

  test "settings require authentication and recent sign-in", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/users/log-in"}}} = live(conn, ~p"/users/settings")

    expired =
      log_in_user(conn, user_fixture(),
        token_authenticated_at: DateTime.add(DateTime.utc_now(:second), -11, :minute)
      )

    assert {:error, {:redirect, %{to: "/users/log-in"}}} = live(expired, ~p"/users/settings")
  end

  describe "confirm email" do
    setup %{conn: conn} do
      user = user_fixture()
      email = unique_user_email()

      token =
        extract_user_token(fn url ->
          Accounts.deliver_user_update_email_instructions(%{user | email: email}, user.email, url)
        end)

      %{conn: log_in_user(conn, user), token: token, email: email, user: user}
    end

    test "updates the user email once", %{conn: conn, user: user, token: token, email: email} do
      {:error, redirect} = live(conn, ~p"/users/settings/confirm-email/#{token}")

      assert {:live_redirect, %{to: path, flash: flash}} = redirect
      assert path == ~p"/users/settings"
      assert %{"info" => message} = flash
      assert message == "Email changed successfully."
      refute Accounts.get_user_by_email(user.email)
      assert Accounts.get_user_by_email(email)

      # use confirm token again
      {:error, redirect} = live(conn, ~p"/users/settings/confirm-email/#{token}")
      assert {:live_redirect, %{to: path, flash: flash}} = redirect
      assert path == ~p"/users/settings"
      assert %{"error" => message} = flash
      assert message == "Email change link is invalid or it has expired."
    end

    test "does not update email with invalid token", %{conn: conn, user: user} do
      {:error, redirect} = live(conn, ~p"/users/settings/confirm-email/oops")
      assert {:live_redirect, %{to: path, flash: flash}} = redirect
      assert path == ~p"/users/settings"
      assert %{"error" => message} = flash
      assert message == "Email change link is invalid or it has expired."
      assert Accounts.get_user_by_email(user.email)
    end

    test "redirects if user is not logged in", %{token: token} do
      conn = build_conn()
      {:error, redirect} = live(conn, ~p"/users/settings/confirm-email/#{token}")
      assert {:redirect, %{to: path, flash: flash}} = redirect
      assert path == ~p"/users/log-in"
      assert %{"error" => message} = flash
      assert message == "You must log in to access this page."
    end
  end
end
