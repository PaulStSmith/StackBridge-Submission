defmodule StackBridge.Repo.Migrations.AddRequirementCustomization do
  use Ecto.Migration

  @doc "Adds goal-scoped requirement choices while preserving existing profile data."
  def change do
    # Keep requirement choices separate from proficiency and completion evidence.
    alter table(:profiles) do
      add :added_requirements, {:array, :string}, null: false, default: []
      add :excluded_requirements, {:array, :string}, null: false, default: []
    end
  end
end
