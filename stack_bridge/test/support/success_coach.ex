defmodule StackBridge.Test.SuccessCoach do
  # Return a deterministic valid reorder for UI acceptance tests without contacting an external model.
  @doc "Returns a deterministic proposal without network access."
  def propose(profile, _request, _options \\ []) do
    ids = StackBridge.Learning.Planner.build(profile).steps |> Enum.map(& &1.id)
    ids = Enum.take(ids, 3) ++ Enum.reverse(Enum.drop(ids, 3))

    {:ok,
     %{
       step_ids: ids,
       explanation: "Try a practical step first.",
       version: profile.lock_version,
       adaptations: [
         %{
           "step_id" => "exunit",
           "exercise" => "Port a tiny C# validation test to ExUnit.",
           "evidence" => "Run two passing ExUnit assertions.",
           "practice_steps" => ["Write one passing assertion.", "Add an invalid-input assertion."]
         }
       ]
     }}
  end
end
