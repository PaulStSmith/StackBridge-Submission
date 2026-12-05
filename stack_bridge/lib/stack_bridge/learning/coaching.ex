defmodule StackBridge.Learning.Coaching do
  @moduledoc "Pure validation of bounded, learner-accepted exercise adaptations."
  alias StackBridge.Learning.Planner

  @doc """
  Validates at most one adapted unfinished exercise without changing progress.
  Practice steps are plain text instructions, never executable tools or code.
  """
  def validate(profile, adaptations) when is_list(adaptations) and length(adaptations) <= 1 do
    unfinished = Planner.build(profile).steps |> Enum.reject(& &1.done) |> Enum.map(& &1.id)

    if Enum.all?(adaptations, fn task -> valid_task?(task, unfinished) end),
      do: {:ok, adaptations},
      else: {:error, :invalid_adaptation}
  end

  # Reject malformed arrays and whole-curriculum rewrites.
  def validate(_, _), do: {:error, :invalid_adaptation}

  # Preserve exactly the accepted text fields; do not allow hidden completion,
  # goal, estimate, skill or notebook changes through an agent-generated object.
  defp valid_task?(task, unfinished) when is_map(task) do
    Enum.sort(Map.keys(task)) == ["evidence", "exercise", "practice_steps", "step_id"] and
      task["step_id"] in unfinished and text?(task["exercise"], 500) and
      text?(task["evidence"], 240) and practice_steps?(task["practice_steps"])
  end

  # Reject non-object adaptations before reading any fields.
  defp valid_task?(_, _), do: false

  # Bound learner-facing text and reject blanks without interpreting HTML or URLs.
  defp text?(value, maximum) when is_binary(value),
    do: String.valid?(value) and String.length(String.trim(value)) in 3..maximum

  # Non-text instructions cannot enter the stored learning task.
  defp text?(_, _), do: false

  # A short sequence creates achievable practice without adding new skill IDs.
  defp practice_steps?(steps) when is_list(steps) and length(steps) in 2..3,
    do: Enum.all?(steps, &text?(&1, 160)) and length(Enum.uniq(steps)) == length(steps)

  # Reject oversized, missing or malformed practice sequences.
  defp practice_steps?(_), do: false
end
