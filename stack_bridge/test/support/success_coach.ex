defmodule StackBridge.Test.SuccessCoach do
  # Return a deterministic valid reorder for UI acceptance tests without contacting an external model.
  def propose(profile, _) do
    ids = StackBridge.Learning.Planner.build(profile).steps |> Enum.map(& &1.id)
    ids = Enum.take(ids, 3) ++ Enum.reverse(Enum.drop(ids, 3))

    {:ok,
     %{step_ids: ids, explanation: "Try a practical step first.", version: profile.lock_version}}
  end
end
