defmodule StackBridgeWeb.PlannerLiveTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest
  alias StackBridge.Learning

  setup :register_and_log_in_user

  test "sidebar previews onboarding objectives before changing the saved path", %{
    conn: conn,
    scope: scope
  } do
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    assert has_element?(view, "#review-starting-point[href='/onboarding']")
    refute has_element?(view, "#profile-form textarea")
    assert has_element?(view, "#planner-project-objective", "support-ticket tracker")

    view
    |> form("#profile-form", profile: %{goal: "frontend", daily_minutes: "45"})
    |> render_change()

    assert has_element?(view, "#planner-project-objective", "React learning dashboard")
    assert Learning.get_profile(scope).goal == profile.goal
    assert Learning.get_profile(scope).daily_minutes == profile.daily_minutes
    view |> form("#profile-form") |> render_submit()
    assert Learning.get_profile(scope).goal == "frontend"
    assert Learning.get_profile(scope).daily_minutes == 45
  end

  test "learning requirements can be added, skipped and restored across reloads", %{
    conn: conn,
    scope: scope
  } do
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    view |> element("#requirement-customization summary") |> render_click()
    view |> form("#requirement-form", requirement: %{skill_id: "13"}) |> render_submit()
    assert has_element?(view, "#requirement-customization[open]")
    assert has_element?(view, "#steps-13")
    view |> element("#complete-13") |> render_click()
    view |> element("#exclude-13") |> render_click()
    refute has_element?(view, "#steps-13")
    assert has_element?(view, "#excluded-13")
    view |> element("#excluded-13") |> render_click()
    assert has_element?(view, "#complete-13[aria-pressed=true]")
    {:ok, reloaded, _} = live(conn, ~p"/")
    assert has_element?(reloaded, "#complete-13[aria-pressed=true]")
  end

  setup do
    # Restore the default coach client after each test so injected doubles cannot leak into another test.
    on_exit(fn -> Application.delete_env(:stack_bridge, :coach_client) end)
    :ok
  end

  test "coach proposals need acceptance and stale proposals cannot overwrite edits", %{
    conn: conn,
    scope: scope
  } do
    Application.put_env(:stack_bridge, :coach_client, StackBridge.Test.SuccessCoach)
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    view |> form("#coach-form", coach: %{request: "A practical win first"}) |> render_submit()
    render_async(view)
    assert has_element?(view, "#coach-proposal")
    assert Learning.get_profile(scope).step_order == []
    assert Learning.get_profile(scope).coach_tasks == %{}
    assert has_element?(view, "#proposed-task-exunit", "Port a tiny C# validation test")
    view |> element("#accept-proposal") |> render_click()
    refute has_element?(view, "#coach-proposal")
    assert Learning.get_profile(scope).step_order != []
    assert has_element?(view, "#steps-exunit", "Port a tiny C# validation test")
    {:ok, studio, _} = live(conn, ~p"/learn/exunit")
    assert has_element?(studio, "#coached-practice-steps", "Write one passing assertion")

    view |> form("#coach-form", coach: %{request: "Another order"}) |> render_submit()
    render_async(view)

    assert {:ok, _} =
             Learning.save_profile(scope, Learning.get_profile(scope), %{daily_minutes: 60})

    view |> element("#accept-proposal") |> render_click()
    assert has_element?(view, "#flash-error")
    assert Learning.get_profile(scope).daily_minutes == 60
    assert profile.completed == []
  end

  test "coach failure leaves progress tracking usable", %{conn: conn, scope: scope} do
    Application.put_env(:stack_bridge, :coach_client, StackBridge.Test.FailureCoach)
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    view |> form("#coach-form", coach: %{request: "Help me"}) |> render_submit()
    render_async(view)
    assert has_element?(view, "#coach-error")
    refute has_element?(view, "#coach-proposal")
    view |> element("#complete-233") |> render_click()
    assert Learning.get_profile(scope).completed == ["233"]
  end

  test "save a profile, add proficiency and retain completed work after changing goals", %{
    conn: conn,
    scope: scope
  } do
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    assert has_element?(view, "#project-milestones")

    view
    |> form("#profile-form",
      profile: %{goal: "elixir_web", daily_minutes: "30"}
    )
    |> render_submit()

    assert has_element?(view, "#save-profile", "Update my path")
    view |> form("#skill-form", skill: %{skill_id: "elixir", level: "1"}) |> render_submit()
    assert has_element?(view, "#known-skills", "Elixir")
    view |> element("#complete-233") |> render_click()
    assert has_element?(view, "#complete-233[aria-pressed=true]")

    view
    |> form("#profile-form", profile: %{goal: "api_service", daily_minutes: "15"})
    |> render_submit()

    assert has_element?(view, "#complete-233[aria-pressed=true]")
    assert Learning.get_profile(scope).completed == ["233"]
    {:ok, reloaded, _} = live(conn, ~p"/")
    assert has_element?(reloaded, "#complete-233[aria-pressed=true]")
  end

  test "paused paid coaching explains the limit and keeps progress usable", %{
    conn: conn,
    scope: scope
  } do
    previous = Application.get_env(:stack_bridge, :coach)
    # Restore runtime configuration so this integration test cannot change the
    # provider used by another test or the developer's local model smoke check.
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, previous) end)

    Application.put_env(:stack_bridge, :coach,
      url: "https://ai-stackbridge-byteforge-us.openai.azure.com/openai/v1/chat/completions",
      model: "stackbridge-nano",
      remote_enabled: false,
      allow_local: false
    )

    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    view |> form("#coach-form", coach: %{request: "Testing earlier"}) |> render_submit()
    render_async(view)
    assert has_element?(view, "#coach-error", "spending limit")
    refute has_element?(view, "#coach-proposal")
    view |> element("#complete-233") |> render_click()
    assert Learning.get_profile(scope).completed == ["233"]
  end

  test "invalid profile remains editable", %{conn: conn, scope: scope} do
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/")
    view |> form("#profile-form", profile: %{daily_minutes: "0"}) |> render_submit()
    assert has_element?(view, "#profile-form")
    assert has_element?(view, "#flash-error")
    assert Learning.get_profile(scope).daily_minutes == 30
  end
end
