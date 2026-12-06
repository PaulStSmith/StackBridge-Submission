defmodule StackBridge.ProgramReviewTest do
  use StackBridge.DataCase
  alias StackBridge.Learning
  alias StackBridge.Learning.{Curriculum, ProgramReview}
  alias StackBridge.Test.CurriculumFixture, as: Fixture

  setup do
    original = Application.get_env(:stack_bridge, :coach, [])
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, original) end)
    scope = StackBridge.AccountsFixtures.user_scope_fixture()

    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{experience: "C# projects"})

    {:ok, profile} = Learning.accept_curriculum(scope, profile, Fixture.complete(profile))
    %{scope: scope, profile: profile}
  end

  # Reusable synthetic findings describe a real missing validation check, not personal code.
  defp feedback(profile) do
    %{
      "summary" => "Static review found missing title validation; execution was not performed.",
      "coverage" =>
        Enum.map(
          profile.curricula[profile.goal]["brief"]["requirements"],
          &%{
            "id" => &1["id"],
            "status" => "uncertain",
            "comment" => "Runtime evidence is not available."
          }
        ),
      "findings" => [
        %{
          "priority" => "P1",
          "title" => "Reject blank titles",
          "description" => "Ticket.new/1 accepts blank titles, violating the program objective.",
          "confidence" => "confirmed",
          "file" => "ticket.ex",
          "line" => 2
        }
      ],
      "next_actions" => ["Add a blank-title test and reject blank input."]
    }
  end

  # Replace only native transport; real CLI dispatch, parsing and validation remain active.
  defp configure_runner(value, inspect_prompt \\ fn _ -> :ok end) do
    runner = fn _, args, _, _, _ ->
      inspect_prompt.(List.last(args))
      output = args |> Enum.drop_while(&(&1 != "--output-last-message")) |> Enum.at(1)
      File.write!(output, Jason.encode!(value))
      :ok
    end

    Application.put_env(:stack_bridge, :coach,
      backend: :http,
      allow_codex: true,
      codex_executable: "fixture",
      codex_runner: runner
    )
  end

  test "code review is explicit, private-context limited and persisted only after acceptance", %{
    scope: scope,
    profile: profile
  } do
    profile = %{profile | study_records: %{"elixir" => %{"notes" => "PRIVATE_NOTE"}}}
    source = "# ticket.ex\ndefmodule Ticket do\n def new(title), do: %{title: title}\nend"

    configure_runner(feedback(profile), fn prompt ->
      assert prompt =~ "def new(title)"
      assert prompt =~ "C# projects"
      assert prompt =~ "STATIC analysis"
      refute prompt =~ "PRIVATE_NOTE"
    end)

    assert {:ok, proposal} = ProgramReview.evaluate(profile, source, "progress")
    assert proposal["runtime_executed"] == false
    assert Learning.get_profile(scope).curriculum_reviews == %{}
    assert {:ok, saved} = Learning.save_program_review(scope, profile, proposal)
    reloaded = Learning.get_profile(scope)
    assert reloaded.curriculum_reviews == saved.curriculum_reviews
    refute Jason.encode!(reloaded.curriculum_reviews) =~ "def new(title)"
    assert saved.curriculum_records == profile.curriculum_records
    assert saved.completed == profile.completed
    assert saved.curricula == profile.curricula
    assert {:error, _} = Learning.save_program_review(scope, saved, proposal)
    other = StackBridge.AccountsFixtures.user_scope_fixture()
    assert {:error, :unauthorized} = Learning.save_program_review(other, profile, proposal)
  end

  test "final review requires complete lessons and malformed submissions never reach CLI", %{
    profile: profile
  } do
    assert {:error, :invalid_submission} = ProgramReview.context(profile, "source", "final")

    for source <- ["", nil, String.duplicate("x", 16_001)] do
      assert {:error, :invalid_submission} = ProgramReview.context(profile, source, "progress")
    end

    assert {:error, :invalid_submission} = ProgramReview.context(profile, "source", "invented")

    records =
      Map.new(
        Curriculum.lessons(profile.curricula[profile.goal]),
        &{&1["key"], %{"complete" => true}}
      )

    complete = %{profile | curriculum_records: records}
    assert {:ok, context} = ProgramReview.context(complete, "source", "final")
    assert context.progress.completed == context.progress.total
    assert context.current_step == nil
  end

  test "malformed findings and incomplete requirement coverage are rejected", %{profile: profile} do
    valid = feedback(profile)

    for invalid <- [
          nil,
          %{},
          Map.put(valid, "coverage", []),
          Map.put(valid, "findings", ["Unstructured claim"]),
          put_in(valid, ["findings", Access.at(0), "priority"], "P0"),
          put_in(valid, ["findings", Access.at(0), "line"], -1),
          put_in(valid, ["coverage", Access.at(0), "status"], "passed")
        ] do
      assert {:error, :invalid_review} = ProgramReview.validate_feedback(profile, invalid)
    end

    configure_runner(%{})
    assert {:error, :invalid_review} = ProgramReview.evaluate(profile, "source", "progress")
  end

  test "provider failure and changed progress preserve accepted work", %{
    scope: scope,
    profile: profile
  } do
    Application.put_env(:stack_bridge, :coach, allow_codex: false)
    assert {:error, :codex_unavailable} = ProgramReview.evaluate(profile, "source", "progress")
    configure_runner(feedback(profile))
    {:ok, proposal} = ProgramReview.evaluate(profile, "source", "progress")
    [first | _] = Curriculum.lessons(profile.curricula[profile.goal])

    {:ok, changed} =
      Learning.save_curriculum_lesson(scope, profile, first["key"], %{
        "evidence" => "Test evidence",
        "complete" => "true"
      })

    assert {:error, :invalid_review} = ProgramReview.review(changed, proposal)
    assert Learning.get_profile(scope).curriculum_reviews == %{}
    assert changed.curricula == profile.curricula
  end
end
