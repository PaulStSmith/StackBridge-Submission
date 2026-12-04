defmodule StackBridge.Test.FailureCoach do
  def propose(_, _), do: {:error, :unavailable}
end
