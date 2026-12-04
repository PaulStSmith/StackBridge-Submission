defmodule StackBridge.Repo.Migrations.AddStudyRecords do
  use Ecto.Migration

  @doc "Adds notebooks without changing existing path or completion data."
  def change do
    alter table(:profiles) do
      add :study_records, :map, null: false, default: %{}
    end
  end
end
