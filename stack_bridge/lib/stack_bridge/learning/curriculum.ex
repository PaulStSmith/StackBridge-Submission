defmodule StackBridge.Learning.Curriculum do
  @moduledoc "Pure staged curriculum contracts; generated teaching remains a reviewable proposal."
  alias StackBridge.Learning.{Catalog, Resources}

  @doc "Derives the displayed goal's starting brief without using private notebooks or inventing requirements."
  def starting_attrs(profile) do
    %{
      "destination" => Catalog.project_objective(profile.goal),
      "requirements" =>
        StackBridge.Learning.Milestones.build(profile) |> Enum.map_join("\n", & &1.evidence),
      "constraints" => "Free English resources; small local project; no paid services."
    }
  end

  @doc "Builds a bounded, learner-confirmed brief from a destination, one requirement per line and constraints."
  def brief(profile, attrs) when is_map(attrs) do
    requirements = String.split(Map.get(attrs, "requirements", ""), "\n", trim: true)
    destination = Map.get(attrs, "destination", "")
    constraints = Map.get(attrs, "constraints", "")

    if text?(destination, 300) and list?(requirements, 1, 8, &text?(&1, 180)) and
         is_binary(constraints) and String.length(constraints) <= 600 do
      {:ok,
       %{
         "goal" => profile.goal,
         "version" => profile.lock_version,
         "brief" => %{
           "destination" => String.trim(destination),
           "constraints" => constraints,
           "requirements" =>
             requirements
             |> Enum.with_index(1)
             |> Enum.map(fn {text, i} ->
               %{"id" => "r#{i}", "text" => String.trim(text)}
             end)
         },
         "outline" => nil,
         "lessons" => %{}
       }}
    else
      {:error, :invalid_brief}
    end
  rescue
    _ -> {:error, :invalid_brief}
  end

  # Reject non-form input without exposing partial drafts.
  def brief(_, _), do: {:error, :invalid_brief}

  @doc "Returns known taxonomy/extension labels; category parent links never become prerequisites."
  def skills do
    Enum.map(Catalog.skills(), &Map.take(&1, ["id", "name"]))
  end

  @doc "Validates a generated dependency-ordered milestone outline against the confirmed behavior IDs."
  def outline(draft, %{"milestones" => milestones} = value) do
    required = requirement_ids(draft)

    valid =
      (keys?(value, ["milestones"]) or
         (keys?(value, ["milestones", "prerequisites"]) and
            list?(value["prerequisites"], 1, 12, &text?(&1, 2000)))) and
        list?(milestones, 2, 32, &valid_milestone?(&1, required)) and
        unique?(Enum.map(milestones, & &1["id"])) and
        coverage?(milestones, required) and ordered_dependencies?(milestones)

    if valid,
      do: {:ok, %{draft | "outline" => value, "lessons" => %{}}},
      else: {:error, :invalid_outline}
  end

  # Malformed provider objects cannot advance the workflow.
  def outline(_, _), do: {:error, :invalid_outline}

  @doc "Validates one milestone's lessons, including every assigned behavior and allowed resource skill."
  def expand(draft, milestone_id, %{"lessons" => lessons} = value) do
    milestone = milestone(draft, milestone_id)

    if (milestone && keys?(value, ["lessons"])) and
         list?(lessons, 1, 64, &valid_lesson?(&1, milestone)) and
         unique?(Enum.map(lessons, & &1["title"])) and
         coverage?(lessons, milestone["requirement_ids"]) do
      {:ok, %{draft | "lessons" => Map.put(draft["lessons"], milestone_id, lessons)}}
    else
      {:error, :invalid_lessons}
    end
  end

  # Reject missing lesson lists and unknown stage responses.
  def expand(_, _, _), do: {:error, :invalid_lessons}

  @doc "Revalidates every stage at acceptance; a client cannot bypass expansion or alter the goal/revision."
  def review(profile, draft) when is_map(draft) do
    with true <- keys?(draft, ["goal", "version", "brief", "outline", "lessons"]),
         true <- draft["goal"] == profile.goal and draft["version"] == profile.lock_version,
         %{"destination" => dest, "requirements" => requirements, "constraints" => constraints} <-
           draft["brief"],
         true <- list?(requirements, 1, 8, &is_map/1),
         {:ok, rebuilt} <-
           brief(profile, %{
             "destination" => dest,
             "constraints" => constraints,
             "requirements" => Enum.map_join(requirements, "\n", & &1["text"])
           }),
         true <- rebuilt["brief"] == draft["brief"],
         {:ok, outlined} <- outline(rebuilt, draft["outline"]),
         true <- is_map(draft["lessons"]),
         true <-
           Enum.sort(Map.keys(draft["lessons"])) ==
             Enum.sort(Enum.map(outlined["outline"]["milestones"], & &1["id"])) do
      Enum.reduce_while(outlined["outline"]["milestones"], {:ok, outlined}, fn m, {:ok, acc} ->
        case expand(acc, m["id"], %{"lessons" => draft["lessons"][m["id"]]}) do
          {:ok, next} -> {:cont, {:ok, next}}
          _ -> {:halt, {:error, :invalid_curriculum}}
        end
      end)
    else
      _ -> {:error, :invalid_curriculum}
    end
  rescue
    _ -> {:error, :invalid_curriculum}
  end

  # Acceptance requires the complete server-side draft, never a partial JSON value.
  def review(_, _), do: {:error, :invalid_curriculum}

  @doc "Finds an outline milestone, returning nil before outline generation."
  def milestone(draft, id),
    do: Enum.find(get_in(draft, ["outline", "milestones"]) || [], &(&1["id"] == id))

  @doc "Returns lessons with content-addressed record keys and server-resolved resource links."
  def lessons(curriculum) do
    lessons =
      for milestone <- curriculum["outline"]["milestones"],
          lesson <- curriculum["lessons"][milestone["id"]] do
        # Unchanged lesson content reuses evidence after regeneration. Changed work
        # gets a new identity; old records stay stored rather than becoming mastery
        # evidence for a different exercise. Model-provided IDs never own records.
        identity = [curriculum["goal"], curriculum["brief"], lesson]
        key = fingerprint(identity)
        Map.merge(lesson, %{"key" => key, "milestone" => milestone["title"]})
      end

    lessons
    |> Enum.with_index(1)
    |> Enum.map(fn {lesson, number} -> Map.put(lesson, "sequence", number) end)
  end

  @doc "Hashes canonical content independently of map insertion or VM serialization order."
  def fingerprint(value),
    do: :crypto.hash(:sha256, Jason.encode!(canonical(value))) |> Base.encode16(case: :lower)

  # Sorted key/value pairs give lesson records stable identities across JSON
  # round trips and object construction in a different insertion order.
  defp canonical(value) when is_map(value),
    do: value |> Enum.sort() |> Enum.map(fn {key, item} -> [key, canonical(item)] end)

  # Actions and checks are sequences; preserve their intended order.
  defp canonical(value) when is_list(value), do: Enum.map(value, &canonical/1)
  # JSON scalars do not contain executable or account state.
  defp canonical(value), do: value

  @doc "Returns review information without claiming semantic or instructional correctness."
  def summary(draft) do
    expanded = Map.keys(draft["lessons"])
    total = length(get_in(draft, ["outline", "milestones"]) || [])

    %{
      expanded: length(expanded),
      total: total,
      complete?: total > 0 and length(expanded) == total
    }
  end

  @doc "Allows sequential completion only after earlier taught lessons have evidence; legacy plans remain usable."
  def ready?(profile, curriculum, key) do
    lessons = lessons(curriculum)

    case Enum.split_while(lessons, &(&1["key"] != key)) do
      {earlier, [lesson | _]} ->
        not Map.has_key?(lesson, "teaching") or
          Enum.all?(earlier, &get_in(profile.curriculum_records, [&1["key"], "complete"]))

      _ ->
        false
    end
  end

  # Fixed behavior IDs let validation detect omitted declared requirements, not
  # prove that natural-language instructions actually implement those behaviors.
  defp requirement_ids(draft), do: Enum.map(draft["brief"]["requirements"], & &1["id"])

  # IDs remain local to the outline; only catalog skill IDs can resolve resources.
  defp valid_milestone?(m, required) when is_map(m) do
    keys?(m, ["id", "title", "outcome", "skill_ids", "depends_on", "requirement_ids"]) and
      is_binary(m["id"]) and Regex.match?(~r/^m([1-9]|[12][0-9]|3[0-2])$/, m["id"]) and
      text?(m["title"], 100) and text?(m["outcome"], 240) and
      list?(m["skill_ids"], 1, 12, &(Catalog.skill(&1) != nil)) and
      is_list(m["depends_on"]) and length(m["depends_on"]) <= 31 and unique?(m["depends_on"]) and
      list?(m["requirement_ids"], 1, 8, &(&1 in required))
  end

  # Provider scalars cannot become milestones.
  defp valid_milestone?(_, _), do: false

  # Each lesson is a teach/practice/prove unit with a realistic bounded estimate.
  defp valid_lesson?(l, m) when is_map(l) do
    fields = [
      "title",
      "objective",
      "bridge",
      "actions",
      "checks",
      "minutes",
      "skill_id",
      "requirement_ids"
    ]

    (keys?(l, fields) or
       (keys?(l, fields ++ ["teaching", "deliverable"]) and
          text?(l["teaching"], 4000) and text?(l["deliverable"], 1000))) and
      text?(l["title"], 100) and text?(l["objective"], 1000) and text?(l["bridge"], 1000) and
      list?(l["actions"], 2, 12, &text?(&1, 1000)) and
      list?(l["checks"], 2, 12, &text?(&1, 1000)) and
      is_integer(l["minutes"]) and l["minutes"] in 10..240 and
      l["skill_id"] in m["skill_ids"] and Resources.for_skill(l["skill_id"]) != nil and
      list?(l["requirement_ids"], 1, 8, &(&1 in m["requirement_ids"]))
  end

  # Reject non-object lesson values before accessing fields.
  defp valid_lesson?(_, _), do: false

  # An earlier-only graph is acyclic without interpreting taxonomy categories.
  defp ordered_dependencies?(milestones) do
    Enum.reduce_while(milestones, [], fn m, seen ->
      if Enum.all?(m["depends_on"], &(&1 in seen)) and
           (seen == [] or List.last(seen) in m["depends_on"]),
         do: {:cont, seen ++ [m["id"]]},
         else: {:halt, false}
    end) != false
  end

  # Coverage is mechanical bookkeeping, deliberately distinct from semantic review.
  defp coverage?(items, required),
    do: Enum.sort(Enum.uniq(Enum.flat_map(items, & &1["requirement_ids"]))) == Enum.sort(required)

  # Forbid hidden fields such as completion, HTML, resource URLs or account IDs.
  defp keys?(map, keys), do: Enum.sort(Map.keys(map)) == Enum.sort(keys)
  # Require distinct, bounded arrays before validating each item.
  defp list?(list, min, max, check),
    do: is_list(list) and length(list) in min..max and unique?(list) and Enum.all?(list, check)

  # Repeated actions or repeated IDs cannot inflate a curriculum's apparent detail.
  defp unique?(list), do: length(Enum.uniq(list)) == length(list)
  # Generated strings render as escaped plain text, never executable templates.
  defp text?(text, max),
    do: is_binary(text) and String.valid?(text) and String.length(String.trim(text)) in 3..max
end
