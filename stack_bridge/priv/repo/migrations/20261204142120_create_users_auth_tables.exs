defmodule StackBridge.Repo.Migrations.CreateUsersAuthTables do
  use Ecto.Migration

  @doc "Creates users and revocable login/session tokens on SQLite or PostgreSQL."
  def change do
    create table(:users) do
      # Normalize email before persistence rather than depending on adapter-specific collation.
      add :email, :string, null: false
      add :hashed_password, :string
      add :confirmed_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])

    create table(:users_tokens) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      # PostgreSQL bytea has no size modifier; token generation/verification owns length.
      add :token, :binary, null: false
      add :context, :string, null: false
      add :sent_to, :string
      add :authenticated_at, :utc_datetime

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:users_tokens, [:user_id])
    create unique_index(:users_tokens, [:context, :token])
  end
end
