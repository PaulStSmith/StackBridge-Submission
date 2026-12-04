defmodule StackBridge.Test.FailureCoach do
  # Return the provider-failure result used to verify that progress tracking stays usable.
  def propose(_, _), do: {:error, :unavailable}
end
