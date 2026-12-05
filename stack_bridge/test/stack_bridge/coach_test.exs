defmodule StackBridge.CoachTest do
  use ExUnit.Case, async: true
  alias StackBridge.{Coach, Learning.Planner, Learning.Profile}

  test "valid model output becomes a proposal without modifying progress" do
    profile = %Profile{
      completed: ["233"],
      skills: %{"91" => 3},
      milestone_records: %{"elixir_web:domain" => %{"evidence" => "PRIVATE_PROJECT_SENTINEL"}},
      study_records: %{"elixir" => %{"notes" => "PRIVATE_STUDY_SENTINEL"}}
    }

    ids = Enum.map(Planner.build(profile).steps, & &1.id)

    # Inspect the outgoing response contract and return a deterministic model-shaped body without network access.
    transport = fn payload, _ ->
      assert payload.response_format.type == "json_schema"
      assert :ok = StackBridge.Coach.Tokenizer.check(%{payload | model: "stackbridge-basic"})
      assert not String.contains?(Jason.encode!(payload.messages), "PRIVATE_STUDY_SENTINEL")
      assert not String.contains?(Jason.encode!(payload.messages), "PRIVATE_PROJECT_SENTINEL")
      assert Jason.decode!(List.last(payload.messages).content)["known_skills"] != []

      assert Jason.decode!(List.last(payload.messages).content)["project"]["name"] =~
               "support-ticket"

      assert payload.response_format.json_schema.schema.required == [
               "explanation",
               "moves",
               "adaptations"
             ]

      {:ok,
       %{
         "choices" => [
           %{
             "message" => %{
               "content" =>
                 Jason.encode!(%{explanation: "The existing order is suitable.", moves: []})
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
          # Simulate a transport timeout returned as data.
          fn _, _ -> {:error, :timeout} end,
          # Simulate a raised client failure to exercise exception recovery.
          fn _, _ -> raise "connection failure" end,
          # Simulate a successful HTTP body containing malformed completion JSON.
          fn _, _ -> {:ok, %{"choices" => [%{"message" => %{"content" => "bad json"}}]}} end,
          # Simulate valid JSON that references a skill outside the current plan.
          fn _, _ ->
            {:ok,
             %{
               "choices" => [
                 %{
                   "message" => %{
                     "content" =>
                       Jason.encode!(%{
                         explanation: "Oops",
                         moves: [%{step_id: "invented", after_id: "$end"}]
                       })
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

  test "schema-shaped output cannot use self anchors or violate prerequisites" do
    profile = %Profile{}

    for invalid <- [
          [%{"step_id" => "elixir", "after_id" => "$start"}],
          [%{"step_id" => "elixir", "after_id" => "elixir"}]
        ] do
      assert {:error, :invalid_proposal} =
               Coach.validate(profile, %{
                 "explanation" => "A reordered path",
                 "moves" => invalid
               })
    end
  end
end
