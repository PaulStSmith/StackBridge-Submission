import Config

# Secrets remain server-side; only configured providers are exposed to the UI.
oauth_providers =
  for {id, prefix} <- [{"google", "GOOGLE"}, {"github", "GITHUB"}, {"microsoft", "MICROSOFT"}],
      into: %{} do
    options = [
      client_id: System.get_env(prefix <> "_CLIENT_ID"),
      client_secret: System.get_env(prefix <> "_CLIENT_SECRET")
    ]

    options =
      if id == "microsoft",
        do: Keyword.put(options, :tenant_id, System.get_env("MICROSOFT_TENANT_ID", "common")),
        else: options

    {id, options}
  end

config :stack_bridge, :oauth_providers, oauth_providers

# An explicit demo flag isolates recording data; normal dev/test/prod databases
# remain unchanged. The path is derived from the project, not arbitrary input.
if config_env() == :dev and System.get_env("STACKBRIDGE_DEMO") == "true" do
  config :stack_bridge, StackBridge.Repo,
    database: Path.expand("../../.tools/stack_bridge_demo.db", __DIR__)
end

coach_url = System.get_env("STACKBRIDGE_LLM_URL", "http://localhost:11434/v1/chat/completions")
local_coach? = URI.parse(coach_url).host in ["localhost", "127.0.0.1", "::1"]

config :stack_bridge, :coach,
  # CLI is opt-in and local development only; no web form controls this trust.
  backend: if(System.get_env("STACKBRIDGE_LLM_BACKEND") == "codex", do: :codex, else: :http),
  allow_codex: config_env() in [:dev, :test],
  codex_executable: System.get_env("STACKBRIDGE_CODEX_EXECUTABLE"),
  codex_model: System.get_env("STACKBRIDGE_CODEX_MODEL", "gpt-5.6-sol"),
  codex_timeout_ms: String.to_integer(System.get_env("STACKBRIDGE_CODEX_TIMEOUT_MS", "120000")),
  url: coach_url,
  # Paid inference fails closed until explicitly enabled after quota/rate review.
  # Local model access is never an accounting exemption in a production release.
  allow_local: config_env() in [:dev, :test],
  remote_enabled: System.get_env("STACKBRIDGE_LLM_REMOTE_ENABLED") == "true",
  price_review: System.get_env("STACKBRIDGE_LLM_PRICE_REVIEW"),
  model: System.get_env("STACKBRIDGE_LLM_MODEL", "qwen2.5:7b-instruct"),
  timeout_ms: String.to_integer(System.get_env("STACKBRIDGE_LLM_TIMEOUT_MS", "60000")),
  reasoning_effort:
    System.get_env("STACKBRIDGE_LLM_REASONING_EFFORT", if(local_coach?, do: "none")),
  api_key: System.get_env("STACKBRIDGE_LLM_API_KEY")

# config/runtime.exs is executed for all environments, including
# during releases. It is executed after compilation and before the
# system starts, so it is typically used to load production configuration
# and secrets from environment variables or elsewhere. Do not define
# any compile-time configuration in here, as it won't be applied.
# The block below contains prod specific runtime configuration.

# ## Using releases
#
# If you use `mix release`, you need to explicitly enable the server
# by passing the PHX_SERVER=true when you start it:
#
#     PHX_SERVER=true bin/stack_bridge start
#
# Alternatively, you can use `mix phx.gen.release` to generate a `bin/server`
# script that automatically sets the env var above.
if System.get_env("PHX_SERVER") do
  config :stack_bridge, StackBridgeWeb.Endpoint, server: true
end

config :stack_bridge, StackBridgeWeb.Endpoint,
  http: [port: String.to_integer(System.get_env("PORT", "4000"))]

# IIS advertises its public loopback port while Phoenix listens on a private port.
if config_env() == :dev and System.get_env("STACKBRIDGE_LOCAL_IIS") == "true" do
  config :stack_bridge, StackBridgeWeb.Endpoint,
    url: [host: "localhost", port: 4000, scheme: "http"],
    check_origin: ["http://localhost:4000"],
    watchers: [],
    debug_errors: false
end

if config_env() == :dev do
  # Reload browser tabs when matching files change.
  config :stack_bridge, StackBridgeWeb.Endpoint,
    live_reload: [
      web_console_logger: true,
      patterns: [
        # Static assets, except user uploads
        ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$"E,
        # Router, Controllers, LiveViews and LiveComponents
        ~r"lib/stack_bridge_web/router\.ex$"E,
        ~r"lib/stack_bridge_web/(controllers|live|components)/.*\.(ex|heex)$"E
      ]
    ]
end

if config_env() == :prod do
  # Production uses durable PostgreSQL, not a file in the application's container.
  database_url = System.fetch_env!("DATABASE_URL")
  database_host = URI.parse(database_url).host

  verify_options = [
    verify: :verify_peer,
    cacerts: :public_key.cacerts_get(),
    server_name_indication: String.to_charlist(database_host),
    customize_hostname_check: [match_fun: :public_key.pkix_verify_hostname_match_fun(:https)]
  ]

  config :stack_bridge, StackBridge.Repo,
    url: database_url,
    pool_size: String.to_integer(System.get_env("POOL_SIZE", "10")),
    ssl: if(System.get_env("DATABASE_SSL", "true") == "true", do: verify_options, else: false)

  # Require a verified sender and SMTP credentials. Never fall back to the local
  # development mailbox in a public release. STARTTLS verifies the provider's host.
  smtp_host = System.fetch_env!("SMTP_HOST")
  config :stack_bridge, :mail_from, System.fetch_env!("MAIL_FROM")

  config :stack_bridge, StackBridge.Mailer,
    adapter: Swoosh.Adapters.SMTP,
    relay: smtp_host,
    port: String.to_integer(System.get_env("SMTP_PORT", "587")),
    username: System.fetch_env!("SMTP_USERNAME"),
    password: System.fetch_env!("SMTP_PASSWORD"),
    ssl: false,
    tls: :always,
    auth: :always,
    retries: 0,
    tls_options: [
      verify: :verify_peer,
      # Zoho's verified chain includes intermediates beyond OTP's default depth.
      # Allow that chain while retaining CA trust and hostname verification.
      depth: 5,
      cacerts: :public_key.cacerts_get(),
      server_name_indication: String.to_charlist(smtp_host),
      customize_hostname_check: [match_fun: :public_key.pkix_verify_hostname_match_fun(:https)]
    ]

  config :stack_bridge, StackBridgeWeb.Endpoint,
    url: [host: System.fetch_env!("PHX_HOST"), port: 443, scheme: "https"],
    http: [ip: {0, 0, 0, 0}],
    secret_key_base: System.fetch_env!("SECRET_KEY_BASE")

  config :stack_bridge, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")
end
