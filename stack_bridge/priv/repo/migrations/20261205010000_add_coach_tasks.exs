defmodule StackBridge.Repo.Migrations.AddCoachTasks do
  use Ecto.Migration

  @doc "Stores accepted exercise adaptations separately from notebooks and completion."
  def change do
    alter table(:profiles) do
      add :coach_tasks, :map, null: false, default: %{}
    end
  end
end
