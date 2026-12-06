defmodule StackBridge.CurriculumTest do
  use StackBridge.DataCase
  alias StackBridge.{CurriculumGenerator, Learning}
  alias StackBridge.Learning.{Curriculum, Profile}
  alias StackBridge.Test.CurriculumFixture, as: Fixture

  # Lesson count follows provider proposals rather than a fixed pedagogical cap of one or two.
  test "a step can teach many lessons and requires evidence in sequence" do
    scope = StackBridge.AccountsFixtures.user_scope_fixture()
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    draft = Fixture.complete(profile)
    base = hd(draft["lessons"]["m1"])

    lessons =
      Enum.map(1..5, fn n ->
        base
        |> Map.put("title", "Program increment #{n}")
        |> Map.put(
          "teaching",
          "Explain immutable values, demonstrate a small transformation and check the unchanged input."
        )
        |> Map.put("deliverable", "Add behavior #{n} to the same ticket program.")
      end)

    assert {:ok, expanded} = Curriculum.expand(draft, "m1", %{"lessons" => lessons})
    assert length(expanded["lessons"]["m1"]) == 5
    {:ok, accepted} = Learning.accept_curriculum(scope, profile, expanded)
    [first, second | _] = Curriculum.lessons(accepted.curricula[accepted.goal])
    refute Curriculum.ready?(accepted, accepted.curricula[accepted.goal], second["key"])

    assert {:error, _} =
             Learning.save_curriculum_lesson(scope, accepted, second["key"], %{
               "evidence" => "Premature evidence",
               "complete" => "true"
             })

    assert {:ok, draft_saved} =
             Learning.save_curriculum_lesson(scope, accepted, second["key"], %{
               "notes" => "Draft work",
               "complete" => "false"
             })

    {:ok, progressed} =
      Learning.save_curriculum_lesson(scope, draft_saved, first["key"], %{
        "evidence" => "First increment checks pass",
        "complete" => "true"
      })

    assert Curriculum.ready?(progressed, progressed.curricula[progressed.goal], second["key"])

    {:ok, reopened} =
      Learning.save_curriculum_lesson(scope, progressed, first["key"], %{"complete" => "false"})

    refute Curriculum.ready?(reopened, reopened.curricula[reopened.goal], second["key"])
    assert reopened.curriculum_records[second["key"]]["notes"] == "Draft work"
  end

  # Earlier-only edges alone permit disconnected steps; waterfall plans require the immediate predecessor.
  test "outline rejects a step that skips its immediate predecessor" do
    {:ok, draft} = Curriculum.brief(%Profile{}, Fixture.attrs())

    value =
      put_in(Fixture.outline_value(draft), ["milestones", Access.at(2), "depends_on"], ["m1"])

    assert {:error, :invalid_outline} = Curriculum.outline(draft, value)
  end

  # A course must expose concrete setup prerequisites before code-writing lessons.
  test "generated setup instructions survive acceptance and reject malformed values" do
    profile = %Profile{}
    {:ok, draft} = Curriculum.brief(profile, Fixture.attrs())

    outline =
      Map.put(Fixture.outline_value(draft), "prerequisites", [
        "Create a Phoenix project with mix phx.new ticket_bridge --database sqlite3, install dependencies and verify mix test."
      ])

    assert {:ok, outlined} = Curriculum.outline(draft, outline)

    complete =
      Enum.reduce(outlined["outline"]["milestones"], outlined, fn m, acc ->
        {:ok, expanded} = Fixture.expand(profile, acc, m["id"])
        expanded
      end)

    assert {:ok, accepted} = Curriculum.review(profile, complete)
    assert accepted["outline"]["prerequisites"] == outline["prerequisites"]

    for invalid <- [nil, [], [String.duplicate("x", 2001)], [123]] do
      assert {:error, :invalid_outline} =
               Curriculum.outline(draft, Map.put(outline, "prerequisites", invalid))
    end
  end

  # Real output exposed premature full-program integration in early lessons.
  # Expansion now sees its place in the course and prior program increments.
  test "teaching expansion receives the whole sequence and final-step boundary" do
    profile = %Profile{}
    draft = Fixture.complete(profile)

    for {id, final?} <- [{"m2", false}, {"m3", true}] do
      milestone = Curriculum.milestone(draft, id)

      transport = fn payload, _ ->
        context = payload.messages |> List.last() |> Map.fetch!(:content) |> Jason.decode!()
        assert context["is_final_step"] == final?
        assert length(context["course_steps"]) == 3
        assert context["earlier_deliverables"] != []
        assert payload.response_format.json_schema.schema.properties.lessons.maxItems > 2

        assert "teaching" in payload.response_format.json_schema.schema.properties.lessons.items.required

        {:ok,
         %{
           "choices" => [
             %{"message" => %{"content" => Jason.encode!(Fixture.lesson_value(milestone))}}
           ]
         }}
      end

      assert {:ok, _} = CurriculumGenerator.expand(profile, draft, id, transport: transport)
    end
  end

  # Every onboarding goal must produce a valid brief before any inference runs.
  test "all curated objectives produce bounded onboarding briefs" do
    for goal <- StackBridge.Learning.Catalog.goal_ids() do
      profile = %StackBridge.Learning.Profile{goal: goal}
      assert {:ok, draft} = Curriculum.brief(profile, Curriculum.starting_attrs(profile))
      assert draft["goal"] == goal
      assert draft["brief"]["destination"] == StackBridge.Learning.Catalog.project_objective(goal)
    end
  end

  # The onboarding journey explicitly selects CLI even when the coach uses HTTP.
  test "onboarding CLI respects unavailability without falling back to HTTP" do
    previous = Application.get_env(:stack_bridge, :coach, [])
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, previous) end)
    Application.put_env(:stack_bridge, :coach, backend: :http, allow_codex: false)
    profile = %StackBridge.Learning.Profile{}
    {:ok, draft} = Curriculum.brief(profile, Curriculum.starting_attrs(profile))
    assert {:error, :codex_unavailable} = StackBridge.CliCurriculum.outline(profile, draft)
  end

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
