defmodule StackBridge.Test.FailureCoach do
  # Return the provider-failure result used to verify that progress tracking stays usable.
  @doc "Returns a deterministic provider failure without network access."
  def propose(_profile, _request, _options \\ []), do: {:error, :unavailable}
end
