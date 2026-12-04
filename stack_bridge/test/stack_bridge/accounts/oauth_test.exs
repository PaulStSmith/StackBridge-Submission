defmodule StackBridge.Accounts.OAuthTest do
  use ExUnit.Case
  alias StackBridge.Accounts.OAuth

  setup do
    original = Application.get_env(:stack_bridge, :oauth_providers, %{})
    # Static discovery metadata keeps protocol tests deterministic and entirely local.
    discovery = %{
      "authorization_endpoint" => "https://identity.example.com/authorize",
      "token_endpoint" => "https://identity.example.com/token"
    }

    config =
      for provider <- ~w(google github microsoft),
          into: %{},
          do:
            {provider,
             [
               client_id: "synthetic-client",
               client_secret: "synthetic-secret",
               openid_configuration: discovery
             ]}

    Application.put_env(:stack_bridge, :oauth_providers, config)
    on_exit(fn -> Application.put_env(:stack_bridge, :oauth_providers, original) end)
    :ok
  end

  test "all three strategies create state and PKCE; OIDC strategies include a nonce" do
    assert Enum.sort(Enum.map(OAuth.providers(), & &1.id)) == ~w(github google microsoft)

    for provider <- ~w(google github microsoft) do
      assert {:ok, %{url: url, session_params: session}} =
               OAuth.authorize(provider, "http://localhost/auth/callback")

      assert session.state != "" and session.code_verifier != ""
      assert URI.decode_query(URI.parse(url).query)["code_challenge_method"] == "S256"
      if provider != "github", do: assert(session.nonce != "")

      assert {:error, _} =
               OAuth.callback(
                 provider,
                 "http://localhost/auth/callback",
                 %{"state" => "wrong", "code" => "synthetic-code"},
                 session
               )
    end

    assert {:error, :disabled_provider} =
             OAuth.authorize("invented", "http://localhost/auth/callback")

    refute inspect(OAuth.providers()) =~ "synthetic-secret"
  end
end
