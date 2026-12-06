defmodule StackBridge.Learning do
  @moduledoc "Ownership-enforcing persistence boundary for each learner workspace."
  import Ecto.Changeset
  alias StackBridge.Accounts.{Scope, User}
  alias StackBridge.{Repo, Learning.Profile, Learning.Planner, Learning.Catalog}

  @doc "Returns only the authenticated learner profile, or an owned unsaved preview."
  # Never fall back to the former shared profile or accept a user ID from a form.
  def get_profile(%Scope{user: %User{id: id}}) when not is_nil(id),
    do: Repo.get_by(Profile, user_id: id) || %Profile{user_id: id}

  # Anonymous callers have no saved workspace; they cannot discover legacy rows.
  def get_profile(_), do: nil

  @doc "Saves a bounded notebook, optionally completing a current step in the same locked write."
  def save_study(scope, profile, id, attrs, complete? \\ false)

  # Match authenticated ownership before validating any proposed study changes.
  def save_study(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        id,
        attrs,
        complete?
      )
      when not is_nil(owner_id) do
    with true <- Catalog.skill(id) != nil,
         {:ok, record} <- StackBridge.Learning.Study.validate(attrs),
         {:ok, completed} <- study_completion(profile, id, complete?) do
      profile
      |> change(study_records: Map.put(profile.study_records, id, record), completed: completed)
      |> persist(scope)
    else
      false -> {:error, :unknown_skill}
      error -> error
    end
  end

  # Deny anonymous and cross-account calls before examining or changing learner data.
  def save_study(_, _, _, _, _), do: {:error, :unauthorized}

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
  def save_profile(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        attrs
      )
      when not is_nil(owner_id) do
    changeset = Profile.changeset(profile, attrs)
    # An explicit submitted starting-point form finishes onboarding. Skill drafts
    # are kept client-session-local until this single validated write succeeds.
    changeset = put_change(changeset, :onboarding_completed, true)

    # Custom requirements belong to the selected goal; completed work is global.
    changeset =
      if get_field(changeset, :goal) != profile.goal do
        changeset
        |> put_change(:added_requirements, [])
        |> put_change(:excluded_requirements, [])
        |> put_change(:coach_tasks, %{})
      else
        changeset
      end

    changeset |> reconcile_order() |> persist(scope)
  end

  # Deny anonymous and cross-account calls before examining or changing learner data.
  def save_profile(_, _, _), do: {:error, :unauthorized}

  @doc "Saves current-goal project evidence with ownership and optimistic concurrency checks."
  def save_milestone(
        %Scope{user: %User{id: owner}} = scope,
        %Profile{user_id: owner} = profile,
        key,
        attrs
      )
      when not is_nil(owner) do
    with {:ok, record} <- StackBridge.Learning.Milestones.validate(profile, key, attrs) do
      profile
      |> change(milestone_records: Map.put(profile.milestone_records, key, record))
      |> persist(scope)
    end
  end

  # Do not allow a forged owner or anonymous caller to attach evidence to another account.
  def save_milestone(_, _, _, _), do: {:error, :unauthorized}

  @doc "Includes a known taxonomy skill in this goal, restoring it if previously skipped."
  def include_requirement(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        id
      )
      when not is_nil(owner_id) do
    if Catalog.skill(id) do
      profile
      |> change(
        added_requirements: Enum.uniq(profile.added_requirements ++ [id]),
        excluded_requirements: List.delete(profile.excluded_requirements, id)
      )
      |> reconcile_order()
      |> persist(scope)
    else
      {:error, :unknown_skill}
    end
  end

  # Deny anonymous and cross-account calls before examining or changing learner data.
  def include_requirement(_, _, _), do: {:error, :unauthorized}

  @doc "Skips a requirement for the current goal without deleting its completion evidence."
  def exclude_requirement(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        id
      )
      when not is_nil(owner_id) do
    if Enum.any?(Catalog.profile_requirements(profile), &(elem(&1, 0) == id)) do
      profile
      |> change(excluded_requirements: Enum.uniq(profile.excluded_requirements ++ [id]))
      |> reconcile_order()
      |> persist(scope)
    else
      {:error, :unknown_skill}
    end
  end

  # Deny anonymous and cross-account calls before examining or changing learner data.
  def exclude_requirement(_, _, _), do: {:error, :unauthorized}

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
  def toggle_step(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        id
      )
      when not is_nil(owner_id) do
    if Enum.any?(Planner.build(profile).steps, &(&1.id == id)) do
      completed =
        if id in profile.completed,
          do: List.delete(profile.completed, id),
          else: Enum.uniq(profile.completed ++ [id])

      profile |> change(completed: completed) |> persist(scope)
    else
      {:error, :unknown_step}
    end
  end

  # Deny anonymous and cross-account calls before examining or changing learner data.
  def toggle_step(_, _, _), do: {:error, :unauthorized}

  @doc "Saves a validated accepted order without altering completion history."
  # Persist an accepted permutation only after rechecking membership and prerequisite constraints.
  def apply_order(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        ids
      )
      when not is_nil(owner_id) do
    if Planner.valid_order?(profile, ids),
      do: profile |> change(step_order: ids) |> persist(scope),
      else: {:error, :invalid_order}
  end

  # Deny anonymous and cross-account calls before examining or changing learner data.
  def apply_order(_, _, _), do: {:error, :unauthorized}

  @doc "Atomically accepts current-revision ordering and bounded exercise proposals."
  def apply_coaching(
        %Scope{user: %User{id: owner_id}} = scope,
        %Profile{user_id: owner_id} = profile,
        %{version: version, step_ids: ids} = proposal
      )
      when not is_nil(owner_id) do
    with true <- version == profile.lock_version,
         true <- Planner.valid_order?(profile, ids),
         {:ok, adaptations} <-
           StackBridge.Learning.Coaching.validate(profile, Map.get(proposal, :adaptations, [])) do
      # Merge accepted tasks by known skill ID; preserve all notebooks, completion
      # history and estimates. One optimistic write closes concurrent edit races.
      tasks = Map.new(adaptations, fn task -> {task["step_id"], Map.delete(task, "step_id")} end)

      profile
      |> change(step_order: proposal.step_ids, coach_tasks: Map.merge(profile.coach_tasks, tasks))
      |> persist(scope)
    else
      _ -> {:error, :invalid_proposal}
    end
  end

  # Deny anonymous or forged ownership before inspecting proposed task changes.
  def apply_coaching(_, _, _), do: {:error, :unauthorized}

  @doc "Accepts a fully reviewed generated curriculum without changing existing learning records."
  def accept_curriculum(
        %Scope{user: %User{id: owner}} = scope,
        %Profile{user_id: owner} = profile,
        draft
      )
      when not is_nil(owner) do
    with {:ok, reviewed} <- StackBridge.Learning.Curriculum.review(profile, draft) do
      curricula = profile.curricula
      previous = curricula[profile.goal]

      # Archive the old lesson text as well as its notes, so evidence never loses
      # its context when a different curriculum is accepted for the same goal.
      curricula =
        if previous && Map.delete(previous, "version") != Map.delete(reviewed, "version") do
          hash = StackBridge.Learning.Curriculum.fingerprint(Map.delete(previous, "version"))

          Map.put(curricula, profile.goal <> ":" <> hash, previous)
        else
          curricula
        end

      profile
      |> change(curricula: Map.put(curricula, profile.goal, reviewed))
      |> persist(scope)
    end
  end

  # Deny cross-account draft acceptance before looking at generated text.
  def accept_curriculum(_, _, _), do: {:error, :unauthorized}

  @doc "Saves generated-lesson notes/evidence independently of existing skill completion and notebooks."
  def save_curriculum_lesson(
        %Scope{user: %User{id: owner}} = scope,
        %Profile{user_id: owner} = profile,
        key,
        attrs
      )
      when not is_nil(owner) do
    curriculum = profile.curricula[profile.goal]

    with true <- curriculum != nil,
         lessons <- StackBridge.Learning.Curriculum.lessons(curriculum),
         lesson when not is_nil(lesson) <- Enum.find(lessons, &(&1["key"] == key)),
         {:ok, record} <- StackBridge.Learning.Study.validate(attrs),
         true <- Map.get(attrs, "complete", "false") in ["true", "false"],
         complete? = attrs["complete"] == "true",
         true <-
           not complete? or
             (String.trim(record["evidence"]) != "" and
                StackBridge.Learning.Curriculum.ready?(profile, curriculum, key)) do
      record = Map.put(record, "complete", complete?)

      profile
      |> change(curriculum_records: Map.put(profile.curriculum_records, key, record))
      |> persist(scope)
    else
      _ -> {:error, :invalid_lesson_record}
    end
  end

  # No anonymous or forged-owner notebook writes.
  def save_curriculum_lesson(_, _, _, _), do: {:error, :unauthorized}

  @doc "Explicitly saves validated CLI feedback without retaining submitted source or changing completion."
  def save_program_review(
        %Scope{user: %User{id: owner}} = scope,
        %Profile{user_id: owner} = profile,
        proposal
      )
      when not is_nil(owner) do
    with {:ok, reviewed} <- StackBridge.Learning.ProgramReview.review(profile, proposal) do
      key = reviewed["curriculum"]
      history = Enum.take([reviewed | Map.get(profile.curriculum_reviews, key, [])], 10)

      profile
      |> change(curriculum_reviews: Map.put(profile.curriculum_reviews, key, history))
      |> persist(scope)
    end
  end

  # Reject cross-account review writes before reading proposal content.
  def save_program_review(_, _, _), do: {:error, :unauthorized}

  # Insert or update only the authenticated row with optimistic locking; unrelated
  # progress maps are deliberately absent from curriculum changesets.
  defp persist(changeset, scope) do
    # Ownership is also part of SQL UPDATE's WHERE clause. A forged struct with
    # another row ID cannot bypass isolation merely by changing its user_id field.
    changeset = %{changeset | filters: Map.put(changeset.filters, :user_id, scope.user.id)}
    changeset = changeset |> foreign_key_constraint(:user_id) |> unique_constraint(:user_id)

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
