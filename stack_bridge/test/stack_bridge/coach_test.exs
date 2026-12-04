defmodule StackBridge.CoachTest do
  use ExUnit.Case, async: true
  alias StackBridge.{Coach, Learning.Planner, Learning.Profile}

  test "valid model output becomes a proposal without modifying progress" do
    profile = %Profile{completed: ["233"]}
    ids = Enum.map(Planner.build(profile).steps, & &1.id)

    transport = fn payload, _ ->
      assert payload.response_format == %{type: "json_object"}

      {:ok,
       %{
         "choices" => [
           %{
             "message" => %{
               "content" =>
                 Jason.encode!(%{explanation: "Start with a practical win.", step_ids: ids})
             }
           }
         ]
       }}
    end

    assert {:ok, %{step_ids: ^ids, version: 1}} =
             Coach.propose(profile, "Practical work first", transport: transport)

    assert profile.completed == ["233"]
  end

  test "provider failures, malformed JSON and invented steps are recoverable" do
    profile = %Profile{}

    for transport <- [
          fn _, _ -> {:error, :timeout} end,
          fn _, _ -> raise "connection failure" end,
          fn _, _ -> {:ok, %{"choices" => [%{"message" => %{"content" => "bad json"}}]}} end,
          fn _, _ ->
            {:ok,
             %{
               "choices" => [
                 %{
                   "message" => %{
                     "content" => Jason.encode!(%{explanation: "Oops", step_ids: ["invented"]})
                   }
                 }
               ]
             }}
          end
        ] do
      assert {:error, :unavailable} = Coach.propose(profile, "Help", transport: transport)
    end

    assert {:error, :invalid_request} = Coach.propose(profile, "")
  end
end
