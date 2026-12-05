defmodule StackBridgeWeb.OnboardingLiveTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest
  alias StackBridge.Learning
  setup :register_and_log_in_user

  test "new accounts save reviewed skills once and retain them when changing goals", %{
    conn: conn,
    scope: scope
  } do
    assert {:error, {:redirect, %{to: "/onboarding"}}} = live(conn, ~p"/")
    {:ok, view, _} = live(conn, ~p"/onboarding")
    view |> form("#onboarding-form", profile: %{experience: "C# APIs"}) |> render_submit()
    assert has_element?(view, "#flash-error", "Add a skill")

    view
    |> form("#onboarding-skill-form", skill: %{skill_id: "233", level: "2"})
    |> render_submit()

    assert has_element?(view, "#onboarding-skills", "Git")
    assert Learning.get_profile(scope).skills == %{}

    view
    |> form("#onboarding-form",
      profile: %{experience: "C# APIs", daily_minutes: "30", goal: "elixir_web"}
    )
    |> render_submit()

    assert_redirect(view, "/")
    saved = Learning.get_profile(scope)
    assert saved.onboarding_completed
    assert saved.skills == %{"233" => 2}
    {:ok, path, _} = live(conn, ~p"/")
    assert has_element?(path, "#project-milestones", "Build a small, tested domain")
    path |> form("#profile-form", profile: %{goal: "api_service"}) |> render_submit()
    assert Learning.get_profile(scope).skills == saved.skills
    {:ok, review, _} = live(conn, ~p"/onboarding")
    assert has_element?(review, "#onboarding-skills", "Git")
  end

  test "beginners explicitly start fresh and invalid forms do not finish onboarding", %{
    conn: conn,
    scope: scope
  } do
    {:ok, view, _} = live(conn, ~p"/onboarding")

    view
    |> form("#onboarding-form", profile: %{daily_minutes: "0"}, starting_fresh: "true")
    |> render_submit()

    refute Learning.get_profile(scope).onboarding_completed

    view
    |> form("#onboarding-form", profile: %{daily_minutes: "30"}, starting_fresh: "true")
    |> render_submit()

    assert_redirect(view, "/")
    assert Learning.get_profile(scope).skills == %{}
    assert Learning.get_profile(scope).onboarding_completed
  end
end
