# Local verification

Current recorded implementation baseline: December 5, 2026, commit `49d86c4`.
The documentation cleanup does not change application behavior. Earlier detailed
verification and retired deployment records remain available in git history.

## Automated checks

- All **203 ExUnit tests** passed on Windows with Elixir 1.20.5 / Erlang OTP 29.
- `scripts/mix.ps1 format --check-formatted` passed.
- `scripts/mix.ps1 compile --warnings-as-errors` passed.
- Native CLI lifecycle tests ran under the normal Windows user without administrator elevation.

Coverage includes profile/account isolation, email/password/social-link boundaries,
malformed provider output, failed inference, explicit acceptance, stale proposals,
progress across goal changes, persistence and notebook retention. Curriculum tests
exercise the whole brief/outline/lesson/review/acceptance flow and archived plans.
CLI tests exercise direct arguments, environment filtering, native exits,
timeouts, output limits and child cancellation. Failed generation retains saved
curricula, original and lesson notebooks, completion and reviewed draft stages.

Run checks from the repository root, each as its own command:

```powershell
.\scripts\mix.ps1 format --check-formatted
.\scripts\mix.ps1 compile --warnings-as-errors
.\scripts\mix.ps1 test
```

The Windows helper exits its invoking shell. Native process tests need ordinary
user execution rather than an execution sandbox; no administrator token is needed.

## Real-model checks

The C# to Elixir ticket-project comparison uses synthetic context, not personal
accounts or notebook text. Final Codex CLI generation produced four lessons in
46115 ms; Ollama Qwen3 8B produced five in 39842 ms. Both passed domain review
and a rolled-back database check of acceptance, saved lesson notes/completion,
and retained original skill completion/notebook. No synthetic account remains
from these checks. These are individual measurements, not latency guarantees.

A separate real Codex practice call retained order and completed work. Earlier
Qwen2.5 checks verified order proposals and practice adaptation through the real
local endpoint. See [coach evaluation](coach-evaluation.md),
[staged curricula](staged-curriculum.md) and the
[Codex/Ollama comparison](codex-backend.md) for outputs and limitations.
Structural validation does not prove teaching quality; acceptance remains explicit.

## Recorded local browser checks

- Profile, skills, path changes, completion and notebooks survived reload/sign-in.
- Unavailable inference showed a recoverable error while saved work remained usable.
- Library/studio breadcrumbs, search and private notebook boundaries were checked.
- Light/dark overrides and System appearance were checked; System was restored.
- Mobile library/studio layouts showed no horizontal overflow at 390 × 844.
- Synthetic avatar crop/name save, dropdown keyboard handling, immediate source
  switching and optional password form behavior were checked in both themes.
- Generated lessons, notes/evidence and completion survived reload while the
  synthetic learner's original skill notebook/completion stayed intact.

These browser observations come from the feature verification runs, not a fresh
browser run during this documentation cleanup. Local OAuth configuration and
provider verification are documented in [local social sign-in](local-social-sign-in.md).

## Remaining submission work

Record and host the screen-only demo under three minutes, showing the five core
capabilities plus real model success and recoverable failure. Insert the demo URL
and submit the prepared form. No completed recording or submission is claimed.
