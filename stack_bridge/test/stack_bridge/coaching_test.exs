defmodule StackBridge.Learning.CoachingTest do
  use StackBridge.DataCase
  alias StackBridge.{Coach, Learning}
  alias StackBridge.Learning.{Coaching, Planner, Profile}

  test "untrusted exercise changes reject completed or unknown skills and extra fields" do
    profile = %Profile{completed: ["functional"]}

    for invalid <- [
          %{task() | "step_id" => "functional"},
          %{task() | "step_id" => "invented"},
          %{task() | "exercise" => String.duplicate("x", 501)},
          %{task() | "practice_steps" => ["same", "same"]},
          %{task() | "practice_steps" => ["Only one step"]},
          Map.put(task(), "completed", true),
          %{task() | "evidence" => nil}
        ] do
      assert {:error, :invalid_adaptation} = Coaching.validate(profile, [invalid])
    end

    assert {:error, :invalid_adaptation} = Coaching.validate(profile, [task(), task()])
    assert {:error, :invalid_adaptation} = Coaching.validate(profile, %{})
    assert {:ok, []} = Coaching.validate(profile, [])
  end

  test "validated proposal changes no saved work before explicit acceptance" do
    profile = %Profile{completed: ["functional"]}

    assert {:ok, proposal} =
             Coach.validate(profile, %{
               "explanation" =>
                 "Use your C# testing experience to practice ExUnit incrementally.",
               "moves" => [],
               "adaptations" => [task()]
             })

    assert proposal.adaptations == [task()]
    assert profile.coach_tasks == %{}
    assert profile.completed == ["functional"]
  end

  test "explicit practice mode cannot reorder and order mode cannot rewrite exercises" do
    profile = %Profile{}

    proposal = %{
      "explanation" => "Practice testing incrementally.",
      "moves" => [],
      "adaptations" => [task()]
    }

    assert {:ok, _} = Coach.validate(profile, proposal, :practice)
    assert {:error, :invalid_proposal} = Coach.validate(profile, proposal, :order)

    assert {:error, :invalid_proposal} =
             Coach.validate(
               profile,
               %{proposal | "moves" => [%{"step_id" => "phoenix", "after_id" => "$end"}]},
               :practice
             )

    assert {:error, :invalid_proposal} =
             Coach.validate(profile, %{proposal | "adaptations" => nil}, :practice)

    assert {:error, :invalid_proposal} = Coach.validate(profile, proposal, :unknown)
  end

  test "acceptance persists exercises atomically and retains private notebooks" do
    scope = StackBridge.AccountsFixtures.user_scope_fixture()
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, profile} = Learning.toggle_step(scope, profile, "functional")

    {:ok, profile} =
      Learning.save_study(scope, profile, "exunit", %{"notes" => "Private evidence"})

    proposal = %{
      step_ids: Enum.map(Planner.build(profile).steps, & &1.id),
      adaptations: [task()],
      version: profile.lock_version
    }

    assert {:ok, accepted} = Learning.apply_coaching(scope, profile, proposal)
    saved = Learning.get_profile(scope)
    assert saved.coach_tasks == accepted.coach_tasks
    assert saved.completed == ["functional"]
    assert saved.study_records["exunit"]["notes"] == "Private evidence"
    step = Enum.find(Planner.build(saved).steps, &(&1.id == "exunit"))
    assert step.exercise == task()["exercise"]
    assert step.practice_steps == task()["practice_steps"]
    assert step.coached?

    # A stale proposal cannot erase a newer exercise, notebook or completion.
    assert {:error, _} = Learning.apply_coaching(scope, profile, proposal)
    assert Learning.get_profile(scope).coach_tasks == saved.coach_tasks
    other = StackBridge.AccountsFixtures.user_scope_fixture()
    assert {:error, :unauthorized} = Learning.apply_coaching(other, saved, proposal)

    # Schedule edits keep accepted practice; changing goals removes goal-specific
    # exercises while retaining the learner's independent completion/notebooks.
    {:ok, updated} = Learning.save_profile(scope, saved, %{daily_minutes: 60})
    assert updated.coach_tasks == saved.coach_tasks
    {:ok, changed} = Learning.save_profile(scope, updated, %{goal: "api_service"})
    assert changed.coach_tasks == %{}
    assert changed.completed == ["functional"]
    assert changed.study_records == saved.study_records
  end

  # Synthetic task text exercises the shared proposal and persistence boundary.
  defp task do
    %{
      "step_id" => "exunit",
      "exercise" => "Port a small C# validation test to an Elixir changeset test.",
      "evidence" => "Run one valid-input and one invalid-input ExUnit test.",
      "practice_steps" => ["Write the valid-input assertion.", "Add an invalid-input assertion."]
    }
  end
end
