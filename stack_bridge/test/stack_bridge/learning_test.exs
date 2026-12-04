defmodule StackBridge.LearningTest do
  use StackBridge.DataCase
  alias StackBridge.Learning

  test "notebook completion is atomic, current-path-only and idempotent" do
    {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{})
    attrs = %{"notes" => "Evidence draft"}
    assert {:error, :unknown_step} = Learning.save_study(profile, "277", attrs, true)
    assert Learning.get_profile().study_records == %{}
    {:ok, profile} = Learning.save_study(profile, "elixir", attrs, true)
    {:ok, profile} = Learning.save_study(profile, "elixir", attrs, true)
    assert profile.completed == ["elixir"]
    assert profile.study_records["elixir"]["notes"] == "Evidence draft"
  end

  test "notebooks persist independently of goals and reject stale or malformed edits" do
    {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{})

    attrs = %{
      "notes" => "Pattern matching clicked.",
      "evidence" => "Three passing tests",
      "read" => "true",
      "practiced" => "true"
    }

    {:ok, saved} = Learning.save_study(profile, "elixir", attrs)
    assert saved.completed == []
    assert {:error, _} = Learning.save_study(profile, "elixir", %{"notes" => "stale"})
    assert {:error, _} = Learning.save_study(saved, "invented", attrs)

    assert {:error, _} =
             Learning.save_study(saved, "elixir", %{"notes" => String.duplicate("x", 10_001)})

    {:ok, _} = Learning.save_profile(saved, %{goal: "frontend"})
    record = Learning.get_profile().study_records["elixir"]
    assert record["notes"] == attrs["notes"]
    assert record["read"] and record["practiced"]
  end

  test "time edits retain accepted order while requirement edits preserve completion" do
    {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{})
    order = ["233", "functional", "elixir", "exunit", "ecto", "phoenix"]
    {:ok, profile} = Learning.apply_order(profile, order)
    {:ok, profile} = Learning.toggle_step(profile, "233")
    {:ok, profile} = Learning.save_profile(profile, %{daily_minutes: 60})
    assert profile.step_order == order
    {:ok, profile} = Learning.include_requirement(profile, "13")
    assert "13" in profile.added_requirements
    {:ok, profile} = Learning.exclude_requirement(profile, "233")
    assert profile.completed == ["233"]
    {:ok, profile} = Learning.include_requirement(profile, "233")
    assert profile.completed == ["233"]
    {:ok, profile} = Learning.save_profile(profile, %{goal: "frontend"})
    assert profile.added_requirements == []
    assert profile.excluded_requirements == []
    assert Learning.get_profile().completed == ["233"]
  end

  test "requirement changes reject unknown IDs and stale revisions" do
    {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{})
    assert {:error, :unknown_skill} = Learning.include_requirement(profile, "invented")
    assert {:error, :unknown_skill} = Learning.exclude_requirement(profile, "13")
    assert {:ok, _} = Learning.include_requirement(profile, "13")
    assert {:error, _} = Learning.include_requirement(profile, "92")
  end

  test "experience can be cleared without violating persistence constraints" do
    {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{experience: "APIs"})
    assert {:ok, updated} = Learning.save_profile(profile, %{experience: ""})
    assert updated.experience == ""
  end

  test "profiles, proficiency and completion persist across reloads and edits" do
    assert {:ok, profile} =
             Learning.save_profile(Learning.get_profile(), %{
               experience: "C# APIs",
               skills: %{"91" => 3},
               daily_minutes: 30,
               goal: "elixir_web"
             })

    assert {:ok, _} = Learning.toggle_step(profile, "233")
    reloaded = Learning.get_profile()
    assert reloaded.completed == ["233"]
    assert reloaded.skills == %{"91" => 3}
    assert {:ok, _} = Learning.save_profile(reloaded, %{goal: "api_service"})
    assert Learning.get_profile().completed == ["233"]
  end

  test "invalid input and stale edits cannot overwrite a newer profile" do
    assert {:error, _} = Learning.save_profile(Learning.get_profile(), %{daily_minutes: 0})

    assert {:error, _} =
             Learning.save_profile(Learning.get_profile(), %{skills: %{"unknown" => 3}})

    assert {:ok, profile} = Learning.save_profile(Learning.get_profile(), %{})
    assert {:ok, _} = Learning.save_profile(profile, %{daily_minutes: 60})
    assert {:error, _} = Learning.save_profile(profile, %{daily_minutes: 15})
    assert Learning.get_profile().daily_minutes == 60
  end
end
