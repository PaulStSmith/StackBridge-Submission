defmodule StackBridge.Repo.Migrations.AddCoachBudget do
  use Ecto.Migration

  @doc "Creates and seeds the single lifetime AI allowance without periodic renewal."
  def up do
    create table(:coach_budgets, primary_key: false) do
      add :id, :integer, primary_key: true
      add :reserved_cents, :integer, null: false
      add :attempts, :integer, null: false
    end

    # Portable SQL works on SQLite and PostgreSQL. Seed only during this migration,
    # never at application startup or after an accounting error.
    execute "INSERT INTO coach_budgets (id, reserved_cents, attempts) VALUES (1, 0, 0)"
  end

  @doc "Drops accounting only on an explicit destructive migration rollback."
  def down do
    drop table(:coach_budgets)
  end
end
