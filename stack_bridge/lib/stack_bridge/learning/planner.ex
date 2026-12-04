defmodule StackBridge.Learning.Planner do
  @moduledoc "Pure, reproducible gap analysis and progress-aware planning."
  alias StackBridge.Learning.Catalog

  def build(profile) do
    requirements = Catalog.requirements(profile.goal)

    {covered, missing} =
      Enum.split_with(requirements, fn {id, level, _, _, _} ->
        Map.get(profile.skills, id, 0) >= level
      end)

    steps =
      Enum.map(missing, fn {id, target, minutes, exercise, evidence} ->
        current = Map.get(profile.skills, id, 0)

        %{
          id: id,
          name: Catalog.skill(id)["name"],
          target: target,
          current: current,
          minutes: ceil(minutes * (target - current) / target),
          exercise: exercise,
          evidence: evidence,
          done: id in profile.completed
        }
      end)

    ordered =
      Enum.sort_by(steps, fn step ->
        Enum.find_index(profile.step_order, &(&1 == step.id)) ||
          length(profile.step_order) + Enum.find_index(steps, &(&1.id == step.id))
      end)

    remaining = Enum.reject(ordered, & &1.done)
    minutes = Enum.sum(Enum.map(remaining, & &1.minutes))

    %{
      steps: ordered,
      covered: Enum.map(covered, fn {id, _, _, _, _} -> Catalog.skill(id)["name"] end),
      remaining_minutes: minutes,
      sessions: ceil(minutes / profile.daily_minutes),
      done_count: Enum.count(ordered, & &1.done),
      next: List.first(remaining),
      retained_count:
        Enum.count(profile.completed, fn id -> Enum.any?(ordered, &(&1.id == id)) end)
    }
  end

  def valid_order?(profile, ids) when is_list(ids) do
    expected = Enum.map(build(profile).steps, & &1.id)

    length(ids) == length(expected) and Enum.sort(ids) == Enum.sort(expected) and
      prerequisites_met?(profile, ids)
  end

  def valid_order?(_, _), do: false

  defp prerequisites_met?(profile, ids) do
    positions = ids |> Enum.with_index() |> Map.new()

    Enum.all?(ids, fn id ->
      id in profile.completed or
        Enum.all?(Map.get(Catalog.prerequisites(), id, []), fn prerequisite ->
          prerequisite in profile.completed or not Map.has_key?(positions, prerequisite) or
            positions[prerequisite] < positions[id]
        end)
    end)
  end
end
