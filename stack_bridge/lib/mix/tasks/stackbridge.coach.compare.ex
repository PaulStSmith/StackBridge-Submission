defmodule Mix.Tasks.Stackbridge.Coach.Compare do
  use Mix.Task
  @shortdoc "Compare local coaches on identical synthetic project requests"
  @moduledoc """
  Runs serial, synthetic comparisons through the real coaching contract, without
  reading or saving learner profiles. Pass local model names as arguments.
  Output is JSON suitable for review; validity is not a teaching-quality grade.
  """

  @impl Mix.Task
  @doc "Runs each supplied local model twice against identical teaching requests."
  def run(models) do
    if models == [], do: Mix.raise("Pass at least one locally installed model name")
    Mix.Task.run("app.start")
    original = Application.fetch_env!(:stack_bridge, :coach)

    unless URI.parse(original[:url]).host in ["localhost", "127.0.0.1", "::1"],
      do: Mix.raise("Comparison requires a local endpoint")

    try do
      results =
        for model <- models, round <- 1..2, {name, mode, request} <- cases() do
          # Retain the exact application prompt, token cap and validation. Changing
          # only the model avoids attributing a prompt improvement to model size.
          Application.put_env(:stack_bridge, :coach, Keyword.put(original, :model, model))
          started = System.monotonic_time(:millisecond)
          result = StackBridge.Coach.propose(profile(), request, mode: mode)

          row = %{
            model: model,
            round: round,
            case: name,
            elapsed_ms: System.monotonic_time(:millisecond) - started,
            result: serialize(result),
            requested_shape_met: requested_shape?(name, result)
          }

          Mix.shell().error("#{model} round #{round} #{name}: #{row.elapsed_ms} ms")
          row
        end

      Mix.shell().info(Jason.encode!(results, pretty: true))
    after
      # A comparison must not change the coach used by subsequent tasks.
      Application.put_env(:stack_bridge, :coach, original)
    end
  end

  # Synthetic experience is intentionally shared across all requests and models.
  defp profile do
    %StackBridge.Learning.Profile{
      experience: "Synthetic experienced C# developer: ASP.NET, xUnit, EF Core. New to Elixir.",
      skills: %{"233" => 2},
      completed: ["functional"]
    }
  end

  # The project contract is already present in Coach's prompt. These requests test
  # teaching, language transfer and observable edge cases rather than ordering.
  defp cases do
    [
      {"titles", :practice,
       "Adapt only Elixir for the ticket tracker. Give exactly three small steps using my C# experience: implement new_ticket/1 with trimmed 1–120 character titles, reject blank and 121-character titles, and ensure new tickets are open. Give observable evidence."},
      {"tests", :practice,
       "Adapt only ExUnit. Give exactly three small steps bridging xUnit to ExUnit for this ticket tracker: test immutable close, repeated close returning already_closed, and listing only open tickets. Give observable evidence. No UI or database work yet."},
      {"persistence", :practice,
       "Adapt only Ecto. I know EF Core but confuse Ecto schemas, changesets and Repo. Give exactly three small steps to persist this ticket tracker, reject forged status changes and prove a closed ticket remains closed after restarting. Explain the C# bridge through concrete actions, not just naming EF Core."}
    ]
  end

  # Preserve validated proposals for human assessment, while recording safe error
  # atoms instead of transport bodies, credentials or model reasoning traces.
  defp serialize({:ok, proposal}), do: %{valid: true, proposal: proposal}
  # Provider and domain failures are results, so later cases still run.
  defp serialize({:error, reason}), do: %{valid: false, error: reason}

  # These checks measure target/count adherence only. A human must still assess
  # semantic coverage and correctness of each exercise and its evidence.
  defp requested_shape?(name, {:ok, %{adaptations: [task]}}) do
    expected = %{"titles" => "elixir", "tests" => "exunit", "persistence" => "ecto"}

    task["step_id"] == expected[name] and
      length(task["practice_steps"]) == 3
  end

  # A failed provider or malformed proposal cannot satisfy the requested shape.
  defp requested_shape?(_, _), do: false
end
