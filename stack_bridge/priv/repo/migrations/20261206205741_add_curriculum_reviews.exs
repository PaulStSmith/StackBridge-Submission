defmodule StackBridge.Repo.Migrations.AddCurriculumReviews do
  use Ecto.Migration

  @doc "Retains reviewed CLI feedback independently of code, progress and archived curricula."
  def change do
    alter table(:profiles) do
      add :curriculum_reviews, :map, null: false, default: %{}
    end
  end
end
