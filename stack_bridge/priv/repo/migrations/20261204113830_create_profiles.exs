defmodule StackBridge.Repo.Migrations.CreateProfiles do
  use Ecto.Migration

  @doc "Creates workspaces with independent completion, ordering and optimistic-lock revisions."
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
