defmodule StackBridge.DataCase do
  @moduledoc """
  This module defines the setup for tests requiring
  access to the application's data layer.

  You may define functions here to be used as helpers in
  your tests.

  Finally, if the test case interacts with the database,
  we enable the SQL sandbox, so changes done to the database
  are reverted at the end of every test. If you are using
  PostgreSQL, you can even run database tests asynchronously
  by setting `use StackBridge.DataCase, async: true`, although
  this option is not recommended for other databases.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      alias StackBridge.Repo

      import Ecto
      import Ecto.Changeset
      import Ecto.Query
      import StackBridge.DataCase
    end
  end

  setup tags do
    StackBridge.DataCase.setup_sandbox(tags)
    :ok
  end

  @doc """
  Sets up the sandbox based on the test tags.
  """
  # Give each database test a sandbox owner and register cleanup; synchronous tests share access with their spawned LiveViews.
  def setup_sandbox(tags) do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(StackBridge.Repo, shared: not tags[:async])
    # Release this test's sandbox owner after all assertions, including failures.
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)
  end

  @doc """
  A helper that transforms changeset errors into a map of messages.

      assert {:error, changeset} = Accounts.create_user(%{password: "short"})
      assert "password is too short" in errors_on(changeset).password
      assert %{password: ["password is too short"]} = errors_on(changeset)

  """
  # Turn changeset errors into assertion-friendly messages by expanding their interpolation placeholders.
  def errors_on(changeset) do
    # Expand each field error while retaining the field-to-message structure used in assertions.
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      # Resolve placeholder names from existing atoms only; do not create atoms from message text.
      Regex.replace(~r"%{(\w+)}", message, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
