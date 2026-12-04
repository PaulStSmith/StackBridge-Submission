defmodule StackBridge.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  # Start telemetry, SQLite, migration support, discovery, pubsub and the endpoint under the application supervisor.
  def start(_type, _args) do
    children = [
      StackBridgeWeb.Telemetry,
      StackBridge.Repo,
      {Ecto.Migrator,
       repos: Application.fetch_env!(:stack_bridge, :ecto_repos), skip: skip_migrations?()},
      {DNSCluster, query: Application.get_env(:stack_bridge, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: StackBridge.PubSub},
      # Start a worker by calling: StackBridge.Worker.start_link(arg)
      # {StackBridge.Worker, arg},
      # Start to serve requests, typically the last entry
      StackBridgeWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: StackBridge.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  # Forward runtime configuration changes to the endpoint, including settings removed by a release upgrade.
  def config_change(changed, _new, removed) do
    StackBridgeWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  # Run automatic migrations only in releases; development and test setup invoke the explicit Mix migration tasks.
  defp skip_migrations?() do
    # By default, sqlite migrations are run when using a release
    System.get_env("RELEASE_NAME") == nil
  end
end
