defmodule StackBridge.Repo.Migrations.AddSocialIdentities do
  use Ecto.Migration

  @doc "Stores stable provider identities without retaining provider access or refresh tokens."
  def change do
    create table(:user_identities) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :provider, :string, null: false
      add :subject, :string, null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:user_identities, [:provider, :subject])
    create unique_index(:user_identities, [:user_id, :provider])
  end
end
