defmodule StackBridge.Learning.MilestonesTest do
  use StackBridge.DataCase
  alias StackBridge.Learning
  alias StackBridge.Learning.{Milestones, Planner}
  import StackBridge.AccountsFixtures

  test "project evidence is explicit, owned, durable and retained across goals" do
    scope = user_scope_fixture()

    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{skills: %{"233" => 2}})

    key = "elixir_web:domain"

    assert {:error, :invalid_evidence} =
             Learning.save_milestone(scope, profile, key, %{
               "evidence" => "A passing test",
               "confirmed" => "true"
             })

    # Draft evidence may be saved before readiness, but it never grants mastery.
    {:ok, draft} =
      Learning.save_milestone(scope, profile, key, %{"evidence" => "Draft project commit"})

    refute Enum.find(Milestones.build(draft), &(&1.key == key)).done?

    ready =
      Enum.reduce(["functional", "elixir", "exunit"], draft, fn id, current ->
        {:ok, updated} = Learning.toggle_step(scope, current, id)
        updated
      end)

    assert {:error, :invalid_evidence} =
             Learning.save_milestone(scope, ready, key, %{"confirmed" => true})

    {:ok, saved} =
      Learning.save_milestone(scope, ready, key, %{
        "evidence" => "Commit abc: valid and invalid inputs pass mix test",
        "confirmed" => true
      })

    assert Enum.find(Milestones.build(Learning.get_profile(scope)), &(&1.key == key)).done?
    assert {:error, _} = Learning.save_milestone(scope, ready, key, %{"evidence" => "Stale"})

    assert {:error, :unauthorized} =
             Learning.save_milestone(user_scope_fixture(), saved, key, %{})

    assert {:error, :invalid_evidence} =
             Learning.save_milestone(scope, saved, "other:domain", %{})

    assert {:error, :invalid_evidence} =
             Learning.save_milestone(scope, saved, key, %{
               "evidence" => String.duplicate("x", 2001)
             })

    {:ok, changed} = Learning.save_profile(scope, saved, %{goal: "api_service"})
    assert changed.skills == %{"233" => 2}
    assert changed.milestone_records == saved.milestone_records
    {:ok, restored} = Learning.save_profile(scope, changed, %{goal: "elixir_web"})
    assert Enum.find(Milestones.build(restored), &(&1.key == key)).done?
    # Reopening a required skill reopens readiness without discarding evidence.
    {:ok, reopened} = Learning.toggle_step(scope, restored, "elixir")
    refute Enum.find(Milestones.build(reopened), &(&1.key == key)).done?
    assert reopened.milestone_records == saved.milestone_records
  end

  test "default path follows project milestones while accepted ordering and evidence survive edits" do
    scope = user_scope_fixture()
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    ids = Enum.map(Planner.build(profile).steps, & &1.id)
    assert ids == ["233", "functional", "elixir", "exunit", "phoenix", "ecto"]
    assert Planner.valid_order?(profile, ids)
    {:ok, custom} = Learning.include_requirement(scope, profile, "13")
    assert List.last(Milestones.build(custom)).id == "extension"
    assert "Docker" in List.last(Milestones.build(custom)).skills
    # A source-language claim cannot satisfy Elixir target proficiency.
    {:ok, source} = Learning.save_profile(scope, custom, %{skills: %{"91" => 3}})
    assert Enum.any?(Planner.build(source).steps, &(&1.id == "elixir"))
  end
end
