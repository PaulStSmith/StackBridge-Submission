defmodule StackBridge.Coach.BudgetTest do
  use StackBridge.DataCase, async: false
  alias StackBridge.Coach.Budget

  # Reset only within the rolled-back test sandbox, never in application startup.
  setup do
    Repo.update_all("coach_budgets", set: [reserved_cents: 0, attempts: 0])
    :ok
  end

  test "a permitted paid request reserves before transport and never refunds" do
    # Observe durable accounting at the transport boundary, including output caps.
    transport = fn payload, _ ->
      assert {:ok, 2} = Budget.reserved_cents()
      assert payload.max_completion_tokens == 600
      assert payload.reasoning_effort == "none"
      refute Map.has_key?(payload, :max_tokens)
      {:error, :timeout}
    end

    assert {:error, :timeout} = Budget.run(payload(), config(), transport)
    assert {:ok, 2} = Budget.reserved_cents()
    # Simulate an application worker restart with a different process using the
    # same database; allowance must not be initialized from process-local state.
    assert {:ok, 2} = Task.async(fn -> Budget.reserved_cents() end) |> Task.await()
  end

  test "reviewed GPT-4.1 basic requests omit unsupported reasoning and reserve four cents" do
    # Inspect the bounded transport payload without contacting Azure.
    assert {:ok, :sent} =
             Budget.run(%{payload() | model: "stackbridge-basic"}, config(), fn body, _ ->
               refute Map.has_key?(body, :reasoning_effort)
               assert body.max_completion_tokens == 600
               assert {:ok, 4} = Budget.reserved_cents()
               {:ok, :sent}
             end)
  end

  test "concurrent calls share the last available reservation" do
    Repo.update_all("coach_budgets", set: [reserved_cents: 398])
    # Contend on one final slot. The SQL condition must admit exactly one worker.
    results =
      1..12
      |> Task.async_stream(fn _ -> Budget.run(payload(), config(), &success/2) end,
        max_concurrency: 12
      )
      |> Enum.map(fn {:ok, result} -> result end)

    assert Enum.count(results, &(&1 == {:ok, :sent})) == 1
    assert Enum.count(results, &(&1 == {:error, :budget_exhausted})) == 11
    assert {:ok, 400} = Budget.reserved_cents()
  end

  test "missing accounting is not silently recreated" do
    Repo.delete_all("coach_budgets")
    assert {:error, :budget_exhausted} = Budget.run(payload(), config(), &must_not_send/2)
    assert {:error, :budget_unavailable} = Budget.reserved_cents()
  end

  test "disabled, unreviewed and unknown destinations or models cannot spend" do
    for options <- [
          Keyword.put(config(), :remote_enabled, false),
          Keyword.delete(config(), :price_review),
          Keyword.put(config(), :today, ~D[2026-12-12]),
          Keyword.put(config(), :url, "https://other.example/openai/v1/chat/completions"),
          Keyword.put(config(), :url, "http://localhost:11434/v1/chat/completions")
        ] do
      assert {:error, :budget_unavailable} = Budget.run(payload(), options, &must_not_send/2)
    end

    for body <- [
          %{payload() | model: "unpriced-model"},
          %{payload() | max_tokens: 601},
          %{payload() | messages: [%{role: "user", content: String.duplicate("x", 32_001)}]},
          Map.put(payload(), :tools, [%{type: "web_search"}]),
          %{payload() | messages: [%{role: "user", content: [%{type: "image_url"}]}]}
        ] do
      assert {:error, :budget_unavailable} = Budget.run(body, config(), &must_not_send/2)
    end

    assert {:ok, 0} = Budget.reserved_cents()
  end

  test "token overflow is rejected before reserving any spend" do
    body = %{
      payload()
      | messages: [%{role: "user", content: String.duplicate(" testing", 2_000)}]
    }

    assert {:error, :input_too_large} = Budget.run(body, config(), &must_not_send/2)
    assert {:ok, 0} = Budget.reserved_cents()
  end

  test "exception or malformed provider output keeps its reservation" do
    # Simulate a client crash after Azure may have started processing the call.
    assert_raise RuntimeError, "network uncertain", fn ->
      Budget.run(payload(), config(), fn _, _ -> raise "network uncertain" end)
    end

    assert {:ok, 2} = Budget.reserved_cents()
    assert {:ok, %{}} = Budget.run(payload(), config(), fn _, _ -> {:ok, %{}} end)
    assert {:ok, 4} = Budget.reserved_cents()
  end

  test "premium model reservations cannot cross the ceiling" do
    Repo.update_all("coach_budgets", set: [reserved_cents: 376])

    assert {:error, :budget_exhausted} =
             Budget.run(%{payload() | model: "stackbridge-premium"}, config(), &must_not_send/2)

    assert {:ok, :sent} =
             Budget.run(%{payload() | model: "stackbridge-mini"}, config(), &success/2)

    assert {:ok, 384} = Budget.reserved_cents()
  end

  test "explicit local development inference does not consume owner allowance" do
    options = [url: "http://localhost:11434/v1/chat/completions", allow_local: true]
    assert {:ok, :sent} = Budget.run(payload(), options, &success/2)
    assert {:ok, 0} = Budget.reserved_cents()
    assert Budget.limit_cents() == 400
  end

  # Minimal text-only request exercising the same contract as the real coach.
  defp payload do
    %{
      model: "stackbridge-nano",
      max_tokens: 600,
      temperature: 0,
      messages: [%{role: "user", content: "Move testing earlier"}],
      response_format: %{type: "json_schema"}
    }
  end

  # Test-only approved configuration; no real network credentials are involved.
  defp config do
    [
      url: "https://ai-stackbridge-byteforge-us.openai.azure.com/openai/v1/chat/completions",
      remote_enabled: true,
      price_review: "2026-12-04",
      today: ~D[2026-12-04]
    ]
  end

  # Return a transport marker without sending any request to an external service.
  defp success(_, _), do: {:ok, :sent}

  # Fail loudly if an unreserved request ever reaches its provider boundary.
  defp must_not_send(_, _), do: flunk("blocked request reached the transport")
end
