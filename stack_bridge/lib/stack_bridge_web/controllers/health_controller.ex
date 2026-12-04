defmodule StackBridgeWeb.HealthController do
  @moduledoc "Minimal database readiness endpoint without configuration or user data."
  use StackBridgeWeb, :controller

  @doc "Reports readiness only when the configured database accepts a trivial query."
  def show(conn, _) do
    case Ecto.Adapters.SQL.query(StackBridge.Repo, "SELECT 1", [], timeout: 2_000) do
      {:ok, _} -> send_resp(conn, 204, "")
      _ -> send_resp(conn, 503, "Not ready")
    end
  rescue
    # Avoid exposing database names, connection strings or driver exceptions.
    _ -> send_resp(conn, 503, "Not ready")
  end
end
