defmodule StackBridge.Learning.Catalog do
  @moduledoc "Supplied taxonomy and explicitly curated learning requirements. Parent IDs are not prerequisites."
  @external_resource Path.expand("../../../../starter-kit/skills.json", __DIR__)
  @taxonomy @external_resource |> File.read!() |> Jason.decode!()

  @extensions [
    %{"id" => "elixir", "name" => "Elixir", "parent_id" => nil},
    %{"id" => "functional", "name" => "Functional programming", "parent_id" => nil},
    %{"id" => "phoenix", "name" => "Phoenix LiveView", "parent_id" => nil},
    %{"id" => "ecto", "name" => "Ecto", "parent_id" => nil},
    %{"id" => "exunit", "name" => "ExUnit", "parent_id" => nil}
  ]

  # id, target proficiency (1..3), estimated minutes, exercise, completion evidence
  @requirements %{
    "elixir_web" => [
      {"233", 1, 30, "Create and commit a runnable ticket_bridge Mix project.",
       "A clean checkout runs mix test without secrets or real ticket data."},
      {"functional", 2, 90,
       "Close an open ticket by returning a new value, then filter the open-ticket list.",
       "The original ticket stays open; the returned copy is closed; repeated closure returns an error."},
      {"elixir", 2, 120,
       "Model Ticket with a struct and validate a trimmed title of 1-120 characters.",
       "Pattern-match on valid, blank and too-long title results; new tickets always start open."},
      {"phoenix", 2, 120,
       "Build a LiveView page to create tickets, list open tickets and close one.",
       "Invalid input shows an error; creating and closing a ticket updates the visible list."},
      {"ecto", 2, 90,
       "Persist ticket creation and closure through an Ecto changeset and context.",
       "Restart the app; saved tickets and closed status remain, and forged status input is rejected."},
      {"exunit", 2, 60,
       "Test ticket title boundaries, repeated closure and filtering open tickets.",
       "mix test passes for valid, blank and 121-character titles, repeated close and open-only listing."}
    ],
    "api_service" => [
      {"233", 1, 30, "Version a small service with Git.", "Commit the runnable service."},
      {"377", 2, 90, "Design and implement a REST endpoint.",
       "Demonstrate success, invalid input and not-found responses."},
      {"92", 2, 90, "Store service records in SQL.",
       "Query saved records after restarting the service."},
      {"13", 1, 60, "Package the service in a container.",
       "Run it from a clean container build."},
      {"1183", 1, 60, "Add a CI workflow for tests.", "Show a passing workflow on a commit."}
    ],
    "frontend" => [
      {"21", 2, 60, "Build a semantic profile form.", "Complete the form using only a keyboard."},
      {"22", 2, 90, "Style a responsive learning dashboard.", "Check narrow and wide layouts."},
      {"7", 2, 90, "Transform profile data into visible learning steps.",
       "Handle empty and invalid inputs."},
      {"26", 2, 90, "Type profile and learning-step boundaries.", "Compile without type errors."},
      {"9", 2, 120, "Build a stateful progress checklist.",
       "Complete a step and preserve it after reload."},
      {"521", 1, 60, "Test the profile-to-progress flow.",
       "Run a passing browser interaction test."}
    ]
  }

  # Normalize organizer numeric IDs and application extension IDs to strings so forms, persistence and model output share one identity format.
  @doc "Normalize organizer numeric IDs and application extension IDs to strings so forms, persistence and model output share one identity format."
  def skills,
    do: Enum.map(@taxonomy ++ @extensions, &Map.update!(&1, "id", fn id -> to_string(id) end))

  # Find a known skill by its normalized ID; return nil for unknown IDs so callers can reject them.
  @doc "Find a known skill by its normalized ID; return nil for unknown IDs so callers can reject them."
  def skill(id), do: Enum.find(skills(), &(&1["id"] == id))

  # Expose the curated goal labels and stable IDs used by the profile form.
  @doc "Expose the curated goal labels and stable IDs used by the profile form."
  def goals,
    do: [
      {"Build an Elixir web app", "elixir_web"},
      {"Ship a backend API", "api_service"},
      {"Build a React frontend", "frontend"}
    ]

  @doc "Explains the intended project outcome for each curated goal during onboarding."
  def project_objective(goal) do
    case goal do
      "elixir_web" ->
        "Build a small support-ticket tracker with Elixir and Phoenix LiveView. Create tickets, list open tickets and close them, with tested business rules and database storage that survives a restart."

      "api_service" ->
        "Build and ship a backend service with a REST endpoint and SQL storage. Handle successful requests, invalid input and missing records, then package the service in a container and run tests in CI."

      "frontend" ->
        "Build a React learning dashboard with a profile form and a progress checklist. Use semantic HTML, responsive CSS and TypeScript, preserve progress after reload and test the flow in a browser."

      _ ->
        nil
    end
  end

  # Return the allowlist used to validate persisted goal selections.
  @doc "Return the allowlist used to validate persisted goal selections."
  def goal_ids, do: Enum.map(goals(), &elem(&1, 1))

  # Resolve a display label, retaining the supplied ID as a readable fallback.
  @doc "Resolve a display label, retaining the supplied ID as a readable fallback."
  def goal_name(id),
    do: Enum.find_value(goals(), id, fn {name, key} -> if key == id, do: name end)

  # Fetch the curated requirements for a validated goal; unknown goals indicate a caller invariant violation.
  @doc "Fetch the curated requirements for a validated goal; unknown goals indicate a caller invariant violation."
  def requirements(goal), do: Map.fetch!(@requirements, goal)

  @doc "Returns an exercise for a known library skill, independent of its presence in a plan."
  def learning_task(id) do
    if known = skill(id) do
      {^id, target, minutes, exercise, evidence} = requirement(id)

      %{
        id: id,
        name: known["name"],
        target: target,
        minutes: minutes,
        exercise: exercise,
        evidence: evidence,
        done: false
      }
    end
  end

  @doc "Builds goal-scoped requirements, expanding explicit prerequisites before honoring deliberate exclusions."
  def profile_requirements(profile) do
    roots = Enum.map(requirements(profile.goal), &elem(&1, 0)) ++ profile.added_requirements
    base = Map.new(requirements(profile.goal), &{elem(&1, 0), &1})

    roots
    |> Enum.reduce([], &expand_requirement/2)
    |> Enum.reject(&(&1 in profile.excluded_requirements))
    |> Enum.map(&Map.get(base, &1, requirement(&1)))
  end

  # Visit explicit prerequisites first; the curated dependency graph is acyclic.
  # Skip previously emitted IDs so shared dependencies produce a single step.
  defp expand_requirement(id, ordered) do
    if id in ordered do
      ordered
    else
      prerequisites()
      |> Map.get(id, [])
      |> Enum.reduce(ordered, &expand_requirement/2)
      |> Kernel.++([id])
    end
  end

  # Reuse a curated exercise when available. Taxonomy-only additions get an
  # explicit baseline estimate, not a fabricated organizer learning objective.
  defp requirement(id) do
    Enum.find(Enum.flat_map(@requirements, &elem(&1, 1)), &(elem(&1, 0) == id)) ||
      {id, 2, 60, "Build a small example using #{skill(id)["name"]} for your chosen goal.",
       "Demonstrate the example and explain the key decisions in your own words."}
  end

  # Explicit learning prerequisites, independent of the taxonomy's parent categories.
  # Return explicit learning dependencies; organizer taxonomy parent IDs describe categories and are never inferred as prerequisites.
  @doc "Return explicit learning dependencies; organizer taxonomy parent IDs describe categories and are never inferred as prerequisites."
  def prerequisites do
    %{
      "elixir" => ["functional"],
      "phoenix" => ["elixir"],
      "ecto" => ["elixir"],
      "exunit" => ["elixir"],
      "26" => ["7"],
      "9" => ["7"],
      "521" => ["9"]
    }
  end
end
