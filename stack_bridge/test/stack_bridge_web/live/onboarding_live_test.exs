defmodule StackBridgeWeb.OnboardingLiveTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest
  alias StackBridge.Learning
  setup :register_and_log_in_user

  # Exercise the dedicated editor through persistence and a fresh LiveView mount.
  test "skills editor saves levels and removals without changing the goal", %{
    conn: conn,
    scope: scope
  } do
    {:ok, original} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{
        "skills" => %{"233" => 2},
        "daily_minutes" => 45
      })

    {:ok, view, _} = live(conn, ~p"/users/skills")
    assert has_element?(view, "a[href='/users/skills']", "Edit Skills")
    refute has_element?(view, "#profile_goal")

    view
    |> form("#onboarding-skill-form", skill: %{skill_id: "233", level: "3"})
    |> render_submit()

    assert Learning.get_profile(scope).skills == original.skills
    view |> form("#onboarding-form") |> render_submit()
    assert has_element?(view, "#flash-info", "Skills saved")
    saved = Learning.get_profile(scope)
    assert saved.skills == %{"233" => 3}
    assert saved.goal == original.goal
    assert saved.daily_minutes == 45
    {:ok, reloaded, _} = live(conn, ~p"/users/skills")
    assert has_element?(reloaded, "#onboarding-skills", "Git")
    reloaded |> element("button[phx-click='remove_skill'][phx-value-id='233']") |> render_click()
    reloaded |> form("#onboarding-form") |> render_submit(%{"starting_fresh" => "true"})
    assert Learning.get_profile(scope).skills == %{}
  end

  test "new accounts save reviewed skills once and retain them when changing goals", %{
    conn: conn,
    scope: scope
  } do
    assert {:error, {:redirect, %{to: "/onboarding"}}} = live(conn, ~p"/")
    {:ok, view, _} = live(conn, ~p"/onboarding")
    view |> form("#onboarding-form") |> render_submit()
    assert has_element?(view, "#flash-error", "Add a skill")

    view
    |> form("#onboarding-skill-form", skill: %{skill_id: "233", level: "2"})
    |> render_submit()

    assert has_element?(view, "#onboarding-skills", "Git")
    assert Learning.get_profile(scope).skills == %{}

    view
    |> form("#onboarding-form",
      profile: %{
        daily_minutes: "30",
        goal: "elixir_web",
        experience: "Built a personal portfolio."
      }
    )
    |> render_submit()

    assert_redirect(view, "/curriculum?start=true")
    saved = Learning.get_profile(scope)
    assert saved.experience == "Built a personal portfolio."
    assert saved.onboarding_completed
    assert saved.skills == %{"233" => 2}
    {:ok, path, _} = live(conn, ~p"/")
    assert has_element?(path, "#project-milestones", "Build a small, tested domain")
    path |> form("#profile-form", profile: %{goal: "api_service"}) |> render_submit()
    assert Learning.get_profile(scope).skills == saved.skills
    assert Learning.get_profile(scope).experience == saved.experience
    {:ok, review, _} = live(conn, ~p"/onboarding")
    assert has_element?(review, "#onboarding-skills", "Git")
    assert has_element?(review, "#profile_experience", "Built a personal portfolio.")
  end

  test "resume upload failure preserves existing draft levels", %{conn: conn, scope: scope} do
    previous = Application.get_env(:stack_bridge, :coach, [])
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, previous) end)
    # Failure coverage must not depend on the workstation's real signed-in CLI availability.
    Application.put_env(:stack_bridge, :coach, allow_codex: false)
    {:ok, view, _} = live(conn, ~p"/onboarding")
    assert has_element?(view, "#resume-drop-area")

    view
    |> form("#onboarding-form", profile: %{experience: "My unsaved project context."})
    |> render_change()

    view
    |> form("#onboarding-skill-form", skill: %{skill_id: "233", level: "3"})
    |> render_submit()

    upload =
      file_input(view, "#resume-form", :resume, [
        %{name: "resume.txt", content: "Git", type: "text/plain"}
      ])

    render_upload(upload, "resume.txt")
    view |> form("#resume-form") |> render_submit()
    render_async(view, 5_000)
    refute has_element?(view, "#resume-accept")
    assert has_element?(view, "#profile_experience", "My unsaved project context.")
    assert has_element?(view, "#onboarding-skills", "Git")
    assert Learning.get_profile(scope).skills == %{}
  end

  test "accepted resume matches persist only on save and retain manual levels", %{
    conn: conn,
    scope: scope
  } do
    previous = Application.get_env(:stack_bridge, :coach, [])
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, previous) end)
    # Supply deterministic CLI output without sending personal data or using an account.
    runner = fn _, args, _, _, _ ->
      output = args |> Enum.drop_while(&(&1 != "--output-last-message")) |> Enum.at(1)

      File.write!(
        output,
        Jason.encode!(%{
          "skills" => [%{"id" => "233", "level" => 1}, %{"id" => "92", "level" => 2}],
          "experience" => "Built APIs with SQL storage."
        })
      )

      :ok
    end

    Application.put_env(:stack_bridge, :coach,
      allow_codex: true,
      codex_executable: "test",
      codex_runner: runner
    )

    {:ok, view, _} = live(conn, ~p"/onboarding")

    view
    |> form("#onboarding-skill-form", skill: %{skill_id: "233", level: "3"})
    |> render_submit()

    upload =
      file_input(view, "#resume-form", :resume, [
        %{name: "resume.txt", content: "Git and SQL", type: "text/plain"}
      ])

    # A drop marks the change before transfer; completion starts extraction without submit.
    view |> form("#resume-form") |> render_change(%{"resume" => %{"auto_apply" => "true"}})
    render_upload(upload, "resume.txt")
    render_async(view, 5_000)
    assert has_element?(view, "#resume-accept")
    assert has_element?(view, "#resume-matches", "Working (suggested)")
    assert has_element?(view, "#resume-matches", "Your existing level will be kept")
    assert Learning.get_profile(scope).skills == %{}
    assert has_element?(view, "#resume-experience", "Built APIs with SQL storage.")
    assert Learning.get_profile(scope).experience == ""
    view |> element("#resume-accept") |> render_click()
    assert has_element?(view, "#profile_experience", "Built APIs with SQL storage.")
    assert Learning.get_profile(scope).experience == ""
    assert Learning.get_profile(scope).skills == %{}

    view
    |> form("#onboarding-form", profile: %{daily_minutes: "30", goal: "elixir_web"})
    |> render_submit()

    assert_redirect(view, "/curriculum?start=true")
    assert Learning.get_profile(scope).skills == %{"233" => 3, "92" => 2}
    assert Learning.get_profile(scope).experience == "Built APIs with SQL storage."
    {:ok, review, _} = live(conn, ~p"/onboarding")
    assert has_element?(review, "#onboarding-skills", "Git")
    assert has_element?(review, "#profile_experience", "Built APIs with SQL storage.")
  end

  test "project objectives follow the selected goal without saving a profile", %{
    conn: conn,
    scope: scope
  } do
    {:ok, view, _} = live(conn, ~p"/onboarding")
    assert has_element?(view, "#project-objective", "support-ticket tracker")

    for {goal, text} <- [
          {"api_service", "REST endpoint"},
          {"frontend", "React learning dashboard"},
          {"elixir_web", "support-ticket tracker"}
        ] do
      view
      |> form("#onboarding-form", profile: %{goal: goal, daily_minutes: "45"})
      |> render_change()

      assert has_element?(view, "#project-objective", text)

      assert has_element?(
               view,
               "#onboarding-form input[name='profile[daily_minutes]'][value='45']"
             )
    end

    refute Learning.get_profile(scope).onboarding_completed
    assert Learning.get_profile(scope).daily_minutes == 30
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

    assert_redirect(view, "/curriculum?start=true")
    assert Learning.get_profile(scope).skills == %{}
    assert Learning.get_profile(scope).onboarding_completed
  end
end
