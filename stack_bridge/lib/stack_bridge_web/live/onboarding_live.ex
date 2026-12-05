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
     assign(socket,
       page_title: "Your starting point",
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
  def handle_event("save", %{"profile" => attrs} = params, socket) do
    if map_size(socket.assigns.selected) > 0 or params["starting_fresh"] == "true" do
      attrs = Map.put(attrs, "skills", socket.assigns.selected)

      case Learning.save_profile(socket.assigns.current_scope, socket.assigns.profile, attrs) do
        {:ok, _} ->
          {:noreply, push_navigate(socket, to: ~p"/")}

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

  @impl true
  @doc "Renders accessible skill selection and an explicit beginner path in both themes."
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <section class="hero-intro">
        <div>
          <span class="eyebrow">START WITH WHAT YOU KNOW</span>
          <h1>Your experience comes with you.</h1>
          <p>Tell us once. Your saved skills follow you across goals and devices.</p>
        </div>
      </section>
      <section class="panel onboarding-panel" id="onboarding">
        <h2>What can you already do?</h2>
        <p class="helper">
          Self-assessment: 1 · Familiar (need guidance), 2 · Working (build independently), 3 · Advanced (design and troubleshoot). You can revise these later.
        </p>
        <.form for={@skill_form} id="onboarding-skill-form" phx-submit="add_skill" class="space-y-4">
          <.input
            field={@skill_form[:skill_id]}
            type="select"
            label="Current skill"
            options={Enum.map(@skills, &{&1["name"], &1["id"]})}
            class="sb-input"
          />
          <.input
            field={@skill_form[:level]}
            type="select"
            label="Proficiency"
            options={[{"Familiar", "1"}, {"Working", "2"}, {"Advanced", "3"}]}
            class="sb-input"
          />
          <button class="secondary-button">Add skill</button>
        </.form>
        <ul id="onboarding-skills" class="known-skills">
          <li :for={{id, level} <- Enum.sort(@selected)} class="skill-chip">
            {Catalog.skill(id)["name"]} · {level}
            <button
              type="button"
              phx-click="remove_skill"
              phx-value-id={id}
              aria-label={"Remove #{Catalog.skill(id)["name"]}"}
            >×</button>
          </li>
        </ul>
        <.form for={@form} id="onboarding-form" phx-submit="save" class="space-y-5">
          <.input
            field={@form[:experience]}
            type="textarea"
            label="Experience you want to build on"
            maxlength="2000"
            placeholder="For example: C# APIs, SQL databases and automated tests"
            class="sb-input"
          />
          <.input
            field={@form[:goal]}
            type="select"
            label="What do you want to build?"
            options={Catalog.goals()}
            class="sb-input"
          />
          <.input
            field={@form[:daily_minutes]}
            type="number"
            label="Minutes per day"
            min="10"
            max="240"
            class="sb-input"
          />
          <label><input type="checkbox" name="starting_fresh" value="true" />
          I am starting fresh; I have no skills to add yet.</label>
          <p class="helper">
            Known skills reduce relevant gaps. Experience in another language helps the coach explain concepts; it does not automatically prove mastery of a new language. Notebooks and project evidence stay out of model prompts.
          </p>
          <button class="primary-button" id="finish-onboarding" phx-disable-with="Saving…">Save my starting point & build my project path</button>
        </.form>
      </section>
    </Layouts.app>
    """
  end
end
