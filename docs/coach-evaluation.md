# Coach evaluation — December 4, 2026

December 5 additions: [teaching-focused local comparison](local-model-comparison.md)
and [staged whole-project curriculum generation](staged-curriculum.md), including
real synthetic output, persistence verification and remaining instructional flaws.

The [Codex CLI curriculum comparison](codex-backend.md) adds a matched C#→Elixir
generation run for each backend and normal-user process/failure verification.
The CLI proposal was more precise in this sample; its limitations remain explicit.

Codex implemented two explicit actions after the owner requested a more useful
coach: learning-order changes and practical guidance. The latter adapts one
unfinished exercise into two or three steps with completion evidence. Proposals
are previews until accepted, then saved atomically with optimistic locking.
Completion history, notebooks and estimates are preserved. Changing goals clears
goal-specific adaptations; changing the daily time budget retains them.

## Actual local model checks

Provider: existing local Ollama, Qwen2.5 7B Instruct; no paid inference.
Synthetic profile: C# API/validation-testing experience, Elixir web goal,
functional programming already completed.

| Check | Observed outcome | Elapsed |
|---|---|---:|
| Ordering smoke check | ExUnit placed after Elixir; Phoenix last; completion retained | 11,747 ms |
| Practice smoke check after explicit mode | Order unchanged; ExUnit adapted using C# validation experience, with three practice steps | 9,683 ms |

One earlier practice response also moved ExUnit to the start. Domain validation
rejected it. This prompted an explicit user-selected action: practice mode allows
no moves, ordering mode allows no exercise adaptations, enforced in both schema
and domain validation. These are individual smoke checks, not statistical latency
or quality benchmarks.

In the browser, another real local proposal adapted ExUnit to valid/invalid input
tests. The preview left the original task unchanged. Explicit acceptance saved
the exercise and three steps; reloading retained them and the completed
functional-programming step. The learning studio displayed the same saved task
and completion evidence. The proposal was visually checked in light and dark
themes; the appearance preference was restored afterward. Only a synthetic local
account was changed.

## Azure comparison is still blocked

East US 2 reports quota for GPT-4.1 mini Global Standard and GPT-5.4 mini US Data
Zone Standard. Both deployment attempts failed with error 715-123420, identifying
unusual account activity. Resource creation succeeded, but no model deployed.
The owner approved a Basic support request for account review; it was submitted.
Both AI resources retain disabled public access. No keys were retrieved or paid
model requests made. No Azure model quality comparison is claimed.

After Microsoft clears the restriction, pin the actual model versions, confirm
rates and privacy disclosure, explicitly enable the guarded endpoint and repeat
both smoke checks against the same synthetic profile. Compare adherence,
specificity and latency. The US$5 total owner ceiling and US$4 reservation limit
remain unchanged; every paid attempt consumes its reservation even on failure.

## Automated coverage

184 ExUnit tests passed locally, including malformed/oversized/unknown/completed
adaptations, action-mode separation, cross-account and stale acceptance,
preserved notebooks/progress, goal/time changes, provider failure and budget
concurrency. LiveView tests cover preview, acceptance and studio rendering.
This verifies application invariants, not the correctness of every model answer.

## Release verification

Implementation `174edcf` passed public verify run
[47460517642](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47460517642):
SQLite/PostgreSQL suites, browser assets, avatar/exporter checks and running
production-container database readiness. Image publish run
[47460537198](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47460537198)
succeeded. Azure's selected image was read back as
`ghcr.io/paulstsmith/stackbridge:174edcf74d0e4f80f54874bca85ad4e4dbc6d537`.
The live `/health` returned 204; `/privacy` returned 200 with this release's new
East US 2 disclosure, confirming the new container was serving requests.
The AI resource remained network-disabled. Hosted model success is still
unverified; no production learner data was changed to manufacture a coach test.
