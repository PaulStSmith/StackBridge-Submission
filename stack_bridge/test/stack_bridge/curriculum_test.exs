defmodule StackBridge.CurriculumTest do
  use StackBridge.DataCase
  alias StackBridge.{CurriculumGenerator, Learning}
  alias StackBridge.Learning.{Curriculum, Profile}
  alias StackBridge.Test.CurriculumFixture, as: Fixture

  test "malformed briefs fail safely and content identity survives map/JSON round trips" do
    for attrs <- [
          %{"requirements" => nil},
          %{"requirements" => 123},
          nil,
          Map.put(Fixture.attrs(), "destination", nil),
          Map.put(Fixture.attrs(), "requirements", "same requirement\nsame requirement")
        ] do
      assert {:error, :invalid_brief} = Curriculum.brief(%Profile{}, attrs)
    end

    draft = Fixture.complete(%Profile{})
    [lesson | _] = Curriculum.lessons(draft)
    [round_trip | _] = draft |> Jason.encode!() |> Jason.decode!() |> Curriculum.lessons()
    assert lesson["key"] == round_trip["key"]

    assert Curriculum.fingerprint(%{"a" => 1, "b" => [2, 3]}) ==
             Curriculum.fingerprint(Map.new([{"b", [2, 3]}, {"a", 1}]))
  end

  test "staged generation cannot bypass disabled remote inference" do
    original = Application.fetch_env!(:stack_bridge, :coach)
    # Restore the shared provider configuration even if an assertion fails.
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, original) end)

    Application.put_env(
      :stack_bridge,
      :coach,
      Keyword.merge(original,
        url: "https://remote.invalid/v1/chat/completions",
        remote_enabled: false,
        allow_local: false
      )
    )

    {:ok, draft} = Curriculum.brief(%Profile{}, Fixture.attrs())
    # Reaching this transport would demonstrate a spend-gate regression.
    forbidden = fn _, _ -> flunk("Disabled remote transport was called") end
    assert {:error, _} = CurriculumGenerator.outline(%Profile{}, draft, transport: forbidden)
  end

  test "outline rejects missing coverage, invented skills, extra fields and forward dependencies" do
    {:ok, draft} = Curriculum.brief(%Profile{}, Fixture.attrs())
    value = Fixture.outline_value(draft)
    [first | rest] = value["milestones"]

    for invalid <- [
          nil,
          %{},
          %{"milestones" => nil},
          %{"milestones" => [first]},
          %{"milestones" => [%{first | "depends_on" => ["m2"]} | rest]},
          %{"milestones" => [%{first | "skill_ids" => ["invented"]} | rest]},
          %{"milestones" => [%{first | "requirement_ids" => ["r2"]} | rest]},
          Map.put(value, "completed", true)
        ] do
      assert {:error, :invalid_outline} = Curriculum.outline(draft, invalid)
    end

    assert {:ok, outlined} = Curriculum.outline(draft, value)
    m = hd(value["milestones"])
    lesson_value = Fixture.lesson_value(m)
    [lesson] = lesson_value["lessons"]

    for invalid <- [
          %{"lessons" => []},
          %{"lessons" => nil},
          %{"lessons" => [%{lesson | "requirement_ids" => ["r8"]}]},
          %{"lessons" => [%{lesson | "skill_id" => "ecto"}]},
          %{"lessons" => [Map.put(lesson, "url", "https://invented.invalid")]},
          %{"lessons" => [%{lesson | "minutes" => -1}]}
        ] do
      assert {:error, :invalid_lessons} = Curriculum.expand(outlined, m["id"], invalid)
    end

    assert {:error, :invalid_curriculum} = Curriculum.review(%Profile{}, outlined)
    assert {:ok, _} = Curriculum.review(%Profile{}, Fixture.complete(%Profile{}))
    assert {:error, :invalid_curriculum} = Curriculum.review(%Profile{}, %{"brief" => nil})
  end

  test "transport failure and malformed output preserve input and exclude private records" do
    profile = %Profile{
      experience: "Synthetic C# developer",
      study_records: %{"elixir" => %{"notes" => "PRIVATE_NOTE"}},
      curriculum_records: %{"secret" => %{"evidence" => "PRIVATE_EVIDENCE"}}
    }

    {:ok, draft} = Curriculum.brief(profile, Fixture.attrs())

    # Inspect the actual outgoing staged payload, then return bounded synthetic JSON.
    transport = fn payload, _ ->
      serialized = Jason.encode!(payload)
      refute serialized =~ "PRIVATE_NOTE"
      refute serialized =~ "PRIVATE_EVIDENCE"
      assert payload.max_tokens == 600
      assert payload.response_format.type == "json_schema"
      assert payload.messages |> List.last() |> Map.fetch!(:content) =~ "Synthetic C#"

      {:ok,
       %{
         "choices" => [
           %{"message" => %{"content" => Jason.encode!(Fixture.outline_value(draft))}}
         ]
       }}
    end

    assert {:ok, _} = CurriculumGenerator.outline(profile, draft, transport: transport)

    for transport <- [
          # Simulate a timeout as returned data.
          fn _, _ -> {:error, :timeout} end,
          # Simulate provider JSON that fails parsing.
          fn _, _ -> {:ok, %{"choices" => [%{"message" => %{"content" => "bad json"}}]}} end,
          # Simulate provider output with valid JSON but no valid stages.
          fn _, _ -> {:ok, %{"choices" => [%{"message" => %{"content" => "{}"}}]}} end
        ] do
      assert {:error, _} = CurriculumGenerator.outline(profile, draft, transport: transport)
    end

    assert profile.curricula == %{}
    assert draft["outline"] == nil
  end

  test "acceptance and regeneration preserve skills, notebooks, progress and archived lesson evidence" do
    scope = StackBridge.AccountsFixtures.user_scope_fixture()
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, profile} = Learning.toggle_step(scope, profile, "functional")

    {:ok, profile} =
      Learning.save_study(scope, profile, "elixir", %{
        "notes" => "Original notebook",
        "evidence" => "Original evidence"
      })

    draft = Fixture.complete(profile)
    assert Learning.get_profile(scope).curricula == %{}
    assert {:ok, accepted} = Learning.accept_curriculum(scope, profile, draft)
    assert accepted.completed == profile.completed
    assert accepted.study_records == profile.study_records
    assert {:error, _} = Learning.accept_curriculum(scope, accepted, draft)

    assert {:error, :unauthorized} =
             Learning.accept_curriculum(
               StackBridge.AccountsFixtures.user_scope_fixture(),
               profile,
               draft
             )

    [lesson | _] = Curriculum.lessons(accepted.curricula[accepted.goal])

    assert {:error, _} =
             Learning.save_curriculum_lesson(scope, accepted, lesson["key"], %{
               "complete" => "true"
             })

    assert {:error, _} = Learning.save_curriculum_lesson(scope, accepted, "invented", %{})

    assert {:ok, recorded} =
             Learning.save_curriculum_lesson(scope, accepted, lesson["key"], %{
               "notes" => "My new lesson notes",
               "evidence" => "Tests demonstrate the behavior",
               "complete" => "true"
             })

    regenerated = Fixture.complete(recorded)
    assert {:ok, same} = Learning.accept_curriculum(scope, recorded, regenerated)
    assert same.curriculum_records[lesson["key"]]["complete"]

    changed =
      put_in(
        Fixture.complete(same),
        ["lessons", "m1", Access.at(0), "objective"],
        "A different exercise with a different completion claim"
      )

    assert {:ok, updated} = Learning.accept_curriculum(scope, same, changed)
    [different | _] = Curriculum.lessons(updated.curricula[updated.goal])
    assert different["key"] != lesson["key"]
    refute Map.has_key?(updated.curriculum_records, different["key"])
    assert updated.curriculum_records[lesson["key"]]["notes"] == "My new lesson notes"
    assert map_size(updated.curricula) > 1
    assert updated.study_records == profile.study_records
    assert updated.completed == profile.completed

    {:ok, other_goal} = Learning.save_profile(scope, updated, %{goal: "api_service"})
    assert other_goal.curricula == updated.curricula
    assert other_goal.curriculum_records == updated.curriculum_records
    reloaded = Learning.get_profile(scope)
    assert reloaded.study_records == profile.study_records
    assert reloaded.curriculum_records == updated.curriculum_records

    assert {:error, _} =
             Learning.save_curriculum_lesson(scope, accepted, lesson["key"], %{
               "notes" => "Stale overwrite"
             })
  end
end
