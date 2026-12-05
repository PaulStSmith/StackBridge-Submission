defmodule StackBridge.ProjectWalkthroughTest do
  use StackBridge.DataCase
  alias StackBridge.Learning
  alias StackBridge.Learning.{Planner, ProjectGuide}
  import StackBridge.AccountsFixtures

  test "experienced C# developer gets a coherent Elixir project without repeating Git" do
    scope = user_scope_fixture()

    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{
        experience: "Synthetic C# API developer",
        goal: "elixir_web",
        daily_minutes: 30,
        skills: %{"91" => 3, "233" => 2, "92" => 2, "377" => 2}
      })

    plan = Planner.build(profile)
    assert plan.project.name =~ "support-ticket"
    assert plan.covered == ["Git"]
    assert Enum.map(plan.steps, & &1.id) == ["functional", "elixir", "exunit", "phoenix", "ecto"]
    assert plan.next.exercise =~ "ticket"
    assert plan.next.guide.action =~ "close_ticket/1"
    assert Enum.all?(plan.steps, &(&1.guide && String.downcase(&1.exercise) =~ "ticket"))
    # Existing SQL/API expertise does not falsely establish Ecto/Elixir proficiency.
    assert Enum.any?(plan.steps, &(&1.id == "ecto"))

    # Schema-valid output can omit a business check. Keep it supplementary rather
    # than weakening the deterministic acceptance contract after explicit acceptance.
    task = %{
      "step_id" => "functional",
      "exercise" => "Close an open ticket.",
      "evidence" => "Show one closed ticket.",
      "practice_steps" => ["Create an open ticket.", "Return a closed copy."]
    }

    {:ok, adapted} =
      Learning.apply_coaching(scope, profile, %{
        version: profile.lock_version,
        step_ids: Enum.map(plan.steps, & &1.id),
        adaptations: [task]
      })

    assert Planner.build(adapted).next.evidence =~ "repeated closure"
    assert Planner.build(adapted).next.coach_evidence == "Show one closed ticket."

    {:ok, completed} =
      Learning.save_study(
        scope,
        adapted,
        "functional",
        %{"evidence" => "Synthetic check: original open, returned copy closed"},
        true
      )

    assert Planner.build(completed).next.id == "elixir"
    {:ok, changed} = Learning.save_profile(scope, completed, %{daily_minutes: 60})
    assert Planner.build(changed).done_count == 1
    assert changed.study_records == completed.study_records
    assert Planner.build(changed).sessions < plan.sessions
    assert ProjectGuide.for_goal("api_service") == nil
    assert ProjectGuide.for_step("elixir_web", "13") == nil
  end
end
