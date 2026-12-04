defmodule StackBridge.Mailer do
  @moduledoc "Delivers account messages through the environment-configured Swoosh adapter."
  use Swoosh.Mailer, otp_app: :stack_bridge
end
