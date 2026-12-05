defmodule StackBridge.Repo.Migrations.AddLearningOnboarding do
  use Ecto.Migration

  @doc "Adds milestone evidence and exempts existing saved profiles from repeated onboarding."
  def up do
    alter table(:profiles) do
      add :onboarding_completed, :boolean, null: false, default: false
      add :milestone_records, :map, null: false, default: %{}
    end

    flush()
    execute "UPDATE profiles SET onboarding_completed = TRUE"
  end

  @doc "Removes only this migration's fields during an explicitly requested rollback."
  def down do
    alter table(:profiles) do
      remove :onboarding_completed
      remove :milestone_records
    end
  end
end
