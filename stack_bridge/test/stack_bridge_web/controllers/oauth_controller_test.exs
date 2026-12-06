defmodule StackBridgeWeb.OAuthControllerTest do
  use StackBridgeWeb.ConnCase
  alias StackBridge.{Accounts, Learning}
  alias StackBridge.Accounts.{OAuth, Scope}

  setup do
    Application.put_env(:stack_bridge, :oauth_client, StackBridge.Test.OAuthClient)
    on_exit(fn -> Application.delete_env(:stack_bridge, :oauth_client) end)
    :ok
  end

  test "optional Microsoft photo import is bound to an existing linked account", %{conn: conn} do
    user =
      StackBridge.AccountsFixtures.user_fixture()
      |> Map.put(:authenticated_at, DateTime.utc_now(:second))

    scope = Scope.for_user(user)

    assert {:ok, _} =
             StackBridge.Accounts.Social.authenticate(
               "microsoft",
               %{"tid" => "photo-tenant", "sub" => "callback-subject"},
               scope
             )

    started = conn |> log_in_user(user) |> post(~p"/auth/microsoft?intent=photo")
    assert get_session(started, :oauth_attempt).import_photo
    result = started |> recycle() |> get(~p"/auth/microsoft/callback?state=test-state")
    assert redirected_to(result) == ~p"/users/settings"

    assert hd(StackBridge.Accounts.Profile.identities(scope)).avatar_photo ==
             <<255, 216, 255, 1, 255, 217>>

    assert Accounts.get_user!(user.id).avatar_source == "initials"
    assert {:ok, selected} = StackBridge.Accounts.Profile.select_avatar(scope, "microsoft")
    assert StackBridge.Accounts.Profile.avatar_url(selected) =~ "data:image/jpeg;base64,"
    anonymous = post(build_conn(), ~p"/auth/microsoft?intent=photo")
    assert get_session(anonymous, :oauth_attempt) == nil
  end

  test "Microsoft photo permission is requested only by the explicit import action" do
    previous = Application.get_env(:stack_bridge, :oauth_providers, %{})
    # Restore global provider config after deterministic URL generation without network calls.
    on_exit(fn -> Application.put_env(:stack_bridge, :oauth_providers, previous) end)

    Application.put_env(:stack_bridge, :oauth_providers, %{
      "microsoft" => [client_id: "test", client_secret: "test", tenant_id: "common"]
    })

    assert {:ok, %{url: ordinary}} = OAuth.authorize("microsoft", "https://example.test/callback")
    assert {:ok, %{url: photo}} = OAuth.authorize_photo("https://example.test/callback")
    refute URI.decode_query(URI.parse(ordinary).query)["scope"] =~ "User.Read"

    assert URI.decode_query(URI.parse(photo).query)["scope"] =~
             "https://graph.microsoft.com/User.Read"
  end

  test "a valid single-use callback creates a normal authenticated session", %{conn: conn} do
    started = conn |> post(~p"/auth/google")
    assert redirected_to(started) == "https://accounts.example.com/authorize"
    signed_in = started |> recycle() |> get(~p"/auth/google/callback?state=test-state")
    assert get_session(signed_in, :user_token)
    assert get_session(signed_in, :oauth_attempt) == nil
    user = Accounts.get_user_by_email("callback@example.com")

    {:ok, _} =
      Learning.save_profile(Scope.for_user(user), Learning.get_profile(Scope.for_user(user)), %{
        experience: "Synced"
      })

    # A second browser loads saved experience on onboarding, where it is now edited.
    second = build_conn() |> log_in_user(user) |> get(~p"/onboarding")
    assert html_response(second, 200) =~ "Synced"
    replay = signed_in |> recycle() |> get(~p"/auth/google/callback?state=test-state")
    assert redirected_to(replay) == ~p"/users/log-in"
  end

  test "missing state, provider mismatch, expiry and cancellation never authenticate", %{
    conn: conn
  } do
    for suffix <- ["?state=wrong", "?error=access_denied"] do
      started = conn |> post(~p"/auth/google")
      failed = started |> recycle() |> get("/auth/google/callback" <> suffix)
      refute get_session(failed, :user_token)
      assert get_session(failed, :oauth_attempt) == nil
    end

    failed = conn |> get(~p"/auth/google/callback?state=test-state")
    refute get_session(failed, :user_token)
    assert OAuth.enabled?("invented") == false
  end

  test "expired handshakes and provider mismatches are consumed without login", %{conn: conn} do
    started = post(conn, ~p"/auth/google")
    attempt = get_session(started, :oauth_attempt)

    expired =
      started
      |> recycle()
      |> init_test_session(%{
        oauth_attempt: %{attempt | issued_at: System.system_time(:second) - 601}
      })
      |> get(~p"/auth/google/callback?state=test-state")

    refute get_session(expired, :user_token)
    assert get_session(expired, :oauth_attempt) == nil
    mismatch = started |> recycle() |> get(~p"/auth/github/callback?state=test-state")
    refute get_session(mismatch, :user_token)
    assert get_session(mismatch, :oauth_attempt) == nil
  end
end
