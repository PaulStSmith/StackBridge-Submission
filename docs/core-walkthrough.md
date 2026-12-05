# Core walkthrough: a C# developer rebuilding a ticket tracker

Checked December 4, 2026 against the saved organizer brief in
[`starter-kit/README.md`](../starter-kit/README.md). This is a walkthrough of
StackBridge's guidance and persistence, not a claim that a learner built the
reference application or that StackBridge executed their code.

## The reference project

Choose a small ASP.NET-style support-ticket application: create a ticket, list
open tickets, close one and recover its state after restarting. The reference API
can expose `POST /tickets`, `GET /tickets?status=open`, `POST /tickets/{id}/close`
and `GET /tickets/{id}`. This describes a familiar C# application's behavior;
there is no second C# service embedded in StackBridge.

The learning target uses an Elixir domain module, ExUnit, a Phoenix LiveView page
and Ecto. It preserves the business actions rather than promising identical HTTP
endpoints. No login, email, attachments, billing or distributed architecture belongs
in this exercise. The existing generic API goal is stack-neutral; choosing it is
not a dependable C#-to-Elixir migration scenario.

Acceptance contract:

1. Trim the title; accept 1–120 characters and reject blank/121-character titles.
2. A new ticket starts open. Close returns an updated value without mutating its
   input; closing again returns a defined already-closed error.
3. Open-ticket listing excludes closed tickets.
4. A saved ticket remains closed after the app restarts.

## What the walkthrough exposed and changed

Previously, exercises moved from transforming skill maps to modeling a learning
step and persisting a profile. Milestones supplied generic deliverables, but no
single example connected them. C# knowledge was sent to the coach without much
deterministic help connecting familiar concepts to the target stack.

The Elixir goal now supplies one ticket project brief and these linked actions:

| Step | Useful action | Evidence/check |
|---|---|---|
| Functional programming | Return a closed copy of a ticket and filter the open list | Original value unchanged; repeated close has a defined error |
| Elixir | Introduce Ticket and tagged result cases; validate title boundaries | Blank/too-long fail; valid title starts open |
| ExUnit | Exercise the same ticket rules before adding UI | Tests cover boundaries, repeated close and filtering |
| LiveView | Create/list/close through a small interactive page | Invalid title feedback; visible list changes |
| Ecto | Persist creation/closure through a context and changeset | Restart recovery and rejection of forged status input |

Each studio step explains its purpose, a familiar C# comparison, a small starting
action and observable checks. References support the action; completion of an
entire course is not a prerequisite. The next-action panel now names the actual
exercise and explains that a full step can span multiple daily sessions.

Concept references checked against primary documentation:
[pattern matching](https://hexdocs.pm/elixir/pattern-matching.html),
[Ecto changesets](https://hexdocs.pm/ecto/Ecto.Changeset.html), and
[LiveView lifecycle](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html).

## Observed run

An isolated local account declared C# advanced, Git/SQL/REST API working, an Elixir
web goal and 30 minutes/day. Neither deployed account was changed.

- Git was covered; C#/SQL/REST did not incorrectly grant Elixir or Ecto mastery.
- Five gaps remained: functional programming, Elixir, ExUnit, LiveView and Ecto.
  The baseline estimate was 480 minutes / 16 sessions. These are curated planning
  estimates, not a measured prediction of learning speed.
- Real local Qwen2.5 7B received the ticket behavior contract and a request to
  adapt functional programming using C# mutation knowledge. It produced a relevant
  immutable-close exercise, but omitted repeated closure and supplied three steps
  when two were requested. This was not a perfect answer.
- That omission exposed a safety/usefulness defect: accepted model evidence could
  weaken the project's completion checks. Project-guided steps now retain curated
  completion evidence; model evidence is explicitly supplementary. After reload,
  the studio still required repeated-close handling alongside the accepted task.
- Saved an explicitly labeled synthetic rehearsal notebook, completed the first
  step to test the UI mechanics, and observed Elixir become next. No learner code
  was run or assessed. Remaining effort became 390 minutes / 13 sessions.
- Changed daily time to 60 minutes and reloaded: completion, notebook and accepted
  exercise persisted; the same 390 minutes became 7 sessions.

189 local ExUnit tests passed, including this experienced-developer scenario,
retained project checks after a weaker accepted proposal, studio rendering and
existing malformed-output/provider-failure/persistence tests. Hosted inference
remains disabled pending Microsoft's review; no paid calls were used.

## Mapping to the five required capabilities

| Organizer requirement | Demonstrated flow | Honest boundary |
|---|---|---|
| Store skill profile | Saved levels, experience, goal and daily budget reused on reload | Proficiency is self-reported |
| Gap analysis; add/remove skills | Git covered, target gaps remain; requirement customization has regression coverage | Goal requirements/prerequisites are curated, not inferred from taxonomy parents |
| Show a learning path | Same ticket project progresses through domain, tests, UI and persistence | Three curated goals; this focused project guide covers the Elixir goal |
| Done/next/path changes | Explicit completion advances next action; time changes retain work | Completion/evidence are learner assertions, not code grading |
| LLM changes experience, including failure | Real project-specific preview and acceptance; weaker evidence cannot remove project checks; automated failure/malformed-output checks retain work | Quality varies; Microsoft-hosted success remains blocked |

The core is more defensible now: it helps an experienced developer identify a
specific target-stack difference and act on it. It is not a proven teaching system.
The final screen recording still needs to show all five capabilities, including
add/remove requirements and recoverable provider failure, within three minutes.
This walkthrough is neither a recording nor a submission. No further account,
branding, payment or course-library features were added.

## Release verification

Implementation `d286dc2` passed public verify run
[47466208357](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47466208357)
on SQLite and PostgreSQL, including running-container readiness checks. Image run
[47466209355](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47466209355)
succeeded. Azure's selected image was read back as
`ghcr.io/paulstsmith/stackbridge:d286dc2df3e65b0b5b57fae59a6479fc70cf7570`.
The live functional-programming studio returned 200 with the new project-guide
marker and `close_ticket/1` action, confirming the new container served the change.
Health returned 204. No production learner profile was modified for this check.
