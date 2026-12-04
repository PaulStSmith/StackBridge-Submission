defmodule StackBridge.Learning.Profile do
  use Ecto.Schema
  import Ecto.Changeset
  alias StackBridge.Learning.Catalog

  schema "profiles" do
    field :experience, :string, default: ""
    field :goal, :string, default: "elixir_web"
    field :daily_minutes, :integer, default: 30
    field :skills, :map, default: %{}
    field :completed, {:array, :string}, default: []
    field :step_order, {:array, :string}, default: []
    field :lock_version, :integer, default: 1
    timestamps(type: :utc_datetime)
  end

  def changeset(profile, attrs) do
    profile
    |> cast(attrs, [:experience, :goal, :daily_minutes, :skills])
    |> update_change(:experience, &(&1 || ""))
    |> validate_required([:goal, :daily_minutes])
    |> validate_inclusion(:goal, Catalog.goal_ids())
    |> validate_number(:daily_minutes, greater_than_or_equal_to: 10, less_than_or_equal_to: 240)
    |> validate_length(:experience, max: 2000)
    |> validate_change(:skills, fn :skills, skills ->
      if Enum.all?(skills, fn {id, level} ->
           Catalog.skill(id) != nil and is_integer(level) and level in 0..3
         end), do: [], else: [skills: "must use known skills and levels from 0 to 3"]
    end)
  end
end
