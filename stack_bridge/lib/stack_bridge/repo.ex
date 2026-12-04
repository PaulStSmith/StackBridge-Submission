defmodule StackBridge.Repo do
  use Ecto.Repo,
    otp_app: :stack_bridge,
    adapter: Application.compile_env(:stack_bridge, :ecto_adapter, Ecto.Adapters.SQLite3)
end
