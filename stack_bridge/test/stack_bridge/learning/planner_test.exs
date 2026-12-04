defmodule StackBridge.Learning.PlannerTest do
  use ExUnit.Case, async: true
  alias StackBridge.Learning.{Catalog, Planner, Profile}

  test "unmodified goals retain their own curated exercises and estimates" do
    for goal <- Catalog.goal_ids() do
      assert Catalog.profile_requirements(%Profile{goal: goal}) == Catalog.requirements(goal)
    end
  end

  test "custom gaps expand explicit prerequisites and honor deliberate exclusions" do
    profile = %Profile{added_requirements: ["521"], excluded_requirements: ["233"]}
    plan = Planner.build(profile)
    ids = Enum.map(plan.steps, & &1.id)
    assert "521" in ids and "9" in ids and "7" in ids
    refute "233" in ids
    assert Planner.valid_order?(profile, ids)
    assert length(ids) == length(Enum.uniq(ids))
  end

  test "explicit moves compute the requested order and preserve every completed step" do
    profile = %Profile{skills: %{"233" => 2}, completed: ["functional"]}

    moves = [
      %{"step_id" => "exunit", "after_id" => "elixir"},
      %{"step_id" => "phoenix", "after_id" => "$end"}
    ]

    assert {:ok, ["functional", "elixir", "exunit", "ecto", "phoenix"] = ids} =
             Planner.move_steps(profile, moves)

    assert Planner.build(%{profile | step_order: ids}).done_count == 1

    assert {:error, :invalid_moves} =
             Planner.move_steps(profile, [%{"step_id" => "missing", "after_id" => "$end"}])

    assert {:error, :invalid_moves} =
             Planner.move_steps(profile, [%{"step_id" => "phoenix", "after_id" => "$start"}])

    assert {:error, :invalid_moves} = Planner.move_steps(profile, "not a list")
    assert {:error, :invalid_moves} = Planner.move_steps(profile, List.duplicate(hd(moves), 9))
  end

  test "proficiency covers requirements and estimates shrink with existing knowledge" do
    profile = %Profile{skills: %{"233" => 2, "elixir" => 1}}
    plan = Planner.build(profile)
    assert "Git" in plan.covered
    refute Enum.any?(plan.steps, &(&1.id == "233"))
    assert Enum.find(plan.steps, &(&1.id == "elixir")).minutes == 60
    assert plan.sessions == ceil(plan.remaining_minutes / 30)
  end

  test "completion survives goal changes and completed steps are not next" do
    profile = %Profile{completed: ["233", "elixir"]}
    assert Planner.build(profile).next.id == "functional"
    changed = %{profile | goal: "api_service"}
    assert Enum.find(Planner.build(changed).steps, &(&1.id == "233")).done

    assert Enum.find(Planner.build(%{changed | goal: "elixir_web"}).steps, &(&1.id == "elixir")).done
  end

  test "all covered goal produces an empty finished plan" do
    # Give the fixture every required proficiency to exercise the genuinely empty-path outcome.
    skills =
      Map.new(Catalog.requirements("elixir_web"), fn {id, level, _, _, _} -> {id, level} end)

    assert %{steps: [], sessions: 0, next: nil} = Planner.build(%Profile{skills: skills})
  end

  test "order proposals must include each current step exactly once" do
    profile = %Profile{}
    ids = Enum.map(Planner.build(profile).steps, & &1.id)
    assert Planner.valid_order?(profile, ids)
    refute Planner.valid_order?(profile, Enum.reverse(ids))
    refute Planner.valid_order?(profile, ["made-up" | ids])
    refute Planner.valid_order?(profile, tl(ids))
    refute Planner.valid_order?(profile, %{})
  end
end
