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

  def move_steps(profile, moves) when is_list(moves) and length(moves) <= 8 do
    ids = Enum.map(build(profile).steps, & &1.id)

    result =
      Enum.reduce_while(moves, {:ok, ids}, fn move, {:ok, order} ->
        case move_step(order, move) do
          {:ok, changed} -> {:cont, {:ok, changed}}
          error -> {:halt, error}
        end
      end)

    with {:ok, order} <- result,
         true <- valid_order?(profile, order) do
      {:ok, order}
    else
      _ -> {:error, :invalid_moves}
    end
  end

  def move_steps(_, _), do: {:error, :invalid_moves}

  defp move_step(ids, %{"step_id" => id, "after_id" => anchor}) do
    if id in ids and id != anchor and (anchor in ids or anchor in ["$start", "$end"]) do
      remaining = List.delete(ids, id)

      changed =
        case anchor do
          "$start" -> [id | remaining]
          "$end" -> remaining ++ [id]
          _ -> List.insert_at(remaining, Enum.find_index(remaining, &(&1 == anchor)) + 1, id)
        end

      {:ok, changed}
    else
      {:error, :invalid_move}
    end
  end

  defp move_step(_, _), do: {:error, :invalid_move}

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
