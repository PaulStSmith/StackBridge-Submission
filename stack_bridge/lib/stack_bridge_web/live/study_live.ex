defmodule StackBridgeWeb.StudyLive do
  @moduledoc "A common Learn/Practice/Prove workspace with local, learner-reported evidence."
  use StackBridgeWeb, :live_view
  alias StackBridge.Learning
  alias StackBridge.Learning.{Catalog, Planner, Resources, Study}

  @impl true
  # Route parameters are validated before any catalog or notebook lookup.
  def mount(_, _, socket),
    do:
      {:ok,
       assign(socket,
         profile:
           Learning.get_profile(socket.assigns.current_scope) || %StackBridge.Learning.Profile{}
       )}

  @impl true
  # Unknown IDs redirect safely instead of creating an invented skill or URL.
  def handle_params(%{"skill_id" => id}, _, socket) do
    if Catalog.skill(id) do
      {:noreply, socket |> assign(skill_id: id) |> refresh(socket.assigns.profile)}
    else
      {:noreply,
       socket
       |> put_flash(:error, "That skill is not in the library.")
       |> push_navigate(to: ~p"/library")}
    end
  end

  @impl true
  # Delegate notebook validation and optional completion to one atomic domain write.
  def handle_event("save_study", %{"study" => attrs} = params, socket) do
    with {:ok, profile} <-
           Learning.save_study(
             socket.assigns.current_scope,
             socket.assigns.profile,
             socket.assigns.skill_id,
             attrs,
             Map.get(params, "intent") == "complete"
           ) do
      {:noreply,
       socket
       |> refresh(profile)
       |> put_flash(:info, "Notebook saved. Your learning stays with you.")}
    else
      _ ->
        {:noreply,
         socket
         |> assign(study_form: to_form(attrs, as: :study))
         |> put_flash(
           :error,
           "Could not save. Notes allow 10,000 characters and evidence 2,000. If this workspace changed elsewhere, reload before retrying."
         )}
    end
  end

  # Library browsing does not silently rewrite a plan; adding a skill is explicit.
  def handle_event("add_to_path", _, socket) do
    with {:ok, profile} <- ensure_saved(socket.assigns.current_scope, socket.assigns.profile),
         {:ok, profile} <-
           Learning.include_requirement(
             socket.assigns.current_scope,
             profile,
             socket.assigns.skill_id
           ) do
      {:noreply,
       socket
       |> refresh(profile)
       |> put_flash(:info, "Added to your path. Existing progress is preserved.")}
    else
      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Your path changed elsewhere. Reload before adding this skill."
         )}
    end
  end

  # Preserve first-use profile validation before adding a library skill.
  defp ensure_saved(scope, %{__meta__: %{state: :built}} = profile),
    do: Learning.save_profile(scope, profile, %{})

  # Reuse the caller revision so concurrent edits still trigger optimistic locking.
  defp ensure_saved(_scope, profile), do: {:ok, profile}

  # Rebuild a consistent task/notebook snapshot after a successful write or navigation.
  defp refresh(socket, profile) do
    id = socket.assigns.skill_id
    step = Enum.find(Planner.build(profile).steps, &(&1.id == id))

    assign(socket,
      profile: profile,
      task: step || Catalog.learning_task(id),
      in_path?: socket.assigns.current_scope != nil and step != nil,
      resource: Resources.for_skill(id),
      page_title: Catalog.skill(id)["name"] <> " · Learn",
      study_form: to_form(Study.get(profile, id), as: :study)
    )
  end
end
