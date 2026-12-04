# Verification — first implementation

Verified on December 4, 2026 with Elixir 1.20.5 / Erlang OTP 29 on Windows.

## Automated

- `scripts/mix.ps1 precommit`: passed; 18 tests.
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

## Outstanding

- Real model response and end-to-end acceptance; automated success tests use test doubles, not a live LLM.
- Narrow-screen visual verification and keyboard-only review.
- Export and sanitize coding sessions before submission.
- Publish the code repository and record the demo video.
