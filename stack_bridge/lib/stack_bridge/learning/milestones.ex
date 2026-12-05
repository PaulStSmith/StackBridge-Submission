defmodule StackBridge.Learning.Milestones do
  @moduledoc "Curated project deliverables and self-reported evidence, independent of the LLM."
  alias StackBridge.Learning.Catalog

  # These are project-specific learning dependencies, never taxonomy parent edges.
  # Familiar source technologies support explanations but never grant target mastery.
  @projects %{
    "elixir_web" => [
      {"domain", "Build a small, tested domain", ["233", "functional", "elixir", "exunit"],
       "A Ticket module with passing tests for title boundaries, close-once behavior and open-only listing."},
      {"interface", "Make the project interactive", ["phoenix"],
       "Create and close a synthetic ticket through an accessible LiveView form; show invalid-title feedback."},
      {"persistence", "Keep the project's data", ["ecto"],
       "Create and close a ticket, restart the app, and show the same saved closed status."}
    ],
    "api_service" => [
      {"endpoint", "Deliver a working API", ["233", "377"],
       "A versioned endpoint with observable success, invalid-input and not-found responses."},
      {"data", "Make API data durable", ["92"],
       "Create and retrieve a record after a service restart."},
      {"delivery", "Package and verify delivery", ["13", "1183"],
       "A clean container build and a passing CI workflow for the same commit."}
    ],
    "frontend" => [
      {"form", "Build an accessible responsive form", ["21", "22"],
       "Show keyboard-only use and usable narrow/wide layouts."},
      {"state", "Make a typed interactive application", ["7", "26", "9"],
       "A typed progress checklist handling invalid input and retaining state after reload."},
      {"browser", "Verify the complete user journey", ["521"],
       "A passing browser test demonstrating the profile-to-progress journey."}
    ]
  }

  @doc "Derives milestone readiness from target proficiency/completion, retaining goal-keyed evidence."
  def build(profile) do
    requirements = Catalog.profile_requirements(profile)
    required_ids = Enum.map(requirements, &elem(&1, 0))
    definitions = Map.fetch!(@projects, profile.goal)
    grouped = Enum.flat_map(definitions, fn {_, _, ids, _} -> ids end)
    extra = required_ids -- grouped

    definitions =
      if extra == [],
        do: definitions,
        else:
          definitions ++
            [
              {"extension", "Integrate your added requirements", extra,
               "Demonstrate how the additional skills contribute to your working project."}
            ]

    Enum.map(definitions, fn {id, title, ids, evidence} ->
      relevant = Enum.filter(requirements, &(elem(&1, 0) in ids))

      ready =
        Enum.all?(relevant, fn {skill, target, _, _, _} ->
          skill in profile.completed or Map.get(profile.skills, skill, 0) >= target
        end)

      key = profile.goal <> ":" <> id
      record = Map.get(profile.milestone_records, key, %{"evidence" => "", "confirmed" => false})

      %{
        id: id,
        key: key,
        title: title,
        evidence: evidence,
        record: record,
        skills: Enum.map(relevant, fn {skill, _, _, _, _} -> Catalog.skill(skill)["name"] end),
        ready?: ready,
        done?:
          ready and record["confirmed"] == true and
            String.trim(record["evidence"] || "") != ""
      }
    end)
  end

  @doc "Returns curated milestone skill order, leaving accepted learner ordering authoritative."
  def skill_order(goal),
    do: Enum.flat_map(Map.fetch!(@projects, goal), fn {_, _, ids, _} -> ids end)

  @doc "Validates bounded evidence; confirming completion requires skill readiness and evidence."
  def validate(profile, key, attrs) when is_map(attrs) do
    milestone = Enum.find(build(profile), &(&1.key == key))
    evidence = Map.get(attrs, "evidence", "")
    confirmed = Map.get(attrs, "confirmed", false) in [true, "true"]

    if milestone && is_binary(evidence) && String.valid?(evidence) &&
         String.length(evidence) <= 2000 &&
         (not confirmed or (milestone.ready? && String.trim(evidence) != "")) do
      {:ok, %{"evidence" => evidence, "confirmed" => confirmed}}
    else
      {:error, :invalid_evidence}
    end
  end

  # Reject malformed input before reading learner text or changing stored evidence.
  def validate(_, _, _), do: {:error, :invalid_evidence}
end
