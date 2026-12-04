defmodule StackBridge.Repo.Migrations.SupportMicrosoftProfilePhotos do
  use Ecto.Migration

  @doc "Store a bounded imported Microsoft photo and allow long provider photo URLs."
  def change do
    # SQLite strings already use unbounded TEXT and do not support ALTER COLUMN.
    if repo().__adapter__() == Ecto.Adapters.Postgres do
      alter table(:user_identities) do
        modify :avatar_url, :text, from: :string
      end
    end

    alter table(:user_identities) do
      add :avatar_photo, :binary
    end
  end
end
