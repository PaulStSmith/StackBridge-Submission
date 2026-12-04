defmodule StackBridge.Learning do
  @moduledoc "Persistence boundary for the local single-user workspace."
  import Ecto.Changeset
  alias StackBridge.{Repo, Learning.Profile, Learning.Planner}

  @doc "Returns the saved local profile, or an unsaved profile reserved for workspace ID 1."
  # Load the shared local workspace; an unsaved profile keeps ID 1 for its first insert.
  def get_profile, do: Repo.get(Profile, 1) || %Profile{id: 1}

  @doc "Validates profile edits and rebuilds ordering while retaining completed skill IDs."
  # Validate editable profile fields and reset custom ordering so the changed goal is planned afresh. Completion history is deliberately retained.
  def save_profile(profile, attrs) do
    profile
    |> Profile.changeset(attrs)
    |> put_change(:step_order, [])
    |> persist()
  end

  @doc "Toggles a current step; returns an error for unknown steps or a stale database revision."
  # Toggle completion only for a step in the current gap list; keep off-path completion history intact for future goal changes.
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

  @doc "Saves a validated accepted order without altering completion history."
  # Persist an accepted permutation only after rechecking membership and prerequisite constraints.
  def apply_order(profile, ids) do
    if Planner.valid_order?(profile, ids),
      do: profile |> change(step_order: ids) |> persist(),
      else: {:error, :invalid_order}
  end

  # Insert a new workspace or update it with optimistic locking. Surface stale writes as changeset errors rather than overwriting newer work.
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
