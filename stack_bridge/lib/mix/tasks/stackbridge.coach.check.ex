defmodule Mix.Tasks.Stackbridge.Coach.Check do
  use Mix.Task
  @shortdoc "Verify the real coach with synthetic data (requires a running model)"
  @moduledoc """
  Calls the configured real LLM endpoint using a synthetic profile. No profile is
  read from or written to the database. Run with `mix stackbridge.coach.check`.
  The endpoint must return a valid, changed order that preserves completed work.
  """

  @impl Mix.Task
  # Exercise the real configured provider with synthetic data, verify the requested exact positions and completion preservation, and fail Mix on any mismatch.
  def run(args) do
    Mix.Task.run("app.start")
    alias StackBridge.{Coach, Learning.Planner, Learning.Profile}

    profile = %Profile{
      experience: "Synthetic example: experienced C# API developer",
      skills: %{"233" => 2},
      completed: ["functional"]
    }

    before = Planner.build(profile)
    started = System.monotonic_time(:millisecond)

    practice? = "--practice" in args

    request =
      if practice?,
        do:
          "Keep my order. Adapt only ExUnit into two or three small practice steps using my C# validation-testing experience. Give a concrete exercise and observable completion evidence.",
        else:
          "Move ExUnit immediately after Elixir so I test as I learn. Put Phoenix LiveView last. Keep all steps, including completed ones."

    case Coach.propose(profile, request, mode: if(practice?, do: :practice, else: :order)) do
      {:ok, proposal} ->
        after_plan = Planner.build(%{profile | step_order: proposal.step_ids})

        if not practice? and proposal.step_ids == Enum.map(before.steps, & &1.id),
          do: Mix.raise("Coach returned an unchanged order")

        unless after_plan.done_count == before.done_count, do: Mix.raise("Completion changed")

        unless practice? or
                 (List.last(proposal.step_ids) == "phoenix" and
                    Enum.find_index(proposal.step_ids, &(&1 == "exunit")) ==
                      Enum.find_index(proposal.step_ids, &(&1 == "elixir")) + 1),
               do:
                 Mix.raise(
                   "Coach did not follow the requested order: #{Enum.join(proposal.step_ids, ", ")}"
                 )

        if practice? do
          unless proposal.step_ids == Enum.map(before.steps, & &1.id) and
                   Enum.any?(proposal.adaptations, &(&1["step_id"] == "exunit")),
                 do: Mix.raise("Coach did not keep the order and adapt ExUnit")
        end

        Mix.shell().info(
          Jason.encode!(
            %{
              # Report the actual provider model rather than the unused HTTP default.
              model: model_name(),
              elapsed_ms: System.monotonic_time(:millisecond) - started,
              before: Enum.map(before.steps, & &1.id),
              after: proposal.step_ids,
              explanation: proposal.explanation,
              adaptations: proposal.adaptations,
              completed_steps_preserved: after_plan.done_count
            },
            pretty: true
          )
        )

      {:error, reason} ->
        Mix.raise("Real coach check failed: #{reason}")
    end
  end

  # CLI and HTTP maintain separate model settings so switching providers never
  # accidentally sends a local Ollama model identifier to the Codex service.
  defp model_name do
    config = Application.get_env(:stack_bridge, :coach)
    if config[:backend] == :codex, do: config[:codex_model], else: config[:model]
  end
end
