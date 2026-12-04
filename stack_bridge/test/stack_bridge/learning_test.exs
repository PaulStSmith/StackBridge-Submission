defmodule StackBridge.LearningTest do
  use StackBridge.DataCase
  alias StackBridge.Learning

  setup do
    {:ok, scope: StackBridge.AccountsFixtures.user_scope_fixture()}
  end

  test "notebook completion is atomic, current-path-only and idempotent", %{scope: scope} do
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    attrs = %{"notes" => "Evidence draft"}
    assert {:error, :unknown_step} = Learning.save_study(scope, profile, "277", attrs, true)
    assert Learning.get_profile(scope).study_records == %{}
    {:ok, profile} = Learning.save_study(scope, profile, "elixir", attrs, true)
    {:ok, profile} = Learning.save_study(scope, profile, "elixir", attrs, true)
    assert profile.completed == ["elixir"]
    assert profile.study_records["elixir"]["notes"] == "Evidence draft"
  end

  test "notebooks persist independently of goals and reject stale or malformed edits", %{
    scope: scope
  } do
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})

    attrs = %{
      "notes" => "Pattern matching clicked.",
      "evidence" => "Three passing tests",
      "read" => "true",
      "practiced" => "true"
    }

    {:ok, saved} = Learning.save_study(scope, profile, "elixir", attrs)
    assert saved.completed == []
    assert {:error, _} = Learning.save_study(scope, profile, "elixir", %{"notes" => "stale"})
    assert {:error, _} = Learning.save_study(scope, saved, "invented", attrs)

    assert {:error, _} =
             Learning.save_study(scope, saved, "elixir", %{
               "notes" => String.duplicate("x", 10_001)
             })

    {:ok, _} = Learning.save_profile(scope, saved, %{goal: "frontend"})
    record = Learning.get_profile(scope).study_records["elixir"]
    assert record["notes"] == attrs["notes"]
    assert record["read"] and record["practiced"]
  end

  test "time edits retain accepted order while requirement edits preserve completion", %{
    scope: scope
  } do
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    order = ["233", "functional", "elixir", "exunit", "ecto", "phoenix"]
    {:ok, profile} = Learning.apply_order(scope, profile, order)
    {:ok, profile} = Learning.toggle_step(scope, profile, "233")
    {:ok, profile} = Learning.save_profile(scope, profile, %{daily_minutes: 60})
    assert profile.step_order == order
    {:ok, profile} = Learning.include_requirement(scope, profile, "13")
    assert "13" in profile.added_requirements
    {:ok, profile} = Learning.exclude_requirement(scope, profile, "233")
    assert profile.completed == ["233"]
    {:ok, profile} = Learning.include_requirement(scope, profile, "233")
    assert profile.completed == ["233"]
    {:ok, profile} = Learning.save_profile(scope, profile, %{goal: "frontend"})
    assert profile.added_requirements == []
    assert profile.excluded_requirements == []
    assert Learning.get_profile(scope).completed == ["233"]
  end

  test "requirement changes reject unknown IDs and stale revisions", %{scope: scope} do
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    assert {:error, :unknown_skill} = Learning.include_requirement(scope, profile, "invented")
    assert {:error, :unknown_skill} = Learning.exclude_requirement(scope, profile, "13")
    assert {:ok, _} = Learning.include_requirement(scope, profile, "13")
    assert {:error, _} = Learning.include_requirement(scope, profile, "92")
  end

  test "experience can be cleared without violating persistence constraints", %{scope: scope} do
    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{experience: "APIs"})

    assert {:ok, updated} = Learning.save_profile(scope, profile, %{experience: ""})
    assert updated.experience == ""
  end

  test "profiles, proficiency and completion persist across reloads and edits", %{scope: scope} do
    assert {:ok, profile} =
             Learning.save_profile(scope, Learning.get_profile(scope), %{
               experience: "C# APIs",
               skills: %{"91" => 3},
               daily_minutes: 30,
               goal: "elixir_web"
             })

    assert {:ok, _} = Learning.toggle_step(scope, profile, "233")
    reloaded = Learning.get_profile(scope)
    assert reloaded.completed == ["233"]
    assert reloaded.skills == %{"91" => 3}
    assert {:ok, _} = Learning.save_profile(scope, reloaded, %{goal: "api_service"})
    assert Learning.get_profile(scope).completed == ["233"]
  end

  test "invalid input and stale edits cannot overwrite a newer profile", %{scope: scope} do
    assert {:error, _} =
             Learning.save_profile(scope, Learning.get_profile(scope), %{daily_minutes: 0})

    assert {:error, _} =
             Learning.save_profile(scope, Learning.get_profile(scope), %{
               skills: %{"unknown" => 3}
             })

    assert {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    assert {:ok, _} = Learning.save_profile(scope, profile, %{daily_minutes: 60})
    assert {:error, _} = Learning.save_profile(scope, profile, %{daily_minutes: 15})
    assert Learning.get_profile(scope).daily_minutes == 60
  end
end
