defmodule StackBridge.Repo.Migrations.AddCurricula do
  use Ecto.Migration

  @doc "Adds independent generated plans and retained lesson evidence without rewriting existing work."
  def change do
    alter table(:profiles) do
      add :curricula, :map, null: false, default: %{}
      add :curriculum_records, :map, null: false, default: %{}
    end
  end
end
