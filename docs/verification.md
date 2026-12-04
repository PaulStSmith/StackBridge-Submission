# Verification — first implementation

Verified on December 4, 2026 with Elixir 1.20.5 / Erlang OTP 29 on Windows.

## Automated

- `scripts/mix.ps1 precommit`: passed; 20 tests, including real-model boundary and move-execution regressions.
- `scripts/mix.ps1 format --check-formatted`: passed.
- `scripts/mix.ps1 assets.build`: passed.
- `git diff --check`: passed.

The checks cover proficiency gaps and estimates, fully covered goals, progress retained across goal changes, persistence and reloads, invalid profile values, clearing experience, optimistic locking, malformed or failed provider responses, step-ID validation, explicit prerequisite ordering, preview/acceptance and stale-proposal rejection.

## Browser

Checked in Edge against the running localhost application:

- Save an experience profile and build a path.
- Add Git proficiency and see the corresponding gap disappear.
- Complete functional programming and see the remaining estimate and next step change.
- Reload and recover the saved profile, skill and completion.
- Ask the unavailable local provider for a proposal: see a recoverable error with the path still present.
- Inspect the desktop layout visually.

The development database contains synthetic example data from this smoke test and is ignored by Git.

## Real-model verification — December 4

- Installed official Ollama 0.40.21 and Qwen2.5 7B Instruct (`845dbda0ea48`) locally.
- Real inference runs on the RTX 4060. No paid API credentials are needed.
- `scripts/mix.ps1 stackbridge.coach.check` calls the actual configured HTTP endpoint with synthetic data, verifies the requested positional changes and checks completion preservation without saving a profile.
- A successful warm move-based smoke check took 1,790 ms. This is one measurement, not a latency guarantee; initial model loads take longer.
- Browser: requested ExUnit immediately after Elixir and Phoenix last. The model proposed moves, the app computed `functional, elixir, exunit, ecto, phoenix`, and the preview showed the original path unchanged until acceptance.
- Accepted the proposal, then reloaded. The new order persisted, functional programming remained completed, and Elixir remained the next unfinished step.
- Earlier permutation-only outputs sometimes claimed the requested order but supplied another. Rejected them without saving; replaced that contract with bounded explicit moves and deterministic list manipulation.
- Structured outputs constrain shape and IDs; the domain additionally rejects invalid anchors and prerequisite violations. Natural-language interpretation can still be imperfect, so acceptance remains explicit.

## Appearance verification — December 4

- Visually checked both blue light/dark palettes in Edge.
- Light and Dark overrides survived reloads and were rendered as the initial HTML preference.
- The selector retained Dark through a LiveView progress update; the temporary synthetic progress change was then restored.
- System mode reported `light dark`, matched the current dark OS preference and rendered the dark blue action color. Native CSS handles subsequent OS preference changes without a JavaScript media listener.
- Left the preview in System mode.

## Remaining submission work

- Narrow-screen visual verification and keyboard-only review.
- Export and sanitize coding sessions before submission.
- Publish the code repository and record the demo video.
