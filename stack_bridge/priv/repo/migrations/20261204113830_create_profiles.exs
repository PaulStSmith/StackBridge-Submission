defmodule StackBridge.Repo.Migrations.CreateProfiles do
  use Ecto.Migration

  # Create the local workspace table, preserving independent completion and ordering state with a revision field for optimistic locking.
  def change do
    create table(:profiles) do
      add :experience, :text, null: false, default: ""
      add :goal, :string, null: false
      add :daily_minutes, :integer, null: false
      add :skills, :map, null: false, default: %{}
      add :completed, {:array, :string}, null: false, default: []
      add :step_order, {:array, :string}, null: false, default: []
      add :lock_version, :integer, null: false, default: 1
      timestamps(type: :utc_datetime)
    end
  end
end
