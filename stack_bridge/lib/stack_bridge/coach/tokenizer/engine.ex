# Adapted from tiktokenex 0.1.0, MIT; see priv/tokenizer/ENGINE-LICENSE.txt.
defmodule StackBridge.Coach.Tokenizer.Engine do
  @moduledoc """
  Core Byte-Pair Encoding merge algorithm.

  Given a sequence of bytes and a rank map, repeatedly merges the
  lowest-ranked adjacent pair until no more merges are possible.
  """

  @doc """
  Encodes a binary chunk into a list of token rank integers using BPE.

  The input should be a pre-tokenized chunk (output of `Pretokenizer.split/2`).
  Returns a list of integer token IDs (ranks).
  """
  @spec encode(binary(), %{binary() => non_neg_integer()}) :: [non_neg_integer()]
  def encode(chunk, ranks) when is_binary(chunk) and byte_size(chunk) > 0 do
    # Check if the whole chunk is a single token
    case Map.get(ranks, chunk) do
      nil ->
        # Start with individual bytes as pieces
        pieces = for <<byte <- chunk>>, do: <<byte>>
        merge_loop(pieces, ranks)

      rank ->
        [rank]
    end
  end

  # Return no tokens for an empty pretokenized chunk.
  def encode(<<>>, _ranks), do: []

  # Finish or continue merging the lowest-ranked adjacent byte pair.
  defp merge_loop([], _ranks), do: []
  # Finish or continue merging the lowest-ranked adjacent byte pair.
  defp merge_loop([piece], ranks), do: [Map.fetch!(ranks, piece)]

  # Finish or continue merging the lowest-ranked adjacent byte pair.
  defp merge_loop(pieces, ranks) do
    # Find the pair with the lowest rank
    case find_min_pair(pieces, ranks) do
      nil ->
        # No more mergeable pairs; return ranks for remaining pieces
        Enum.map(pieces, fn piece -> Map.fetch!(ranks, piece) end)

      {min_index, _min_rank} ->
        # Merge the pair at min_index and min_index+1
        pieces = merge_at(pieces, min_index)
        merge_loop(pieces, ranks)
    end
  end

  # Scan adjacent pieces and retain the earliest minimum-rank merge.
  defp find_min_pair(pieces, ranks) do
    find_min_pair(pieces, ranks, 0, nil)
  end

  # Scan adjacent pieces and retain the earliest minimum-rank merge.
  defp find_min_pair([_], _ranks, _index, acc), do: acc
  # Scan adjacent pieces and retain the earliest minimum-rank merge.
  defp find_min_pair([], _ranks, _index, acc), do: acc

  # Scan adjacent pieces and retain the earliest minimum-rank merge.
  defp find_min_pair([a, b | rest], ranks, index, acc) do
    acc =
      case Map.get(ranks, a <> b) do
        nil -> acc
        rank -> pick_lower(acc, index, rank)
      end

    find_min_pair([b | rest], ranks, index + 1, acc)
  end

  # Keep the earliest candidate unless this pair has strictly lower rank.
  defp pick_lower(nil, index, rank), do: {index, rank}

  # Keep the earliest candidate unless this pair has strictly lower rank.
  defp pick_lower({_idx, current_min}, index, rank) when rank < current_min,
    do: {index, rank}

  # Keep the earliest candidate unless this pair has strictly lower rank.
  defp pick_lower(acc, _index, _rank), do: acc

  # Replace exactly the selected adjacent pair without changing other pieces.
  defp merge_at(pieces, index) do
    {before, [a, b | rest]} = Enum.split(pieces, index)
    before ++ [a <> b | rest]
  end
end
