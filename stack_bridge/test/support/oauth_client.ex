defmodule StackBridge.Test.OAuthClient do
  @moduledoc "Local OAuth boundary double; tests still enforce state and account/session binding."
  @doc "Returns a deterministic provider redirect and opaque handshake state."
  def authorize(_, _),
    do:
      {:ok,
       %{url: "https://accounts.example.com/authorize", session_params: %{state: "test-state"}}}

  @doc "Rejects missing/wrong state and returns synthetic claims only after matching the saved state."
  def callback(_, _, %{"state" => state}, %{state: state}),
    do:
      {:ok,
       %{"sub" => "callback-subject", "email" => "callback@example.com", "email_verified" => true}}

  # Simulate protocol rejection without network calls or a fabricated production success.
  def callback(_, _, _, _), do: {:error, :invalid_state}
end
