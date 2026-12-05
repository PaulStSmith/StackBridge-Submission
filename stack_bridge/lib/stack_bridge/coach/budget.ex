defmodule StackBridge.Coach.Budget do
  @moduledoc """
  A shared lifetime reservation gate for paid coaching, independent of learner credits.

  Reserve before I/O with one conditional SQL update. Keep the entire reservation
  after success, timeout, invalid output or process death: provider billing is not
  reliably observable from the response. The $4 operational ceiling leaves $1 of
  the owner's $5 limit untouched. This is conservative accounting, not an Azure
  invoice guarantee; external price changes and other callers remain outside it.
  """
  import Ecto.Query
  alias StackBridge.Repo

  @review_expires ~D[2026-12-11]
  @limit_cents 400
  @maximum_bytes 32_000
  @endpoint "https://ai-stackbridge-byteforge-us.openai.azure.com/openai/v1/chat/completions"
  # Reviewed Global Standard / US Data Zone rates on 2026-12-04. These are deployment names,
  # not arbitrary user-selected model IDs. Operations must pin their Azure model
  # versions and recheck rates before enabling. No Pro, tools or priority tier.
  @reservations %{
    "stackbridge-nano" => 2,
    "stackbridge-basic" => 4,
    "stackbridge-mini" => 8,
    "stackbridge-premium" => 25
  }

  @doc "Returns the non-renewing operational ceiling in integer US cents."
  def limit_cents, do: @limit_cents

  @doc """
  Invokes a transport only after validating and reserving its maximum allowance.

  Loopback inference is exempt only in explicitly permitted local environments.
  Remote requests have a fixed endpoint, no tool calls and at most 600 output
  tokens including reasoning. Never wrap this in a transaction that can roll back
  the reservation after sending a request.
  """
  def run(payload, config, transport) do
    url = Keyword.get(config, :url, "http://localhost:11434/v1/chat/completions")

    if local?(url) and Keyword.get(config, :allow_local, false) do
      transport.(payload, config)
    else
      with {:ok, bounded, cents} <- prepare(payload, config),
           :ok <- StackBridge.Coach.Tokenizer.check(bounded),
           :ok <- reserve(cents) do
        transport.(bounded, config)
      end
    end
  end

  @doc "Returns the shared reserved total; missing accounting is never treated as zero."
  def reserved_cents do
    case Repo.one(from b in "coach_budgets", where: b.id == 1, select: b.reserved_cents) do
      nil -> {:error, :budget_unavailable}
      cents -> {:ok, cents}
    end
  rescue
    _ -> {:error, :budget_unavailable}
  end

  # Permit only literal loopback HTTP endpoints; production never enables this
  # exemption. Do not classify arbitrary remote URLs as free based on model name.
  defp local?(url) do
    uri = URI.parse(url)
    uri.scheme == "http" and uri.host in ["localhost", "127.0.0.1", "::1"]
  end

  # Conservative fixed reservations cover a 32KB JSON body plus 8K framing tokens,
  # 600 output tokens, and more than 2x the reviewed token rates. JSON byte length
  # is an intentionally loose proxy, not an exact tokenizer or invoice estimate.
  # Only our text/schema payload is accepted; images, tools and service tiers fail.
  # :today is a server-side deterministic test seam; runtime config never sets it.
  defp prepare(payload, config) do
    cents = Map.get(@reservations, payload.model)
    allowed = [:model, :temperature, :max_tokens, :response_format, :messages, :reasoning_effort]

    if Keyword.get(config, :remote_enabled, false) == true and
         Keyword.get(config, :url) == @endpoint and
         Keyword.get(config, :price_review) == "2026-12-04" and
         Date.compare(Keyword.get(config, :today, Date.utc_today()), @review_expires) != :gt and
         is_integer(cents) and Map.keys(payload) -- allowed == [] and
         payload.max_tokens == 600 and text_messages?(payload.messages) and
         byte_size(Jason.encode!(payload)) <= @maximum_bytes do
      # Azure's completion limit includes invisible reasoning; explicitly disable
      # reasoning for this compact move task rather than budgeting visible text.
      bounded =
        payload
        |> Map.delete(:max_tokens)
        |> Map.put(:max_completion_tokens, 600)
        |> Map.put(:reasoning_effort, "none")

      # GPT-4.1 has no reasoning-effort parameter. The model/version is pinned in
      # Azure; do not send a field that its API rejects and waste a reservation.
      bounded =
        if payload.model == "stackbridge-basic",
          do: Map.delete(bounded, :reasoning_effort),
          else: bounded

      {:ok, bounded, cents}
    else
      {:error, :budget_unavailable}
    end
  end

  # Fixed text-only roles prevent callers from smuggling image/audio/tool billing
  # through a structurally different request under the same reservation price.
  defp text_messages?(messages) when is_list(messages) do
    Enum.all?(messages, fn message ->
      Map.keys(message) -- [:role, :content] == [] and
        message.role in ["system", "user"] and is_binary(message.content)
    end)
  end

  # Reject any non-list message container without invoking the paid provider.
  defp text_messages?(_), do: false

  # Atomic compare-and-increment prevents concurrent nodes from spending the same
  # remaining cents. The migration seeds this singleton exactly once; a missing
  # row fails closed instead of silently recreating a fresh spending allowance.
  defp reserve(cents) do
    query =
      from b in "coach_budgets",
        where: b.id == 1 and b.reserved_cents >= 0 and b.reserved_cents <= ^(@limit_cents - cents)

    case Repo.update_all(query, inc: [reserved_cents: cents, attempts: 1]) do
      {1, _} -> :ok
      {0, _} -> {:error, :budget_exhausted}
    end
  rescue
    _ -> {:error, :budget_unavailable}
  end
end
