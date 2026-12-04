defmodule StackBridge.Learning do
  @moduledoc "Persistence boundary for the local single-user workspace."
  import Ecto.Changeset
  alias StackBridge.{Repo, Learning.Profile, Learning.Planner, Learning.Catalog}

  @doc "Returns the saved local profile, or an unsaved profile reserved for workspace ID 1."
  # Load the shared local workspace; an unsaved profile keeps ID 1 for its first insert.
  def get_profile, do: Repo.get(Profile, 1) || %Profile{id: 1}

  @doc "Saves a bounded notebook, optionally completing a current step in the same locked write."
  def save_study(profile, id, attrs, complete? \\ false) do
    with true <- Catalog.skill(id) != nil,
         {:ok, record} <- StackBridge.Learning.Study.validate(attrs),
         {:ok, completed} <- study_completion(profile, id, complete?) do
      profile
      |> change(study_records: Map.put(profile.study_records, id, record), completed: completed)
      |> persist()
    else
      false -> {:error, :unknown_skill}
      error -> error
    end
  end

  # Saving notes alone never changes the learner's mastery assertion.
  defp study_completion(profile, _, false), do: {:ok, profile.completed}

  # Complete only a current gap and remain idempotent on repeated submissions.
  # Validation happens before the one database write, preventing partial notebook saves.
  defp study_completion(profile, id, true) do
    if Enum.any?(Planner.build(profile).steps, &(&1.id == id)),
      do: {:ok, Enum.uniq(profile.completed ++ [id])},
      else: {:error, :unknown_step}
  end

  @doc "Validates profile edits and rebuilds ordering while retaining completed skill IDs."
  # Validate editable profile fields and reset custom ordering so the changed goal is planned afresh. Completion history is deliberately retained.
  def save_profile(profile, attrs) do
    changeset = Profile.changeset(profile, attrs)

    # Custom requirements belong to the selected goal; completed work is global.
    changeset =
      if get_field(changeset, :goal) != profile.goal do
        changeset |> put_change(:added_requirements, []) |> put_change(:excluded_requirements, [])
      else
        changeset
      end

    changeset |> reconcile_order() |> persist()
  end

  @doc "Includes a known taxonomy skill in this goal, restoring it if previously skipped."
  def include_requirement(profile, id) do
    if Catalog.skill(id) do
      profile
      |> change(
        added_requirements: Enum.uniq(profile.added_requirements ++ [id]),
        excluded_requirements: List.delete(profile.excluded_requirements, id)
      )
      |> reconcile_order()
      |> persist()
    else
      {:error, :unknown_skill}
    end
  end

  @doc "Skips a requirement for the current goal without deleting its completion evidence."
  def exclude_requirement(profile, id) do
    if Enum.any?(Catalog.profile_requirements(profile), &(elem(&1, 0) == id)) do
      profile
      |> change(excluded_requirements: Enum.uniq(profile.excluded_requirements ++ [id]))
      |> reconcile_order()
      |> persist()
    else
      {:error, :unknown_skill}
    end
  end

  # Retain surviving accepted positions and append newly relevant steps. If the
  # merged order violates prerequisites, fall back to the curated dependency order.
  # Invalid form input must reach the normal changeset error UI, not the planner.
  defp reconcile_order(%{valid?: false} = changeset), do: changeset

  # Compute against a valid provisional profile; persistence still checks its revision.
  defp reconcile_order(changeset) do
    provisional = apply_changes(changeset)
    order = Enum.map(Planner.build(provisional).steps, & &1.id)

    if provisional.step_order != [] and Planner.valid_order?(provisional, order),
      do: put_change(changeset, :step_order, order),
      else: put_change(changeset, :step_order, [])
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
