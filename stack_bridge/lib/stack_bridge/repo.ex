defmodule StackBridge.Repo do
  use Ecto.Repo,
    otp_app: :stack_bridge,
    adapter: Ecto.Adapters.SQLite3
end
