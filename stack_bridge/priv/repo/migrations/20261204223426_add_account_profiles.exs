defmodule StackBridge.Repo.Migrations.AddAccountProfiles do
  use Ecto.Migration

  @doc "Add optional profile details and bounded avatar storage without changing account identity."
  def change do
    alter table(:users) do
      add :name, :string
      add :avatar_source, :string, default: "initials", null: false
      add :avatar_png, :binary
    end

    alter table(:user_identities) do
      add :avatar_url, :string
    end
  end
end
