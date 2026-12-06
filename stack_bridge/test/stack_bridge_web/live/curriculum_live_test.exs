defmodule StackBridgeWeb.CurriculumLiveTest do
  use StackBridgeWeb.ConnCase
  import Phoenix.LiveViewTest
  alias StackBridge.Learning
  alias StackBridge.Test.CurriculumFixture, as: Fixture
  setup :register_and_log_in_user

  setup do
    Application.put_env(:stack_bridge, :curriculum_client, Fixture)
    # Restore inference selection after each test, including assertion failures.
    on_exit(fn -> Application.delete_env(:stack_bridge, :curriculum_client) end)
    :ok
  end

  # Exercise code review through native transport doubles, real UI validation and persisted feedback.
  test "code review displays located findings and saves separately from progress", %{
    conn: conn,
    scope: scope
  } do
    original = Application.get_env(:stack_bridge, :coach, [])
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, original) end)
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, profile} = Learning.accept_curriculum(scope, profile, Fixture.complete(profile))

    feedback = %{
      "summary" => "Static inspection found missing validation.",
      "coverage" =>
        Enum.map(
          profile.curricula[profile.goal]["brief"]["requirements"],
          &%{
            "id" => &1["id"],
            "status" => "uncertain",
            "comment" => "Execution still needs verification."
          }
        ),
      "findings" => [
        %{
          "priority" => "P1",
          "title" => "Reject blank titles",
          "description" => "Ticket.new/1 accepts invalid titles.",
          "confidence" => "confirmed",
          "file" => "ticket.ex",
          "line" => 2
        }
      ],
      "next_actions" => ["Add blank-title validation and a regression test."]
    }

    runner = fn _, args, _, _, _ ->
      output = args |> Enum.drop_while(&(&1 != "--output-last-message")) |> Enum.at(1)
      File.write!(output, Jason.encode!(feedback))
      :ok
    end

    Application.put_env(:stack_bridge, :coach,
      allow_codex: true,
      codex_executable: "fixture",
      codex_runner: runner
    )

    {:ok, view, _} = live(conn, ~p"/curriculum")

    view
    |> form("#program-review-form",
      review: %{source: "# ticket.ex\ndefmodule Ticket do end", mode: "final"}
    )
    |> render_submit()

    assert has_element?(view, "#program-review-error", "all lessons")

    view
    |> form("#program-review-form",
      review: %{source: "# ticket.ex\ndefmodule Ticket do end", mode: "progress"}
    )
    |> render_submit()

    render_async(view)
    assert has_element?(view, "#program-review-proposal", "P1: Reject blank titles")
    assert has_element?(view, "#program-review-proposal", "ticket.ex:2")
    assert Learning.get_profile(scope).curriculum_reviews == %{}
    view |> element("#save-program-review") |> render_click()
    {:ok, reloaded, _} = live(conn, ~p"/curriculum")
    assert has_element?(reloaded, ".saved-program-review", "Reject blank titles")
    assert Learning.get_profile(scope).curriculum_records == profile.curriculum_records
    Application.put_env(:stack_bridge, :coach, allow_codex: false)

    reloaded
    |> form("#program-review-form",
      review: %{source: "# ticket.ex\ndefmodule Ticket do end", mode: "progress"}
    )
    |> render_submit()

    render_async(reloaded)
    assert has_element?(reloaded, "#program-review-error", "CLI could not")
    assert has_element?(reloaded, ".saved-program-review", "Reject blank titles")
  end

  # The onboarding button starts all bounded stages but never accepts a proposal.
  test "onboarding generates a full reviewable curriculum and cleans its start URL", %{
    conn: conn,
    scope: scope
  } do
    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{
        skills: %{"233" => 3},
        experience: "Built C# APIs.",
        daily_minutes: 45
      })

    {:ok, view, _} = live(conn, ~p"/curriculum?start=true")
    for _ <- 1..5, do: render_async(view)
    assert has_element?(view, "#accept-curriculum")
    refute has_element?(view, "#expand-curriculum")
    assert Learning.get_profile(scope).curricula == %{}
    assert Learning.get_profile(scope).experience == profile.experience
    view |> element("#accept-curriculum") |> render_click()
    assert has_element?(view, "#accepted-curriculum")
    {:ok, reloaded, _} = live(conn, ~p"/curriculum")
    assert has_element?(reloaded, "#accepted-curriculum")
    refute has_element?(reloaded, "#curriculum-loading")
  end

  # Failed auto-generation retains the profile and offers an explicit retry.
  test "onboarding generation failure can retry without losing saved context", %{
    conn: conn,
    scope: scope
  } do
    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{experience: "Personal projects"})

    Application.put_env(:stack_bridge, :curriculum_client, StackBridge.Test.FailureCurriculum)
    {:ok, view, _} = live(conn, ~p"/curriculum?start=true")
    render_async(view)
    assert has_element?(view, "#retry-generation")
    assert Learning.get_profile(scope).experience == profile.experience
    assert Learning.get_profile(scope).curricula == %{}
    Application.put_env(:stack_bridge, :curriculum_client, Fixture)
    view |> element("#retry-generation") |> render_click()
    for _ <- 1..5, do: render_async(view)
    assert has_element?(view, "#accept-curriculum")
    refute has_element?(view, "#curriculum-error")
  end

  test "brief, milestones, lessons, acceptance and notebook survive reload without changing original work",
       %{conn: conn, scope: scope} do
    {:ok, profile} =
      Learning.save_profile(scope, Learning.get_profile(scope), %{
        experience: "C# with xUnit and EF Core"
      })

    {:ok, profile} = Learning.toggle_step(scope, profile, "functional")
    {:ok, _} = Learning.save_study(scope, profile, "elixir", %{"notes" => "Keep this notebook"})
    {:ok, view, _} = live(conn, ~p"/curriculum")
    view |> form("#curriculum-brief", brief: Fixture.attrs()) |> render_submit()
    render_async(view)
    assert has_element?(view, "#curriculum-draft", "Deliver behavior 1")
    refute has_element?(view, "#accept-curriculum")
    assert Learning.get_profile(scope).curricula == %{}

    for _ <- 1..3 do
      view |> element("#expand-curriculum") |> render_click()
      render_async(view)
    end

    assert has_element?(view, "#accept-curriculum")
    assert Learning.get_profile(scope).curricula == %{}
    view |> element("#accept-curriculum") |> render_click()
    assert has_element?(view, "#accepted-curriculum", "Build an Elixir ticket tracker")
    profile = Learning.get_profile(scope)
    [lesson | _] = StackBridge.Learning.Curriculum.lessons(profile.curricula[profile.goal])

    view
    |> form("#lesson-form-#{lesson["key"]}",
      lesson: %{
        notes: "I wrote tagged-result tests",
        evidence: "Success and failure cases pass",
        complete: "true"
      }
    )
    |> render_submit()

    {:ok, reloaded, _} = live(conn, ~p"/curriculum")
    assert has_element?(reloaded, "textarea", "I wrote tagged-result tests")
    assert Learning.get_profile(scope).completed == ["functional"]
    assert Learning.get_profile(scope).study_records["elixir"]["notes"] == "Keep this notebook"
    assert Learning.get_profile(scope).curriculum_records[lesson["key"]]["complete"]
  end

  test "failure and concurrent notebook edits cannot replace saved plans", %{
    conn: conn,
    scope: scope
  } do
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, profile} = Learning.accept_curriculum(scope, profile, Fixture.complete(profile))
    {:ok, view, _} = live(conn, ~p"/curriculum")
    Application.put_env(:stack_bridge, :curriculum_client, StackBridge.Test.FailureCurriculum)
    view |> form("#curriculum-brief", brief: Fixture.attrs()) |> render_submit()
    render_async(view)
    assert has_element?(view, "#curriculum-error")
    assert Learning.get_profile(scope).curricula == profile.curricula

    Application.put_env(:stack_bridge, :curriculum_client, Fixture)
    view |> form("#curriculum-brief", brief: Fixture.attrs()) |> render_submit()
    render_async(view)

    for _ <- 1..3 do
      view |> element("#expand-curriculum") |> render_click()
      render_async(view)
    end

    {:ok, _} =
      Learning.save_study(scope, Learning.get_profile(scope), "elixir", %{
        "notes" => "Saved in another tab"
      })

    view |> element("#accept-curriculum") |> render_click()
    assert has_element?(view, "#curriculum-error", "workspace changed")
    assert Learning.get_profile(scope).curricula == profile.curricula
    assert Learning.get_profile(scope).study_records["elixir"]["notes"] == "Saved in another tab"
  end

  test "failed expansion retains a reviewed outline and can be retried explicitly", %{
    conn: conn,
    scope: scope
  } do
    {:ok, _} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, view, _} = live(conn, ~p"/curriculum")
    view |> form("#curriculum-brief", brief: Fixture.attrs()) |> render_submit()
    render_async(view)
    Application.put_env(:stack_bridge, :curriculum_client, StackBridge.Test.FailureCurriculum)
    view |> element("#expand-curriculum") |> render_click()
    render_async(view)
    assert has_element?(view, "#curriculum-draft", "0 / 3 milestones developed")
    assert has_element?(view, "#curriculum-error")
    assert Learning.get_profile(scope).curricula == %{}
    Application.put_env(:stack_bridge, :curriculum_client, Fixture)
    view |> element("#expand-curriculum") |> render_click()
    render_async(view)
    assert has_element?(view, "#curriculum-draft", "1 / 3 milestones developed")
    refute has_element?(view, "#curriculum-error")
  end

  test "CLI failures leave accepted curricula, both notebooks and reviewed drafts intact", %{
    conn: conn,
    scope: scope
  } do
    original = Application.fetch_env!(:stack_bridge, :coach)
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, original) end)
    {:ok, profile} = Learning.save_profile(scope, Learning.get_profile(scope), %{})
    {:ok, profile} = Learning.toggle_step(scope, profile, "functional")
    {:ok, profile} = Learning.save_study(scope, profile, "elixir", %{"notes" => "Original notes"})
    {:ok, profile} = Learning.accept_curriculum(scope, profile, Fixture.complete(profile))
    [lesson | _] = StackBridge.Learning.Curriculum.lessons(profile.curricula[profile.goal])

    {:ok, before} =
      Learning.save_curriculum_lesson(scope, profile, lesson["key"], %{
        "notes" => "Lesson notes",
        "evidence" => "Saved evidence",
        "complete" => "true"
      })

    {:ok, view, _} = live(conn, ~p"/curriculum")
    view |> form("#curriculum-brief", brief: Fixture.attrs()) |> render_submit()
    render_async(view)
    Application.put_env(:stack_bridge, :curriculum_client, StackBridge.CurriculumGenerator)

    for reason <- [:codex_timeout, :codex_failed, :codex_unavailable, :codex_invalid_output] do
      # Exercise real CLI dispatch and real LiveView failure handling. Native
      # process I/O alone is replaced; persistence and domain rules remain real.
      runner = fn _, _, _, _, _ -> {:error, reason} end

      Application.put_env(:stack_bridge, :coach,
        backend: :codex,
        allow_codex: true,
        codex_executable: "fixture",
        codex_runner: runner
      )

      view |> element("#expand-curriculum") |> render_click()
      render_async(view)
      assert has_element?(view, "#curriculum-error", "Codex CLI")
      assert has_element?(view, "#curriculum-draft", "0 / 3 milestones developed")
      after_failure = Learning.get_profile(scope)
      assert after_failure.curricula == before.curricula
      assert after_failure.curriculum_records == before.curriculum_records
      assert after_failure.study_records == before.study_records
      assert after_failure.completed == before.completed
    end
  end
end
