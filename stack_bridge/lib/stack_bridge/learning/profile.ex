defmodule StackBridge.Learning.Profile do
  @moduledoc "Persisted local learning profile; progress and accepted ordering are managed separately from form edits."
  use Ecto.Schema
  import Ecto.Changeset
  alias StackBridge.Learning.Catalog

  schema "profiles" do
    belongs_to :user, StackBridge.Accounts.User
    field :experience, :string, default: ""
    field :goal, :string, default: "elixir_web"
    field :daily_minutes, :integer, default: 30
    field :skills, :map, default: %{}
    # Account-scoped skills survive goal changes. Only explicit onboarding/profile
    # submission sets completion; the browser cannot cast progress or evidence maps.
    field :onboarding_completed, :boolean, default: false
    field :milestone_records, :map, default: %{}
    field :completed, {:array, :string}, default: []
    field :step_order, {:array, :string}, default: []
    field :added_requirements, {:array, :string}, default: []
    field :excluded_requirements, {:array, :string}, default: []
    field :lock_version, :integer, default: 1
    field :study_records, :map, default: %{}
    # Only the accepted-coaching boundary writes this map; profile forms cannot.
    field :coach_tasks, :map, default: %{}
    # Only explicit curriculum acceptance and lesson evidence writes populate
    # these maps. Existing skill completion and notebooks have independent IDs.
    field :curricula, :map, default: %{}
    field :curriculum_records, :map, default: %{}
    # Reviewed static feedback is stored separately; submitted source code is ephemeral.
    field :curriculum_reviews, :map, default: %{}
    timestamps(type: :utc_datetime)
  end

  @doc "Casts editable profile data and validates supported goals, known skill levels and bounded input."
  # Validate user-editable profile fields. Completion, ordering, ownership and lock version are controlled by the persistence boundary, not cast from forms.
  def changeset(profile, attrs) do
    profile
    |> cast(attrs, [:experience, :goal, :daily_minutes, :skills])
    # Ecto casts blank strings to nil; experience is optional but the column is not nullable.
    |> update_change(:experience, &(&1 || ""))
    |> validate_required([:goal, :daily_minutes])
    |> validate_inclusion(:goal, Catalog.goal_ids())
    |> validate_number(:daily_minutes, greater_than_or_equal_to: 10, less_than_or_equal_to: 240)
    |> validate_length(:experience, max: 2000)
    # Validate the entire skills map, including its value types; a JSON object alone is not proof of valid skill data.
    |> validate_change(:skills, fn :skills, skills ->
      # Each entry must reference a known catalog ID and an integer level within the supported scale.
      if Enum.all?(skills, fn {id, level} ->
           Catalog.skill(id) != nil and is_integer(level) and level in 0..3
         end), do: [], else: [skills: "must use known skills and levels from 0 to 3"]
    end)
  end
end
