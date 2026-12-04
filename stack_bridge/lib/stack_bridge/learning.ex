defmodule StackBridge.Learning do
  @moduledoc "Persistence boundary for the local single-user workspace."
  import Ecto.Changeset
  alias StackBridge.{Repo, Learning.Profile, Learning.Planner}

  def get_profile, do: Repo.get(Profile, 1) || %Profile{id: 1}

  def save_profile(profile, attrs) do
    profile
    |> Profile.changeset(attrs)
    |> put_change(:step_order, [])
    |> persist()
  end

  def toggle_step(profile, id) do
    if Enum.any?(Planner.build(profile).steps, &(&1.id == id)) do
      completed =
        if id in profile.completed,
          do: List.delete(profile.completed, id),
          else: Enum.uniq(profile.completed ++ [id])

      profile |> change(completed: completed) |> persist()
    else
      {:error, :unknown_step}
    end
  end

  def apply_order(profile, ids) do
    if Planner.valid_order?(profile, ids),
      do: profile |> change(step_order: ids) |> persist(),
      else: {:error, :invalid_order}
  end

  defp persist(changeset) do
    result =
      case changeset.data.__meta__.state do
        :built ->
          Repo.insert(changeset)

        :loaded ->
          changeset
          |> optimistic_lock(:lock_version)
          |> Repo.update(stale_error_field: :lock_version)
      end

    result
  end
end
