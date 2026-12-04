defmodule StackBridge.Release do
  @moduledoc """
  Used for executing DB release tasks when run in production without Mix
  installed.
  """
  @app :stack_bridge

  @doc "Run pending database migrations from a release without requiring Mix on the server."
  def migrate do
    load_app()

    for repo <- repos() do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end

  @doc "Roll back the selected repository to an explicitly supplied migration version."
  def rollback(repo, version) do
    load_app()
    {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :down, to: version))
  end

  # Read the repositories configured for this release.
  defp repos do
    Application.fetch_env!(@app, :ecto_repos)
  end

  # Load release configuration and SSL support before migration tasks open a database connection.
  defp load_app do
    # Many platforms require SSL when connecting to the database
    Application.ensure_all_started(:ssl)
    Application.ensure_loaded(@app)
  end
end
