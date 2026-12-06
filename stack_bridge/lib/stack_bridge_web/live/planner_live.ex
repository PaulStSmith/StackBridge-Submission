defmodule StackBridgeWeb.PlannerLive do
  use StackBridgeWeb, :live_view
  alias StackBridge.Learning
  alias StackBridge.Learning.{Catalog, Planner, Profile}

  @impl true
  # Load persisted workspace state and initialize forms, transient coach state and streamed collections for the initial render and reconnect.
  def mount(_, _, socket) do
    profile = Learning.get_profile(socket.assigns.current_scope)

    {:ok,
     socket
     |> assign(
       page_title: "Your next chapter",
       goals: Catalog.goals(),
       skills: Enum.sort_by(Catalog.skills(), & &1["name"]),
       skill_form: to_form(%{"skill_id" => "91", "level" => "2"}, as: :skill),
       requirement_form: to_form(%{"skill_id" => "13"}, as: :requirement),
       coach_form: to_form(%{"request" => "", "mode" => "practice"}, as: :coach),
       proposal: nil,
       customizing?: false,
       coaching: false,
       coach_error: nil
     )
     |> refresh(profile)
     |> require_starting_point(profile)}
  end

  # New email/social accounts share onboarding; saved legacy profiles are migrated
  # as complete so returning learners are never forced to enter their skills again.
  defp require_starting_point(socket, %{onboarding_completed: true}), do: socket

  # Redirect before exposing a speculative path for an unconfirmed starting point.
  defp require_starting_point(socket, _), do: redirect(socket, to: ~p"/onboarding")

  # Evidence is a learner assertion, never model-graded. The domain checks required
  # skills, ownership and revision again before committing this goal-keyed record.
  def handle_event("save_milestone", %{"key" => key, "milestone" => attrs}, socket) do
    case Learning.save_milestone(socket.assigns.current_scope, socket.assigns.profile, key, attrs) do
      {:ok, profile} ->
        {:noreply, refresh(socket, profile) |> put_flash(:info, "Project evidence saved.")}

      {:error, _} ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Save up to 2,000 characters. To confirm a milestone, finish its skills and add evidence. If your path changed elsewhere, reload before retrying."
         )}
    end
  end

  @impl true
  # Save the profile form through the shared validation and stale-write handling path.
  def handle_event("save_profile", %{"profile" => attrs}, socket) do
    save(socket, attrs)
  end

  # Preview project objectives and availability without changing the saved path until submission.
  def handle_event("profile_change", %{"profile" => attrs}, socket) do
    {:noreply, assign(socket, form: to_form(Profile.changeset(socket.assigns.profile, attrs)))}
  end

  # Keep the native disclosure open across live updates while editing requirements.
  def handle_event("toggle_customization", _, socket) do
    {:noreply, assign(socket, customizing?: not socket.assigns.customizing?)}
  end

  # Parse a selected proficiency without creating atoms from user input; let domain validation reject unknown skill IDs.
  def handle_event("add_skill", %{"skill" => %{"skill_id" => id, "level" => level}}, socket) do
    case Integer.parse(level) do
      {number, ""} when number in 1..3 ->
        save(socket, %{skills: Map.put(socket.assigns.profile.skills, id, number)})

      _ ->
        {:noreply, put_flash(socket, :error, "Choose a proficiency from 1 to 3.")}
    end
  end

  # Remove one declared proficiency and rebuild the path without deleting completion evidence.
  def handle_event("remove_skill", %{"id" => id}, socket) do
    save(socket, %{skills: Map.delete(socket.assigns.profile.skills, id)})
  end

  # Add or restore a requirement without declaring proficiency in that skill.
  def handle_event("include_requirement", %{"requirement" => %{"skill_id" => id}}, socket) do
    update_requirement(
      socket,
      Learning.include_requirement(socket.assigns.current_scope, socket.assigns.profile, id)
    )
  end

  # Deliberate skips are goal-scoped; completion history survives removal/restoration.
  def handle_event("exclude_requirement", %{"id" => id}, socket) do
    update_requirement(
      socket,
      Learning.exclude_requirement(socket.assigns.current_scope, socket.assigns.profile, id)
    )
  end

  # Reuse the same include boundary when restoring a skipped card from its chip.
  def handle_event("restore_requirement", %{"id" => id}, socket) do
    update_requirement(
      socket,
      Learning.include_requirement(socket.assigns.current_scope, socket.assigns.profile, id)
    )
  end

  # Toggle a known step and refresh the UI, recovering from stale data instead of silently dropping newer edits.
  def handle_event("complete", %{"id" => id}, socket) do
    case Learning.toggle_step(socket.assigns.current_scope, socket.assigns.profile, id) do
      {:ok, profile} -> {:noreply, refresh(socket, profile)}
      _ -> {:noreply, recover(socket)}
    end
  end

  # Start one asynchronous coach request for a saved profile. Capture only the profile and request, not the entire LiveView socket.
  def handle_event("ask_coach", %{"coach" => %{"request" => request} = attrs}, socket) do
    profile = socket.assigns.profile
    coach = Application.get_env(:stack_bridge, :coach_client, StackBridge.Coach)

    mode =
      case Map.get(attrs, "mode", "practice") do
        "practice" -> :practice
        "order" -> :order
        _ -> :invalid
      end

    if mode != :invalid and profile.__meta__.state == :loaded and not socket.assigns.coaching do
      {:noreply,
       socket
       |> assign(
         coaching: true,
         proposal: nil,
         coach_error: nil,
         coach_form: to_form(%{"request" => request, "mode" => Atom.to_string(mode)}, as: :coach)
       )
       # The worker performs inference only; the result handler decides whether the captured revision is still current.
       |> start_async(:coach, fn -> coach.propose(profile, request, mode: mode) end)}
    else
      {:noreply, put_flash(socket, :info, "Save your profile before asking the coach.")}
    end
  end

  # Reload the persisted profile before accepting: the proposal's lock version must still match, and the database update is locked again.
  def handle_event("accept_proposal", _, socket) do
    proposal = socket.assigns.proposal
    profile = Learning.get_profile(socket.assigns.current_scope)

    # This catches edits made in another tab, not just changes known by this socket.
    # The subsequent optimistic database lock also closes the read-to-write race.
    if proposal && proposal.version == profile.lock_version do
      case Learning.apply_coaching(socket.assigns.current_scope, profile, proposal) do
        {:ok, profile} ->
          {:noreply,
           socket
           |> refresh(profile)
           |> put_flash(:info, "Coaching changes saved. Your completed work is preserved.")}

        _ ->
          {:noreply, recover(socket)}
      end
    else
      {:noreply,
       socket
       |> refresh(profile)
       |> put_flash(:error, "Your path changed. Ask the coach for a fresh proposal.")}
    end
  end

  # Discard the transient preview without writing to the database.
  def handle_event("dismiss_proposal", _, socket), do: {:noreply, assign(socket, proposal: nil)}

  @impl true
  # Display a successful preview only if the local profile has not changed while inference ran; persistence is checked again on acceptance.
  def handle_async(:coach, {:ok, {:ok, proposal}}, socket) do
    if proposal.version == socket.assigns.profile.lock_version do
      {:noreply, assign(socket, coaching: false, proposal: proposal)}
    else
      {:noreply,
       assign(socket,
         coaching: false,
         proposal: nil,
         coach_error: "Your path changed while the coach was thinking. Please try again."
       )}
    end
  end

  # Reject oversized prompts before reserving spend; never silently truncate
  # the user's experience or learning context to fit the free allowance.
  def handle_async(:coach, {:ok, {:error, :input_too_large}}, socket) do
    {:noreply,
     assign(socket,
       coaching: false,
       proposal: nil,
       coach_error:
         "This coaching request exceeds the input token limit. Shorten your experience or request and try again. Your progress is safe."
     )}
  end

  # Explain shared budget gating without inviting retries or exposing accounting
  # totals; saved learning work remains available when paid coaching is paused.
  def handle_async(:coach, {:ok, {:error, reason}}, socket)
      when reason in [:budget_exhausted, :budget_unavailable] do
    {:noreply,
     assign(socket,
       coaching: false,
       proposal: nil,
       coach_error:
         "AI coaching is paused by the service spending limit. Your path and progress are safe."
     )}
  end

  # CLI setup/authentication/account-limit failures remain recoverable without
  # displaying native diagnostics or discarding the learner's saved records.
  def handle_async(:coach, {:ok, {:error, reason}}, socket)
      when reason in [:codex_unavailable, :codex_timeout, :codex_failed, :codex_invalid_output] do
    {:noreply,
     assign(socket,
       coaching: false,
       proposal: nil,
       coach_error:
         "Codex CLI could not return a valid proposal. Check its installation, codex login status and account allowance in your terminal. Your path, progress and notebooks are safe; retry explicitly."
     )}
  end

  # Collapse provider errors and task exits into a recoverable message; the saved plan and progress remain usable.
  def handle_async(:coach, _, socket) do
    {:noreply,
     assign(socket,
       coaching: false,
       proposal: nil,
       coach_error:
         "The coach couldn't return a valid proposal. Your path and progress are safe. Check the model connection and try again."
     )}
  end

  # Persist validated edits, show form errors in place, and distinguish stale writes from ordinary validation failures.
  defp save(socket, attrs) do
    case Learning.save_profile(socket.assigns.current_scope, socket.assigns.profile, attrs) do
      {:ok, profile} ->
        {:noreply,
         socket
         |> refresh(profile)
         |> put_flash(:info, "Saved. Your path now reflects your profile.")}

      {:error, %Ecto.Changeset{} = changeset} ->
        if Keyword.has_key?(changeset.errors, :lock_version) do
          {:noreply, recover(socket)}
        else
          {:noreply,
           assign(socket, form: to_form(changeset))
           |> put_flash(:error, "Check the profile fields and try again.")}
        end
    end
  end

  # Reload the latest workspace after a conflict and ask the user to retry against the current state.
  defp recover(socket),
    do:
      socket
      |> refresh(Learning.get_profile(socket.assigns.current_scope))
      |> put_flash(
        :error,
        "The profile changed elsewhere. We've loaded the latest version; please try again."
      )

  # Refresh all derived cards together or recover the latest revision on conflict.
  defp update_requirement(socket, {:ok, profile}), do: {:noreply, refresh(socket, profile)}

  # Invalid IDs and stale writes never partially update the visible plan.
  defp update_requirement(socket, {:error, _}), do: {:noreply, recover(socket)}

  # Recompute derived state, clear outdated previews, rebuild forms and reset both streams together so cards cannot display stale progress.
  defp refresh(socket, profile) do
    plan = Planner.build(profile)

    # Materialize catalog labels alongside persisted proficiency for the known-skills stream.
    known =
      Enum.map(profile.skills, fn {id, level} ->
        %{id: id, name: Catalog.skill(id)["name"], level: level}
      end)
      |> Enum.sort_by(& &1.name)

    excluded =
      Enum.map(profile.excluded_requirements, &%{id: &1, name: Catalog.skill(&1)["name"]})

    socket
    |> assign(
      profile: profile,
      plan: plan,
      form: to_form(Profile.changeset(profile, %{})),
      proposal: nil,
      saved?: profile.__meta__.state == :loaded,
      known_empty?: known == [],
      goal_name: Catalog.goal_name(profile.goal),
      coach_error: nil
    )
    |> stream(:known, known, reset: true)
    |> stream(:steps, plan.steps, reset: true)
    |> stream(:excluded, excluded, reset: true)
  end

  # Render the validated final step order as readable names; model IDs have already been checked against the catalog.
  @doc "Render the validated final step order as readable names; model IDs have already been checked against the catalog."
  def proposal_names(proposal) do
    Enum.map(proposal.step_ids, &Catalog.skill(&1)["name"]) |> Enum.join(" → ")
  end
end
