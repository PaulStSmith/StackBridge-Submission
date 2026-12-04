defmodule StackBridgeWeb.PlannerLive do
  use StackBridgeWeb, :live_view
  alias StackBridge.Learning
  alias StackBridge.Learning.{Catalog, Planner, Profile}

  @impl true
  def mount(_, _, socket) do
    profile = Learning.get_profile()

    {:ok,
     socket
     |> assign(
       page_title: "Your next chapter",
       goals: Catalog.goals(),
       skills: Enum.sort_by(Catalog.skills(), & &1["name"]),
       skill_form: to_form(%{"skill_id" => "91", "level" => "2"}, as: :skill),
       coach_form: to_form(%{"request" => ""}, as: :coach),
       proposal: nil,
       coaching: false,
       coach_error: nil
     )
     |> refresh(profile)}
  end

  @impl true
  def handle_event("save_profile", %{"profile" => attrs}, socket) do
    save(socket, attrs)
  end

  def handle_event("add_skill", %{"skill" => %{"skill_id" => id, "level" => level}}, socket) do
    case Integer.parse(level) do
      {number, ""} when number in 1..3 ->
        save(socket, %{skills: Map.put(socket.assigns.profile.skills, id, number)})

      _ ->
        {:noreply, put_flash(socket, :error, "Choose a proficiency from 1 to 3.")}
    end
  end

  def handle_event("remove_skill", %{"id" => id}, socket) do
    save(socket, %{skills: Map.delete(socket.assigns.profile.skills, id)})
  end

  def handle_event("complete", %{"id" => id}, socket) do
    case Learning.toggle_step(socket.assigns.profile, id) do
      {:ok, profile} -> {:noreply, refresh(socket, profile)}
      _ -> {:noreply, recover(socket)}
    end
  end

  def handle_event("ask_coach", %{"coach" => %{"request" => request}}, socket) do
    profile = socket.assigns.profile
    coach = Application.get_env(:stack_bridge, :coach_client, StackBridge.Coach)

    if profile.__meta__.state == :loaded and not socket.assigns.coaching do
      {:noreply,
       socket
       |> assign(
         coaching: true,
         proposal: nil,
         coach_error: nil,
         coach_form: to_form(%{"request" => request}, as: :coach)
       )
       |> start_async(:coach, fn -> coach.propose(profile, request) end)}
    else
      {:noreply, put_flash(socket, :info, "Save your profile before asking the coach.")}
    end
  end

  def handle_event("accept_proposal", _, socket) do
    proposal = socket.assigns.proposal
    profile = Learning.get_profile()

    if proposal && proposal.version == profile.lock_version do
      case Learning.apply_order(profile, proposal.step_ids) do
        {:ok, profile} ->
          {:noreply,
           socket
           |> refresh(profile)
           |> put_flash(:info, "Path updated. Your completed work is preserved.")}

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

  def handle_event("dismiss_proposal", _, socket), do: {:noreply, assign(socket, proposal: nil)}

  @impl true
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

  def handle_async(:coach, _, socket) do
    {:noreply,
     assign(socket,
       coaching: false,
       proposal: nil,
       coach_error:
         "The coach couldn't return a valid proposal. Your path and progress are safe. Check the model connection and try again."
     )}
  end

  defp save(socket, attrs) do
    case Learning.save_profile(socket.assigns.profile, attrs) do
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

  defp recover(socket),
    do:
      socket
      |> refresh(Learning.get_profile())
      |> put_flash(
        :error,
        "The profile changed elsewhere. We've loaded the latest version; please try again."
      )

  defp refresh(socket, profile) do
    plan = Planner.build(profile)

    known =
      Enum.map(profile.skills, fn {id, level} ->
        %{id: id, name: Catalog.skill(id)["name"], level: level}
      end)
      |> Enum.sort_by(& &1.name)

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
  end

  def proposal_names(proposal) do
    Enum.map(proposal.step_ids, &Catalog.skill(&1)["name"]) |> Enum.join(" → ")
  end
end
