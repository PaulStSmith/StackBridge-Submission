defmodule StackBridge.Learning.Planner do
  @moduledoc "Pure, reproducible gap analysis and progress-aware planning."
  alias StackBridge.Learning.Catalog

  @doc """
  Builds a reproducible learning plan from a validated profile.

  Proficiency covers requirements independently of completion history. Remaining
  effort scales by the proficiency gap; completed steps stay visible but do not
  contribute to remaining minutes or the next unfinished step.
  """
  # Derive gaps, estimated effort, ordering and next work from a validated profile without I/O or mutation.
  def build(profile) do
    requirements = Catalog.profile_requirements(profile)

    # Separate already-covered requirements from gaps using each goal's target proficiency.
    {covered, missing} =
      Enum.split_with(requirements, fn {id, level, _, _, _} ->
        Map.get(profile.skills, id, 0) >= level
      end)

    # Build one actionable step per gap and scale its estimate by the remaining proficiency fraction.
    milestone_order = StackBridge.Learning.Milestones.skill_order(profile.goal)

    steps =
      missing
      |> Enum.sort_by(fn {id, _, _, _, _} ->
        Enum.find_index(milestone_order, &(&1 == id)) || length(milestone_order)
      end)
      |> Enum.map(fn {id, target, minutes, exercise, evidence} ->
        current = Map.get(profile.skills, id, 0)
        task = Map.get(profile.coach_tasks, id, %{})
        guide = StackBridge.Learning.ProjectGuide.for_step(profile.goal, id)

        %{
          id: id,
          name: Catalog.skill(id)["name"],
          guide: guide,
          target: target,
          current: current,
          minutes: ceil(minutes * (target - current) / target),
          exercise: Map.get(task, "exercise", exercise),
          # A model may suggest an easier exercise, but must not silently weaken
          # the project's acceptance contract (for example, omit repeated closure).
          evidence: if(guide, do: evidence, else: Map.get(task, "evidence", evidence)),
          coach_evidence: Map.get(task, "evidence"),
          practice_steps: Map.get(task, "practice_steps", []),
          coached?: task != %{},
          done: id in profile.completed
        }
      end)

    # Saved IDs sort first. Newly relevant skills follow in curated catalog order
    # rather than acquiring an arbitrary position when a goal/profile changes.
    # Use saved positions when present; otherwise preserve each newly relevant step's curated index.
    ordered =
      Enum.sort_by(steps, fn step ->
        Enum.find_index(profile.step_order, &(&1 == step.id)) ||
          length(profile.step_order) + Enum.find_index(steps, &(&1.id == step.id))
      end)

    remaining = Enum.reject(ordered, & &1.done)
    minutes = Enum.sum(Enum.map(remaining, & &1.minutes))

    %{
      steps: ordered,
      milestones: StackBridge.Learning.Milestones.build(profile),
      project: StackBridge.Learning.ProjectGuide.for_goal(profile.goal),
      # Translate covered IDs to display labels without reintroducing them into the gap list.
      covered: Enum.map(covered, fn {id, _, _, _, _} -> Catalog.skill(id)["name"] end),
      remaining_minutes: minutes,
      sessions: ceil(minutes / profile.daily_minutes),
      done_count: Enum.count(ordered, & &1.done),
      next: List.first(remaining),
      # Count only completion evidence relevant to this goal; retain all other evidence in the profile.
      retained_count:
        Enum.count(profile.completed, fn id -> Enum.any?(ordered, &(&1.id == id)) end)
    }
  end

  @doc "Checks that an order is a complete permutation of current gaps and respects prerequisites."
  # Require every current gap ID exactly once, then check explicit learning prerequisites.
  def valid_order?(profile, ids) when is_list(ids) do
    expected = Enum.map(build(profile).steps, & &1.id)

    length(ids) == length(expected) and Enum.sort(ids) == Enum.sort(expected) and
      prerequisites_met?(profile, ids)
  end

  # Reject non-list provider output before attempting enumeration.
  def valid_order?(_, _), do: false

  @doc """
  Applies a bounded sequence of move descriptions without saving the profile.

  `after_id` accepts a known step ID, `$start`, or `$end`. A malformed move or
  invalid final prerequisite order rejects the entire batch. Intermediate orders
  may temporarily violate prerequisites while later moves repair the sequence.
  """
  # Execute at most eight model-proposed moves in sequence; reject the entire proposal if any move or the final order is invalid.
  def move_steps(profile, moves) when is_list(moves) and length(moves) <= 8 do
    ids = Enum.map(build(profile).steps, & &1.id)

    # Stop on the first invalid move so no partially executed order can become a preview.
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

  # Reject malformed or oversized move batches without changing the profile.
  def move_steps(_, _), do: {:error, :invalid_moves}

  # Remove a known step before reinserting it at its requested anchor; this preserves membership and avoids duplicate IDs.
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

  # Reject move objects that do not provide both required fields.
  defp move_step(_, _), do: {:error, :invalid_move}

  # Compare prerequisite positions only for unfinished steps. Completed or already-covered prerequisites do not need to precede the remaining work.
  defp prerequisites_met?(profile, ids) do
    positions = ids |> Enum.with_index() |> Map.new()

    # Check each unfinished step against the explicitly curated prerequisites.
    Enum.all?(ids, fn id ->
      # A prerequisite is satisfied if completed, already covered, or positioned before this step.
      id in profile.completed or
        Enum.all?(Map.get(Catalog.prerequisites(), id, []), fn prerequisite ->
          prerequisite in profile.completed or not Map.has_key?(positions, prerequisite) or
            positions[prerequisite] < positions[id]
        end)
    end)
  end
end
