defmodule StackBridgeWeb.PageControllerTest do
  use StackBridgeWeb.ConnCase

  test "GET /", %{conn: conn} do
    user = StackBridge.AccountsFixtures.user_fixture()
    conn = log_in_user(conn, user)
    conn = get(conn, ~p"/")
    assert redirected_to(conn) == ~p"/onboarding"
    assert conn |> get(~p"/onboarding") |> html_response(200) =~ "Your experience comes with you"
  end

  test "anonymous path requests require sign-in", %{conn: conn} do
    assert conn |> get(~p"/") |> redirected_to() == ~p"/users/log-in"
  end
end
