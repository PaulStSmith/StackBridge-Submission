defmodule StackBridgeWeb.OnboardingLive do
  use StackBridgeWeb, :live_view
  alias StackBridge.Learning
  alias StackBridge.Learning.{Catalog, Profile}

  @impl true
  # Both email and social sign-ins reach this authenticated, account-owned form.
  # Existing completed profiles may revisit it without losing their saved skills.
  def mount(_, _, socket) do
    profile = Learning.get_profile(socket.assigns.current_scope)

    {:ok,
     socket
     |> allow_upload(:resume,
       accept: :any,
       max_entries: 1,
       max_file_size: 5_000_000,
       auto_upload: true,
       progress: &resume_progress/3
     )
     |> assign(
       resume_status: "",
       resume_auto_apply: false,
       resume_busy: false,
       resume_skills: [],
       resume_experience: "",
       resume_form: to_form(%{}, as: :resume),
       page_title:
         if(socket.assigns.live_action == :skills, do: "Edit skills", else: "Your starting point"),
       editing_skills: socket.assigns.live_action == :skills,
       profile: profile,
       selected: profile.skills,
       skills: Enum.sort_by(Catalog.skills(), & &1["name"]),
       form: to_form(Profile.changeset(profile, %{})),
       skill_form: to_form(%{"skill_id" => "91", "level" => "2"}, as: :skill)
     )}
  end

  @impl true
  # Keep proficiency drafts in this LiveView until the learner submits onboarding.
  def handle_event("add_skill", %{"skill" => %{"skill_id" => id, "level" => level}}, socket) do
    case Integer.parse(level) do
      {number, ""} when number in 1..3 ->
        if Catalog.skill(id),
          do: {:noreply, assign(socket, selected: Map.put(socket.assigns.selected, id, number))},
          else: {:noreply, put_flash(socket, :error, "Choose a listed skill.")}

      _ ->
        {:noreply, put_flash(socket, :error, "Choose a level from 1 to 3.")}
    end
  end

  # Removing a draft proficiency never erases completion history or notebooks.
  def handle_event("remove_skill", %{"id" => id}, socket),
    do: {:noreply, assign(socket, selected: Map.delete(socket.assigns.selected, id))}

  # Allow beginners explicitly, rather than forcing a fabricated skill declaration.
  # Ignore any posted skills map: only the validated draft selectors supply levels.
  def handle_event("save", params, socket) do
    attrs = Map.get(params, "profile", %{})

    if map_size(socket.assigns.selected) > 0 or params["starting_fresh"] == "true" do
      # The editor owns proficiency and experience; ignore forged goal/availability fields.
      attrs = if socket.assigns.editing_skills, do: Map.take(attrs, ["experience"]), else: attrs
      attrs = Map.put(attrs, "skills", socket.assigns.selected)

      case Learning.save_profile(socket.assigns.current_scope, socket.assigns.profile, attrs) do
        {:ok, saved} ->
          if socket.assigns.editing_skills do
            {:noreply,
             socket
             |> assign(profile: saved, form: to_form(Profile.changeset(saved, %{})))
             |> put_flash(
               :info,
               "Skills saved. Your learning path will use your updated proficiency."
             )}
          else
            {:noreply, push_navigate(socket, to: ~p"/curriculum?start=true")}
          end

        {:error, %Ecto.Changeset{} = changeset} ->
          {:noreply,
           assign(socket, form: to_form(changeset))
           |> put_flash(
             :error,
             "Check your starting point. If it changed elsewhere, reload before retrying."
           )}
      end
    else
      {:noreply, put_flash(socket, :error, "Add a skill, or confirm you are starting fresh.")}
    end
  end

  # Preview a goal's objective while retaining unsaved availability and leaving persistence untouched.
  def handle_event("profile_change", params, socket) do
    attrs = Map.get(params, "profile", %{})
    {:noreply, assign(socket, form: to_form(Profile.changeset(socket.assigns.profile, attrs)))}
  end

  # Carry drop intent with the upload change, before Phoenix begins its transfer.
  def handle_event("resume_change", params, socket) do
    auto_apply = get_in(params, ["resume", "auto_apply"]) == "true"
    {:noreply, assign(socket, resume_auto_apply: auto_apply)}
  end

  # Copy bounded upload bytes into the async task; the upload temp file is consumed immediately.
  def handle_event("resume_extract", _, socket) do
    {_, pending} = uploaded_entries(socket, :resume)

    if socket.assigns.resume_busy or pending != [] do
      {:noreply, socket}
    else
      files =
        consume_uploaded_entries(socket, :resume, fn %{path: path}, entry ->
          {:ok, {File.read!(path), entry.client_name}}
        end)

      case files do
        [{bytes, name}] ->
          {:noreply,
           socket
           |> assign(
             resume_busy: true,
             resume_auto_apply: false,
             resume_skills: [],
             resume_experience: "",
             resume_status: "Reading document and matching skills with CLI..."
           )
           |> start_async(:resume, fn ->
             path =
               Path.join(
                 System.tmp_dir!(),
                 "stackbridge-resume-" <>
                   Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)
               )

             try do
               File.write!(path, bytes)
               StackBridge.Learning.Resume.extract(path, name)
             after
               File.rm(path)
             end
           end)}

        _ ->
          {:noreply, assign(socket, resume_status: "Choose a document first.")}
      end
    end
  end

  # Explicit review adds suggested self-assessment drafts without overwriting existing levels.
  def handle_event("resume_accept", _, socket) do
    selected =
      Enum.reduce(socket.assigns.resume_skills, socket.assigns.selected, fn match, selected ->
        Map.put_new(selected, match["id"], match["level"])
      end)

    # Acceptance changes only the editable draft; the normal Save action persists it.
    attrs = Map.put(socket.assigns.form.params, "experience", socket.assigns.resume_experience)

    {:noreply,
     assign(socket,
       form: to_form(Profile.changeset(socket.assigns.profile, attrs)),
       selected: selected,
       resume_skills: [],
       resume_experience: "",
       resume_status: "Suggestions applied. Review skills and experience before saving."
     )}
  end

  @doc "Starts dropped-document extraction only after Phoenix confirms transfer completion."
  def resume_progress(:resume, entry, socket) do
    if entry.done? and socket.assigns.resume_auto_apply and not socket.assigns.resume_busy do
      handle_event("resume_extract", %{}, socket)
    else
      {:noreply, socket}
    end
  end

  @impl true
  @doc "Shows validated matches without persisting or altering existing proficiency drafts."
  def handle_async(:resume, {:ok, {:ok, %{skills: ids, experience: experience}}}, socket) do
    {:noreply,
     assign(socket,
       resume_busy: false,
       resume_skills: ids,
       resume_experience: experience,
       resume_status:
         if(ids == [] and experience == "",
           do: "No matching skills found. You can add them manually.",
           else:
             "Review the suggested proficiency and experience below. Applying suggestions replaces the experience draft. These are estimates from your resume; adjust them on the left after adding. Existing levels are kept."
         )
     )}
  end

  # Provider errors expose no raw CLI output or personal document content.
  def handle_async(:resume, _, socket) do
    {:noreply,
     assign(socket,
       resume_busy: false,
       resume_skills: [],
       resume_experience: "",
       resume_status:
         "Could not process this document. Try text, DOCX, ODT or a text-based PDF; check CLI availability and try again. Your skills are unchanged."
     )}
  end
end
