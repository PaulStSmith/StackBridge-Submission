defmodule StackBridge.Accounts.MicrosoftPhoto do
  @moduledoc "One-shot optional Graph photo fetch; bearer tokens remain in memory only."

  @doc "Fetch only the signed-in user's JPEG from a fixed endpoint; failure never blocks sign-in."
  def fetch(token, transport \\ [])

  # Only test transports may be injected; URL, authorization and redirect policy stay fixed.
  def fetch(token, transport) when is_binary(token) do
    case Req.get("https://graph.microsoft.com/v1.0/me/photo/$value",
           auth: {:bearer, token},
           redirect: false,
           retry: false,
           decode_body: false,
           receive_timeout: 8_000,
           into: &collect/2,
           plug: Keyword.get(transport, :plug)
         ) do
      {:ok, %{status: 200, body: <<255, 216, 255, _::binary>> = body}}
      when byte_size(body) <= 300_000 ->
        body

      _ ->
        nil
    end
  rescue
    # Network errors, unsupported accounts and absent pictures leave the previous avatar usable.
    _ -> nil
  end

  # No access token means there is no authenticated photo request to perform.
  def fetch(_, _), do: nil

  # Stop streaming before oversized responses reach storage; nil marks a rejected body.
  defp collect({:data, data}, {request, response}) do
    body = response.body || ""

    if is_binary(body) and byte_size(body) + byte_size(data) <= 300_000 do
      {:cont, {request, %{response | body: body <> data}}}
    else
      {:halt, {request, %{response | body: nil}}}
    end
  end
end
