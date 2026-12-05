defmodule StackBridge.Test.CurriculumFixture do
  @moduledoc "Synthetic C#-to-Elixir stages for domain and full LiveView verification."
  alias StackBridge.Learning.Curriculum

  @doc "Returns a behavior-driven test brief with no personal or client content."
  def attrs do
    %{
      "destination" => "Build an Elixir ticket tracker from C# experience",
      "requirements" =>
        "Trim and validate ticket titles\nClose immutably and reject repeated closure\nPersist closed tickets after restarting",
      "constraints" => "Synthetic data, local SQLite, free English resources"
    }
  end

  @doc "Builds a provider-shaped outline with explicit behavior references and dependencies."
  def outline_value(draft) do
    milestones =
      Enum.with_index(draft["brief"]["requirements"], 1)
      |> Enum.map(fn {r, i} ->
        %{
          "id" => "m#{i}",
          "title" => "Deliver behavior #{i}",
          "outcome" => r["text"],
          "skill_ids" => [Enum.at(["elixir", "exunit", "ecto"], rem(i - 1, 3))],
          "depends_on" => if(i == 1, do: [], else: ["m#{i - 1}"]),
          "requirement_ids" => [r["id"]]
        }
      end)

    %{"milestones" => milestones}
  end

  @doc "Builds one concrete lesson without inventing external URLs or completion state."
  def lesson_value(m) do
    %{
      "lessons" => [
        %{
          "title" => m["title"],
          "objective" => m["outcome"],
          "bridge" =>
            "Replace C# object mutation with an explicit tagged result and an unchanged original value.",
          "actions" => [
            "Implement the behavior in a pure context function.",
            "Write success and failure tests for this behavior."
          ],
          "checks" => [
            "Show the expected successful result.",
            "Show invalid input returns the documented error."
          ],
          "minutes" => 45,
          "skill_id" => hd(m["skill_ids"]),
          "requirement_ids" => m["requirement_ids"]
        }
      ]
    }
  end

  @doc "Acts as a successful outline client while retaining the real domain validation."
  def outline(_profile, draft), do: Curriculum.outline(draft, outline_value(draft))

  @doc "Acts as a successful expansion client while retaining the real domain validation."
  def expand(_profile, draft, id),
    do: Curriculum.expand(draft, id, lesson_value(Curriculum.milestone(draft, id)))

  @doc "Returns a complete synthetic draft for persistence and failure tests."
  def complete(profile) do
    {:ok, draft} = Curriculum.brief(profile, attrs())
    {:ok, draft} = outline(profile, draft)

    Enum.reduce(draft["outline"]["milestones"], draft, fn m, acc ->
      {:ok, expanded} = expand(profile, acc, m["id"])
      expanded
    end)
  end
end

defmodule StackBridge.Test.FailureCurriculum do
  @moduledoc "Failure-only generation client; no transport or database side effects."
  @doc "Simulates an unavailable provider before any outline is generated."
  def outline(_, _), do: {:error, :unavailable}
  @doc "Simulates an unavailable provider while developing an existing draft."
  def expand(_, _, _), do: {:error, :unavailable}
end
