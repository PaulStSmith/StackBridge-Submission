defmodule StackBridge.Accounts.OAuth do
  @moduledoc "Fixed-provider OAuth/OIDC configuration and Assent integration using Req."
  @providers %{
    "google" => {"Google", Assent.Strategy.Google},
    "github" => {"GitHub", Assent.Strategy.Github},
    "microsoft" => {"Microsoft", Assent.Strategy.AzureAD}
  }

  @doc "Lists only configured providers; no secrets are assigned to a rendered page."
  def providers do
    for {id, {name, _}} <- @providers, enabled?(id), do: %{id: id, name: name}
  end

  @doc "Checks the fixed allowlist and presence of both provider credentials."
  def enabled?(provider) do
    config = Application.get_env(:stack_bridge, :oauth_providers, %{}) |> Map.get(provider, [])

    Map.has_key?(@providers, provider) and is_binary(config[:client_id]) and
      config[:client_id] != "" and is_binary(config[:client_secret]) and
      config[:client_secret] != ""
  end

  @doc "Creates an authorization URL with state, PKCE and OIDC nonce where supported."
  def authorize(provider, redirect_uri) do
    with {:ok, strategy, config} <- config(provider, redirect_uri),
         do: strategy.authorize_url(config)
  rescue
    # Provider discovery/network exceptions are recoverable and never logged with credentials.
    _ -> {:error, :provider_unavailable}
  end

  @doc "Request own-profile read permission only for the optional Microsoft photo import."
  def authorize_photo(redirect_uri) do
    with {:ok, strategy, config} <- config("microsoft", redirect_uri) do
      strategy.authorize_url(
        Keyword.put(config, :authorization_params,
          scope: "openid email profile https://graph.microsoft.com/User.Read",
          response_mode: "query"
        )
      )
    end
  rescue
    # Optional import availability must not affect ordinary authentication.
    _ -> {:error, :provider_unavailable}
  end

  @doc "Validates the callback and returns trusted normalized claims, discarding provider tokens."
  def callback(provider, redirect_uri, params, session_params, import_photo? \\ false) do
    with {:ok, strategy, config} <- config(provider, redirect_uri),
         {:ok, response} <-
           strategy.callback(Keyword.put(config, :session_params, session_params), params) do
      claims = Map.merge(Map.get(response, :extra, %{}), response.user)

      claims =
        if provider == "microsoft" and import_photo?,
          do:
            Map.put(
              claims,
              :microsoft_photo,
              StackBridge.Accounts.MicrosoftPhoto.fetch(
                get_in(response, [:token, "access_token"])
              )
            ),
          else: claims

      {:ok, claims}
    end
  rescue
    # A failed token exchange or malformed response cannot establish a session.
    _ -> {:error, :provider_unavailable}
  end

  # Strategy modules and issuer URLs cannot be chosen through request parameters.
  defp config(provider, redirect_uri) do
    if enabled?(provider) do
      {_, strategy} = Map.fetch!(@providers, provider)
      options = Application.fetch_env!(:stack_bridge, :oauth_providers) |> Map.fetch!(provider)

      {:ok, strategy,
       Keyword.merge(options,
         redirect_uri: redirect_uri,
         code_verifier: true,
         nonce: true,
         http_adapter: {Assent.HTTPAdapter.Req, receive_timeout: 15_000, retry: false},
         authorization_params: [
           scope:
             if(provider == "github", do: "read:user user:email", else: "openid email profile"),
           response_mode: "query"
         ]
       )}
    else
      {:error, :disabled_provider}
    end
  end
end
