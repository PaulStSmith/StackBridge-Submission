defmodule StackBridge.Learning.ProjectGuide do
  @moduledoc "A concrete project and small next actions for the curated Elixir learning path."

  @doc "Returns the example application's behavior contract, without inventing a curriculum."
  def for_goal("elixir_web") do
    %{
      name: "Rebuild a small support-ticket tracker",
      outcome:
        "Create a ticket with a title, list open tickets, close one, and recover its state after restarting the app.",
      boundary:
        "Use synthetic tickets only. No authentication, email, attachments, billing or distributed services in this exercise. The C# reference exposes HTTP endpoints; the Elixir version uses a LiveView page for the same business actions.",
      checks: [
        "Reject a blank title; accept a trimmed title of 1–120 characters.",
        "New tickets are open. Closing an open ticket succeeds; closing it again returns a defined already-closed error.",
        "List only open tickets. After a restart, a closed ticket remains closed."
      ]
    }
  end

  # Other curated goals retain their own deliverables; never imply they target Elixir.
  def for_goal(_), do: nil

  @guides %{
    "233" =>
      {"Keep one small project runnable as each behavior is added.",
       "Git knowledge transfers directly; skip this step if you already use it independently.",
       "Create a Mix project named ticket_bridge and commit the empty project with a passing mix test.",
       [
         "A fresh checkout runs mix test.",
         "The commit contains no secrets or real support tickets."
       ]},
    "functional" =>
      {"Separate ticket rules from HTTP, UI and database concerns.",
       "If you know C#: replace in-place object mutation with a function returning a new value. The original ticket should remain unchanged.",
       "Represent one open ticket as a map. Write close_ticket/1 to return {:ok, updated_ticket} or {:error, :already_closed}.",
       [
         "Closing an open ticket returns a closed copy; the original remains open.",
         "Closing an already closed ticket returns the documented error."
       ]},
    "elixir" =>
      {"Make the ticket shape and success/failure cases explicit.",
       "If you know C#: a struct supplies a data shape; function clauses and tagged tuples make the behavior and result cases explicit.",
       "Create a Ticket struct and new_ticket/1. Trim titles, reject blanks and titles longer than 120 characters, and pattern-match on the result.",
       [
         "Blank and 121-character titles fail; a trimmed 120-character title succeeds.",
         "New tickets start open, with no user-controlled status field."
       ]},
    "exunit" =>
      {"Check the same business contract before adding a user interface.",
       "If you know xUnit/NUnit: keep arrange/act/assert habits; assert tagged success/error results and immutable original values.",
       "Write ExUnit tests for valid and invalid titles, closing once and twice, and filtering open tickets.",
       [
         "mix test passes for blank, boundary-length and valid titles.",
         "Tests cover repeated close and exclude closed tickets from the open list."
       ]},
    "phoenix" =>
      {"Expose the ticket behaviors without moving business rules into event handlers.",
       "If you know ASP.NET request handlers: LiveView also maintains a server-side view process. Treat its assigns as UI state, not durable storage.",
       "Add a LiveView page with a title field, an open-ticket list and a Close button. Call the tested ticket functions and display validation errors.",
       [
         "Submitting a blank title shows an error; a valid title appears in the list.",
         "Closing a ticket removes it from the open list without a full-page reload."
       ]},
    "ecto" =>
      {"Keep the ticket state beyond the lifetime of a LiveView process.",
       "If you know Entity Framework: learn Ecto schema, changeset and Repo as separate responsibilities; explicitly allowlist external input fields.",
       "Persist tickets with an Ecto schema, migration and changeset. Save closure through a context function and load the open list from the database.",
       [
         "Restart the app and show the same saved ticket and closed status.",
         "A forged status field and invalid title are rejected at the persistence boundary."
       ]}
  }

  @doc "Returns project-specific practice guidance or nil for a library-only/custom skill."
  def for_step("elixir_web", id) do
    case Map.get(@guides, id) do
      {why, bridge, action, checks} -> %{why: why, bridge: bridge, action: action, checks: checks}
      nil -> nil
    end
  end

  # Generic API/frontend paths must not receive an unrelated ticket exercise.
  def for_step(_, _), do: nil
end
