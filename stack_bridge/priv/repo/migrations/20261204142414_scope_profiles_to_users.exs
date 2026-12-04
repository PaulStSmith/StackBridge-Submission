defmodule StackBridge.Repo.Migrations.ScopeProfilesToUsers do
  use Ecto.Migration

  @doc "Adds account ownership while retaining legacy shared rows as inaccessible unowned data."
  def change do
    alter table(:profiles) do
      add :user_id, references(:users, on_delete: :delete_all)
    end

    # NULL is deliberate for old data. Never give it to the first registered user.
    create unique_index(:profiles, [:user_id])
  end
end
