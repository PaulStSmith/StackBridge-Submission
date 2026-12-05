defmodule StackBridgeWeb.StudyLiveTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest
  alias StackBridge.Learning

  setup :register_and_log_in_user

  test "library search links to a shared workspace for every skill", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/library")
    assert has_element?(view, "#breadcrumbs a[href='/']", "My path")
    assert has_element?(view, "#breadcrumbs [aria-current=page]", "Library")
    assert has_element?(view, "#learn-elixir")
    view |> form("#resource-search", search: %{query: "SQLite"}) |> render_change()
    assert has_element?(view, "#learn-277")
    refute has_element?(view, "#learn-elixir")
    view |> form("#resource-search", search: %{query: "no-such-skill-xyz"}) |> render_change()
    assert has_element?(view, "#resource-count", "0 resources")
  end

  test "learning material never completes a step and notes survive reload", %{
    conn: conn,
    scope: scope
  } do
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/learn/elixir")
    assert has_element?(view, "#breadcrumbs a[href='/library']", "Library")
    assert has_element?(view, "#open-course[target=_blank][rel='noopener noreferrer']")
    assert has_element?(view, "#learn-section") and has_element?(view, "#practice-section")
    assert has_element?(view, "#prove-section")
    assert has_element?(view, "#project-practice-guide", "Ticket struct")
    assert has_element?(view, "#project-practice-guide", "121-character")

    view
    |> form("#study-form",
      study: %{
        notes: "Enums transform data",
        evidence: "test output",
        read: "true",
        practiced: "true"
      }
    )
    |> render_submit()

    assert Learning.get_profile(scope).completed == []
    {:ok, reloaded, _} = live(conn, ~p"/learn/elixir")
    assert has_element?(reloaded, "#study_notes", "Enums transform data")
    assert has_element?(reloaded, "#finish-learning-step")
  end

  test "explicit completion saves evidence and library additions preserve progress", %{
    conn: conn,
    scope: scope
  } do
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/learn/elixir")

    view
    |> form("#study-form",
      study: %{notes: "learned", evidence: "tests", read: "true", practiced: "true"}
    )
    |> render_submit(%{"intent" => "complete"})

    assert "elixir" in Learning.get_profile(scope).completed
    assert has_element?(view, "#return-to-path")
    {:ok, library_step, _} = live(conn, ~p"/learn/277")
    refute has_element?(library_step, "#finish-learning-step")
    library_step |> element("#add-learning-to-path") |> render_click()
    assert has_element?(library_step, "#finish-learning-step")
    assert "elixir" in Learning.get_profile(scope).completed
  end

  test "unknown skills redirect and conflicting notebooks remain recoverable", %{
    conn: conn,
    scope: scope
  } do
    assert {:error, {:live_redirect, %{to: "/library"}}} = live(conn, ~p"/learn/invented")
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/learn/elixir")
    {:ok, _} = Learning.save_study(scope, profile, "elixir", %{"notes" => "newer"})
    view |> form("#study-form", study: %{notes: "stale"}) |> render_submit()
    assert has_element?(view, "#flash-error")
    assert Learning.get_profile(scope).study_records["elixir"]["notes"] == "newer"
  end
end
