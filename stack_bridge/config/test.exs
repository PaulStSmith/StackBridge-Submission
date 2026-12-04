import Config

config :stack_bridge, StackBridge.Mailer, adapter: Swoosh.Adapters.Test
config :stack_bridge, :mail_from, "test@example.com"

# Only in tests, remove the complexity from the password hashing algorithm
config :pbkdf2_elixir, :rounds, 1

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
if System.get_env("STACKBRIDGE_TEST_POSTGRES") == "true" do
  config :stack_bridge, StackBridge.Repo,
    url: System.fetch_env!("DATABASE_URL"),
    pool: Ecto.Adapters.SQL.Sandbox,
    pool_size: 10
else
  config :stack_bridge, StackBridge.Repo,
    database: Path.expand("../stack_bridge_test.db", __DIR__),
    pool_size: 1,
    pool: Ecto.Adapters.SQL.Sandbox
end

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :stack_bridge, StackBridgeWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "xpy/itXoTF1A+QYEpITcHCJmgN1gkzj92QEUZkL6Bd1LvUTDc8GD1Dova+8BtLi/",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true
