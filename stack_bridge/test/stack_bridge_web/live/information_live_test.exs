defmodule StackBridgeWeb.InformationLiveTest do
  use StackBridgeWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  # Public disclosure pages must remain reachable before account creation and
  # describe the identity/linking boundary without exposing learner data.
  test "public information is accessible without sign-in", %{conn: conn} do
    for {path, heading} <- [
          {"/about", "Build on what you know with StackBridge"},
          {"/privacy", "Privacy notice"},
          {"/terms", "Terms of use"}
        ] do
      {:ok, view, _html} = live(conn, path)
      assert has_element?(view, "h1", heading)
      assert has_element?(view, "a[href='/privacy']")
      refute has_element?(view, "#study_notes")
    end
  end
end
