defmodule StackBridge.Learning.Study do
  @moduledoc "Pure validation of self-reported activity and local skill notebooks."
  @defaults %{"read" => false, "practiced" => false, "notes" => "", "evidence" => ""}
  @doc "Reads a notebook with defaults for profiles created before guided learning."
  def get(profile, id), do: Map.merge(@defaults, Map.get(profile.study_records, id, %{}))

  @doc "Normalizes known fields and rejects malformed or oversized records atomically."
  def validate(attrs) when is_map(attrs) do
    record = %{
      "read" => Map.get(attrs, "read", false),
      "practiced" => Map.get(attrs, "practiced", false),
      "notes" => Map.get(attrs, "notes", ""),
      "evidence" => Map.get(attrs, "evidence", "")
    }

    if Enum.all?([record["read"], record["practiced"]], &(&1 in [true, false, "true", "false"])) and
         is_binary(record["notes"]) and is_binary(record["evidence"]) and
         String.length(record["notes"]) <= 10_000 and String.length(record["evidence"]) <= 2_000 do
      {:ok,
       record
       |> Map.update!("read", &(&1 in [true, "true"]))
       |> Map.update!("practiced", &(&1 in [true, "true"]))}
    else
      {:error, :invalid_study_record}
    end
  end

  # Invalid payloads cannot erase existing notes.
  def validate(_), do: {:error, :invalid_study_record}
end
