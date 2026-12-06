defmodule StackBridgeWeb.CurriculumLive do
  @moduledoc "Reviewable destination-to-curriculum workflow and independent lesson notebooks."
  use StackBridgeWeb, :live_view
  alias StackBridge.Learning
  alias StackBridge.Learning.{Catalog, Curriculum, ProgramReview, Resources}

  @impl true
  # Normal visits show the brief; only the onboarding start intent triggers inference.
  def mount(_, _, socket) do
    profile = Learning.get_profile(socket.assigns.current_scope)
    attrs = Curriculum.starting_attrs(profile)

    accepted = profile.curricula[profile.goal]

    attrs =
      if accepted,
        do: %{
          "destination" => accepted["brief"]["destination"],
          "requirements" => Enum.map_join(accepted["brief"]["requirements"], "\n", & &1["text"]),
          "constraints" => accepted["brief"]["constraints"]
        },
        else: attrs

    socket =
      socket
      |> assign(
        review_busy: false,
        review_error: nil,
        review_proposal: nil,
        review_form: to_form(%{"source" => "", "mode" => "progress"}, as: :review),
        page_title: "Build your curriculum",
        draft: nil,
        busy: false,
        automatic: false,
        error: nil,
        brief_form: to_form(attrs, as: :brief)
      )
      |> refresh(profile)

    {:ok,
     if(profile.onboarding_completed, do: socket, else: redirect(socket, to: ~p"/onboarding"))}
  end

  @impl true
  # Consume the onboarding intent on connection, then clean the URL so reload
  # never repeats inference. Saving onboarding is the explicit generation action.
  def handle_params(%{"start" => "true"}, _, socket) do
    if connected?(socket) and socket.assigns.profile.onboarding_completed do
      socket = socket |> assign(automatic: true) |> push_patch(to: ~p"/curriculum", replace: true)

      handle_event(
        "outline",
        %{"brief" => Curriculum.starting_attrs(socket.assigns.profile)},
        socket
      )
    else
      {:noreply, socket}
    end
  end

  # Normal visits and the cleaned URL retain the current generation state.
  def handle_params(_, _, socket), do: {:noreply, socket}

  # Retry only the failed stage; successful stages and saved learning remain intact.
  def handle_event("retry_generation", _, socket) do
    if socket.assigns.draft && socket.assigns.draft["outline"] do
      handle_event("expand", %{}, socket)
    else
      handle_event("outline", %{"brief" => socket.assigns.brief_form.params}, socket)
    end
  end

  @impl true
  # Confirmation is explicit: the learner can edit or replace every suggested
  # destination and behavior before any context is sent to the model.
  def handle_event("outline", %{"brief" => attrs}, socket) do
    if socket.assigns.busy do
      {:noreply, socket}
    else
      profile = Learning.get_profile(socket.assigns.current_scope)
      socket = assign(socket, brief_form: to_form(attrs, as: :brief))

      case Curriculum.brief(profile, attrs) do
        {:ok, draft} ->
          client = client(socket)

          {:noreply,
           socket
           |> refresh(profile)
           |> assign(draft: draft, busy: true, error: nil)
           |> start_async(:curriculum, fn -> client.outline(profile, draft) end)}

        _ ->
          {:noreply,
           assign(socket,
             error:
               "Enter a destination and 1–8 distinct requirements, one per line. Keep requirements under 180 characters each and constraints under 600."
           )}
      end
    end
  end

  # The learner reviews each increment before asking for the next expansion.
  def handle_event("expand", _, socket) do
    draft = socket.assigns.draft

    next =
      if draft,
        do:
          Enum.find(
            get_in(draft, ["outline", "milestones"]) || [],
            &(not Map.has_key?(draft["lessons"], &1["id"]))
          )

    if next && not socket.assigns.busy do
      profile = socket.assigns.profile
      client = client(socket)

      {:noreply,
       socket
       |> assign(busy: true, error: nil)
       |> start_async(:curriculum, fn -> client.expand(profile, draft, next["id"]) end)}
    else
      {:noreply, socket}
    end
  end

  # Acceptance reloads the database revision, then the context validates all stages
  # and writes only curricula. A parallel notebook save invalidates this preview.
  def handle_event("accept", _, socket) do
    profile = Learning.get_profile(socket.assigns.current_scope)

    case Learning.accept_curriculum(socket.assigns.current_scope, profile, socket.assigns.draft) do
      {:ok, saved} ->
        {:noreply,
         socket
         |> refresh(saved)
         |> assign(draft: nil, error: nil, automatic: false)
         |> put_flash(
           :info,
           "Curriculum accepted. Existing progress and notebooks are preserved."
         )}

      _ ->
        {:noreply,
         assign(socket,
           error:
             "This draft is incomplete or your workspace changed. Generate a fresh proposal before accepting."
         )}
    end
  end

  # Discarding a preview never writes or clears the accepted curriculum.
  def handle_event("discard", _, socket),
    do: {:noreply, assign(socket, draft: nil, error: nil, automatic: false)}

  # Completion remains self-reported and requires evidence; it never marks a
  # catalog skill mastered or edits an existing skill notebook.
  def handle_event("save_lesson", %{"key" => key, "lesson" => attrs}, socket) do
    case Learning.save_curriculum_lesson(
           socket.assigns.current_scope,
           socket.assigns.profile,
           key,
           attrs
         ) do
      {:ok, profile} ->
        {:noreply, socket |> refresh(profile) |> put_flash(:info, "Lesson notebook saved.")}

      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Could not save. Add evidence before confirming completion; reload if your workspace changed."
         )}
    end
  end

  # Code leaves the browser only on explicit submission. No files are executed,
  # notebook text is excluded, and source stays only in transient form state for retry.
  def handle_event("review_program", %{"review" => attrs}, socket) do
    profile = Learning.get_profile(socket.assigns.current_scope)
    source = Map.get(attrs, "source", "")
    mode = Map.get(attrs, "mode", "progress")

    if socket.assigns.review_busy do
      {:noreply, socket}
    else
      case ProgramReview.context(profile, source, mode) do
        {:ok, _} ->
          {:noreply,
           socket
           |> refresh(profile)
           |> assign(
             review_busy: true,
             review_error: nil,
             review_proposal: nil,
             review_form: to_form(%{"source" => source, "mode" => mode}, as: :review)
           )
           |> start_async(:program_review, fn -> ProgramReview.evaluate(profile, source, mode) end)}

        _ ->
          {:noreply,
           assign(socket,
             review_error:
               "Submit source code (up to 16 KB). Final evaluation requires all lessons to be demonstrated first. Your saved work is unchanged."
           )}
      end
    end
  end

  # Saving feedback is separate from marking lessons complete or accepting a plan.
  def handle_event("save_program_review", _, socket) do
    profile = Learning.get_profile(socket.assigns.current_scope)

    case Learning.save_program_review(
           socket.assigns.current_scope,
           profile,
           socket.assigns.review_proposal
         ) do
      {:ok, saved} ->
        {:noreply,
         socket
         |> refresh(saved)
         |> assign(review_proposal: nil)
         |> put_flash(:info, "Code review saved. Progress is unchanged.")}

      _ ->
        {:noreply,
         assign(socket,
           review_error:
             "Your workspace changed or the review is invalid. Request a fresh review; saved work is unchanged."
         )}
    end
  end

  # Untrusted feedback is validated against the current revision before display.
  def handle_async(:program_review, {:ok, {:ok, proposal}}, socket) do
    current = Learning.get_profile(socket.assigns.current_scope)

    case ProgramReview.review(current, proposal) do
      {:ok, _} ->
        {:noreply,
         assign(socket, review_busy: false, review_proposal: proposal, review_error: nil)}

      _ ->
        {:noreply,
         assign(socket,
           review_busy: false,
           review_error:
             "Your workspace changed during review. Submit again when ready; saved work is safe."
         )}
    end
  end

  # Escaping and the objective also consume the CLI request bound; never truncate source.
  def handle_async(:program_review, {:ok, {:error, :input_too_large}}, socket),
    do:
      {:noreply,
       assign(socket,
         review_busy: false,
         review_error:
           "The submitted source and objective exceed the CLI request limit. Submit a smaller relevant source snapshot; nothing was truncated or saved."
       )}

  # No raw provider diagnostics or submitted source appear in recoverable errors.
  def handle_async(:program_review, _, socket),
    do:
      {:noreply,
       assign(socket,
         review_busy: false,
         review_error:
           "CLI could not return a valid code review. Check CLI availability and retry explicitly. Your saved work is safe."
       )}

  @impl true
  # Workers only propose data. Recheck the actual database revision before showing
  # a result, including edits from other tabs while the model was running.
  def handle_async(:curriculum, {:ok, {:ok, draft}}, socket) do
    current = Learning.get_profile(socket.assigns.current_scope)

    if draft["version"] == current.lock_version do
      socket = assign(socket, draft: draft, busy: false, error: nil)

      if socket.assigns.automatic and not Curriculum.summary(draft).complete? do
        handle_event("expand", %{}, socket)
      else
        {:noreply, socket}
      end
    else
      {:noreply,
       socket
       |> refresh(current)
       |> assign(
         busy: false,
         draft: nil,
         error:
           "Your workspace changed during generation. Your saved work is safe; generate a fresh draft."
       )}
    end
  end

  # CLI failures identify actionable local setup while retaining the same draft
  # and all saved work. No CLI diagnostics or private account data reach the UI.
  def handle_async(:curriculum, {:ok, {:error, reason}}, socket)
      when reason in [:codex_unavailable, :codex_timeout, :codex_failed, :codex_invalid_output] do
    message =
      case reason do
        :codex_unavailable ->
          "Codex CLI is unavailable. Check its installation and local backend configuration."

        :codex_timeout ->
          "Codex CLI timed out. Retry explicitly when it is ready."

        :codex_failed ->
          "Codex CLI could not finish. Check codex login status and your account allowance in your terminal."

        :codex_invalid_output ->
          "Codex CLI returned an unreadable proposal. Retry explicitly or revise the brief."
      end

    {:noreply,
     assign(socket,
       busy: false,
       error: message <> " Your saved work and previous draft stages are safe."
     )}
  end

  # Preserve the last successful draft on failure; retry the same stage explicitly
  # without exposing provider bodies or charging an automatic retry.
  def handle_async(:curriculum, _, socket) do
    {:noreply,
     assign(socket,
       busy: false,
       error:
         "The coach could not return a valid stage, or inference is unavailable/paused. Your saved work and previous draft stages are safe. Retry explicitly or revise the brief."
     )}
  end

  # A test seam replaces inference only; all validation/persistence stays real.
  defp client(socket),
    do:
      Application.get_env(
        :stack_bridge,
        :curriculum_client,
        if(socket.assigns.automatic,
          do: StackBridge.CliCurriculum,
          else: StackBridge.CurriculumGenerator
        )
      )

  # Accepted plans and archived notebook text render independently from drafts.
  defp refresh(socket, profile) do
    accepted = profile.curricula[profile.goal]

    history =
      profile.curricula
      |> Enum.filter(fn {key, _} -> String.starts_with?(key, profile.goal <> ":") end)

    assign(socket,
      profile: profile,
      accepted: accepted,
      accepted_lessons: if(accepted, do: Curriculum.lessons(accepted), else: []),
      saved_reviews: Map.get(profile.curriculum_reviews, ProgramReview.identity(profile), []),
      history: history
    )
  end

  @doc "Returns a lesson's independent notebook defaults for a bounded edit form."
  def record(profile, key),
    do:
      Map.merge(
        %{"notes" => "", "evidence" => "", "complete" => false},
        profile.curriculum_records[key] || %{}
      )

  @doc "Resolves declared behavior references into readable review text."
  def requirements(draft, ids),
    do:
      draft["brief"]["requirements"]
      |> Enum.filter(&(&1["id"] in ids))
      |> Enum.map_join(" · ", & &1["text"])

  @doc "Resolves milestone dependencies into learner-facing titles."
  def dependencies(draft, milestone),
    do:
      draft["outline"]["milestones"]
      |> Enum.filter(&(&1["id"] in milestone["depends_on"]))
      |> Enum.map_join(", ", & &1["title"])

  @doc "Computes remaining work from lesson evidence, independently of legacy skill completion."
  def progress(profile, lessons) do
    remaining = Enum.reject(lessons, &record(profile, &1["key"])["complete"])
    minutes = Enum.sum(Enum.map(remaining, & &1["minutes"]))

    %{
      done: length(lessons) - length(remaining),
      minutes: minutes,
      sessions: ceil(minutes / profile.daily_minutes),
      next: List.first(remaining)
    }
  end

  attr :feedback, :map, required: true
  @doc "Renders escaped static feedback without implying tests ran or auto-completing lessons."
  def review_feedback(assigns) do
    ~H"""
    <div class="space-y-3">
      <p>{@feedback["summary"]}</p>

      <ul class="list-disc pl-5">
        <li :for={item <- @feedback["coverage"]}>
          {item["id"]} · {item["status"]}: {item["comment"]}
        </li>
      </ul>

      <h4>Findings</h4>

      <ul class="list-disc pl-5">
        <li :for={finding <- @feedback["findings"]}>
          <strong>{finding["priority"]}: {finding["title"]}</strong>
          <span :if={finding["file"] != ""}> · {finding["file"]}{if finding["line"] > 0,
            do: ":#{finding["line"]}"}</span> <span> · {finding["confidence"]}</span>
          <p>{finding["description"]}</p>
        </li>
      </ul>

      <h4>Next actions</h4>

      <ol class="list-decimal pl-5">
        <li :for={action <- @feedback["next_actions"]}>{action}</li>
      </ol>
    </div>
    """
  end
end
