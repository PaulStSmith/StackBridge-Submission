defmodule StackBridge.Coach.Tokenizer do
  @moduledoc "Offline o200k_base token counting for reviewed Azure GPT-5.4 deployments."
  alias StackBridge.Coach.Tokenizer.Engine

  @sha "446a9538cb6c348e3516120d7c08b09f57c36495e2acfffe59a5bf8b0cfb1a2d"
  @cache {__MODULE__, :ranks}
  # Official tiktoken o200k_base Unicode pretokenization. Special-token-looking
  # user text stays ordinary text, never interpreted as chat control tokens.
  @pattern ~r/[^\r\n\p{L}\p{N}]?[\p{Lu}\p{Lt}\p{Lm}\p{Lo}\p{M}]*[\p{Ll}\p{Lm}\p{Lo}\p{M}]+(?i:'s|'t|'re|'ve|'m|'ll|'d)?|[^\r\n\p{L}\p{N}]?[\p{Lu}\p{Lt}\p{Lm}\p{Lo}\p{M}]+[\p{Ll}\p{Lm}\p{Lo}\p{M}]*(?i:'s|'t|'re|'ve|'m|'ll|'d)?|\p{N}{1,3}| ?[^\s\p{L}\p{N}]+[\r\n\/]*|\s*[\r\n]+|\s+(?!\S)|\s+/u

  @doc """
  Counts ordinary text with the pinned vocabulary, using a byte upper bound for
  unusually long unbroken chunks to bound the pure-Elixir merge engine's work.
  """
  def count(text) when is_binary(text) do
    ranks = ranks()
    # Preserve regex boundaries when counting each byte-pair-encoded chunk.
    Regex.scan(@pattern, text)
    |> Enum.reduce(0, fn [chunk], total ->
      # A BPE token always contains at least one byte. Counting bytes cannot
      # undercount and avoids quadratic merge work on hostile unbroken input.
      tokens =
        if byte_size(chunk) > 1_024,
          do: byte_size(chunk),
          else: length(Engine.encode(chunk, ranks))

      total + tokens
    end)
  end

  @doc """
  Enforces the server-selected deployment's whole-request input allowance.

  Includes instructions, user context and schema by tokenizing the JSON payload,
  plus 512 tokens for chat framing. This is a conservative admission estimate,
  not the provider's exact billable prompt-token count.
  """
  def check(payload) do
    limit =
      %{
        "stackbridge-basic" => 2_000,
        "stackbridge-nano" => 2_000,
        "stackbridge-mini" => 8_000,
        "stackbridge-premium" => 12_000
      }[
        payload.model
      ]

    tokens = count(Jason.encode!(payload)) + 512
    if is_integer(limit) and tokens <= limit, do: :ok, else: {:error, :input_too_large}
  rescue
    # Missing vocabulary or invalid Unicode must never bypass paid limits.
    _ -> {:error, :budget_unavailable}
  end

  # Cache public vocabulary only. Serialize first load to avoid duplicate maps.
  defp ranks do
    case :persistent_term.get(@cache, nil) do
      nil -> :global.trans({@cache, self()}, &load_ranks/0)
      ranks -> ranks
    end
  end

  # Check again inside the lock and verify the decompressed data before parsing.
  # The release bundles this asset; counting never makes a network request.
  defp load_ranks do
    case :persistent_term.get(@cache, nil) do
      nil ->
        path = Application.app_dir(:stack_bridge, "priv/tokenizer/o200k_base.tiktoken.gz")
        data = path |> File.read!() |> :zlib.gunzip()
        true = Base.encode16(:crypto.hash(:sha256, data), case: :lower) == @sha
        # Rank rows map a base64 byte sequence to its integer merge priority.
        ranks =
          data
          |> String.split("\n", trim: true)
          |> Map.new(fn line ->
            [bytes, rank] = String.split(line, " ", parts: 2)
            {Base.decode64!(bytes), String.to_integer(rank)}
          end)

        true = map_size(ranks) == 199_998
        :persistent_term.put(@cache, ranks)
        ranks

      ranks ->
        ranks
    end
  end
end
