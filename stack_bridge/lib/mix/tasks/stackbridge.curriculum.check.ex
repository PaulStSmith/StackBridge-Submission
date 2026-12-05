defmodule Mix.Tasks.Stackbridge.Curriculum.Check do
  use Mix.Task
  @shortdoc "Verify real staged C#→Elixir generation and rolled-back acceptance"
  @moduledoc """
  Uses a synthetic profile and the configured local model. After generation,
  verifies acceptance and notebooks in a short rolled-back SQL transaction.
  No real learner is read or changed and no account or plan remains afterward.
  """
  alias StackBridge.{Accounts, CurriculumGenerator, Learning, Repo}
  alias StackBridge.Accounts.Scope
  alias StackBridge.Learning.{Curriculum, Profile}

  @impl Mix.Task
  @doc "Generates all stages, reviews them, and verifies a persisted synthetic lesson before rollback."
  def run(_) do
    Mix.Task.run("app.start")
    config = Application.fetch_env!(:stack_bridge, :coach)

    unless config[:backend] == :codex or
             URI.parse(config[:url]).host in ["localhost", "127.0.0.1", "::1"],
           do: Mix.raise("Use a local model for this check")

    started = System.monotonic_time(:millisecond)

    profile = %Profile{
      experience: "Synthetic experienced C# developer using xUnit and EF Core; new to Elixir.",
      skills: %{"233" => 2},
      completed: ["functional"],
      lock_version: 3
    }

    attrs = %{
      "destination" =>
        "Rebuild a small C# support-ticket tracker in Elixir with SQLite and LiveView.",
      "requirements" =>
        "Trim titles; accept 1–120 characters; reject blanks and 121 characters; new tickets start open.\nClosing returns a closed copy and leaves the original unchanged; repeated close returns {:error, :already_closed}.\nList only open tickets; persist closed status after restarting; reject forged status input.",
      "constraints" =>
        "Local-only synthetic project; free English resources; no authentication, email, billing or distributed services."
    }

    {:ok, draft} = Curriculum.brief(profile, attrs)
    draft = stage!("outline", CurriculumGenerator.outline(profile, draft))

    draft =
      Enum.reduce(draft["outline"]["milestones"], draft, fn m, acc ->
        stage!(m["title"], CurriculumGenerator.expand(profile, acc, m["id"]))
      end)

    {:ok, _} = Curriculum.review(profile, draft)
    verify_persistence!(profile, draft)

    Mix.shell().info(
      Jason.encode!(
        %{
          model: if(config[:backend] == :codex, do: config[:codex_model], else: config[:model]),
          backend: config[:backend] || :http,
          codex_model: if(config[:backend] == :codex, do: config[:codex_model]),
          elapsed_ms: System.monotonic_time(:millisecond) - started,
          persistence_verified_and_rolled_back: true,
          curriculum: draft
        },
        pretty: true
      )
    )
  end

  # Emit progress without dumping provider messages, profile secrets or reasoning.
  defp stage!(name, {:ok, draft}) do
    Mix.shell().error("Validated stage: #{name}")
    draft
  end

  # No retry or fabricated fallback hides a failed real inference stage.
  defp stage!(name, {:error, reason}), do: Mix.raise("Stage #{name} failed: #{reason}")

  # Inference occurs before opening this transaction, avoiding a long SQLite lock.
  # The rollback removes even the synthetic account; existing users stay untouched.
  defp verify_persistence!(synthetic, draft) do
    {:error, :verified} =
      Repo.transaction(fn ->
        {:ok, user} =
          Accounts.register_user(%{
            email: "curriculum-check-#{System.unique_integer([:positive])}@example.invalid"
          })

        scope = Scope.for_user(user)

        {:ok, profile} =
          Learning.save_profile(scope, Learning.get_profile(scope), %{
            experience: synthetic.experience,
            skills: synthetic.skills
          })

        {:ok, profile} = Learning.toggle_step(scope, profile, "functional")

        {:ok, profile} =
          Learning.save_study(scope, profile, "elixir", %{
            "notes" => "Synthetic notebook sentinel"
          })

        {:ok, accepted} = Learning.accept_curriculum(scope, profile, draft)

        true =
          accepted.completed == profile.completed and
            accepted.study_records == profile.study_records

        [lesson | _] = Curriculum.lessons(accepted.curricula[profile.goal])

        {:ok, _} =
          Learning.save_curriculum_lesson(scope, accepted, lesson["key"], %{
            "notes" => "Synthetic lesson notes",
            "evidence" => "Synthetic check evidence",
            "complete" => "true"
          })

        reloaded = Learning.get_profile(scope)
        true = reloaded.curriculum_records[lesson["key"]]["complete"]

        true =
          reloaded.study_records == profile.study_records and
            reloaded.completed == profile.completed

        Repo.rollback(:verified)
      end)
  end
end
