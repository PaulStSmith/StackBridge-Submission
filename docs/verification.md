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

## Codex browser rehearsal — December 5

Started the app on port 4000 with the Codex backend and GPT-5.6 Sol under the
normal Windows user; the launch check reported Administrator token False.
A new synthetic account declared C# level 3, Git level 2, C#/xUnit/EF Core
experience and 30 minutes/day. Existing personal/demo accounts were untouched.

Through the browser, confirmed the ticket-project brief, generated the outline,
reviewed and developed each of four milestones, and explicitly accepted the
complete curriculum. Observed model waiting totaled about 45 seconds, excluding
human review. Stages covered immutable domain rules, ExUnit, Ecto/SQLite and
LiveView. Nothing was accepted automatically.

Saved explicitly labeled rehearsal notes/evidence and exercised one lesson's
completion control. After reload, the UI retained both text fields, showed 1/4
lessons, 90 remaining minutes and ExUnit next. This tests UI persistence; no
learner code ran and the rehearsal evidence does not claim mastery. The original
Elixir skill notebook and functional completion remained intact (1/5 foundation
steps). Accepted layout was inspected in light/dark; System was restored.

The live browser was left on the accepted curriculum. No recording was started.
Lessons remain compact checklists with resource links; the model's 120-minute
estimate is optimistic rather than an independently validated learning duration.
This rehearsal did not inject a new provider failure; automated CLI failure and
saved-work preservation results remain those of the 203-test baseline above.

## Final story verification — December 7

The owner-approved revised [demo](demo-recording.md) is 174.010703 seconds at 1920 × 1080, with AAC narration generated at +20% (1.2×). It decoded fully without reported errors. Scene frames were checked for the new gap customization, retained completion after removing a requirement/reload, and real CLI review failure followed by explicit retry and a new successful result. The normal local task was restored and health returned 204. Sample notes/completion/source are disclosed as demonstration data, not executed learner tests or mastery.

The direct local server uses the installed Python interpreter with `pypdf`; real PDF onboarding returned 17 skills and an experience summary after the stale server process was replaced. Google sign-in and the post-reset onboarding flow worked. Both application compilation with warnings as errors and formatting checks passed; the latest full suite passed 224 tests. Session-export sanitizer tests passed separately.

## Fresh local setup verification — December 8

The owner requested a complete local installation path and clarification of social sign-in. Added `python scripts/setup.py` and `python scripts/run.py` (`python3` on macOS/Linux). Git, Python 3.10+ and compatible Elixir/Erlang remain system prerequisites; setup installs application dependencies and reports missing runtimes or unsigned-in Codex explicitly.

- Copied the source to an ignored isolated directory without existing dependencies, SQLite data or the owner's OAuth vault. Setup installed pinned `pypdf` in a new virtual environment, downloaded Hex/Rebar and Mix dependencies, compiled the application, created SQLite with all 13 migrations and built Tailwind/esbuild assets. Setup reused the installed CLI and checked existing sign-in without inference.
- Separately exercised the missing-CLI download routine: the official Windows x64 CLI 0.147.0 archive matched its pinned SHA-256, extracted successfully and reported its version. Other supported OS/CPU asset digests were obtained from the official release metadata; those platforms were not executed here.
- Launched the copied app with the new foreground launcher on temporary port 4199, with OAuth environment settings removed. Health returned 204; sign-in, registration, development mailbox and both asset bundles returned 200. No social-login links appeared without credentials. The smoke backend was stopped. No working-app database or credential vault was copied or changed.
- A synthetic PDF extracted its expected text using the installed isolated interpreter and the application's real extraction script. No real resume or model request was used.
- Six installer regression checks passed: runtime isolation, missing-prerequisite failure, checksum rejection preserving an existing binary, constrained archive extraction, missing-sign-in status and core-only behavior.
- Formatting and warnings-as-errors compilation passed. The full required `precommit` run passed all 224 ExUnit tests outside the restricted Windows process sandbox; the initial sandboxed run timed out in its native child-process cancellation check after Windows rejected process inspection.

Fresh installation does not register OAuth apps or distribute credentials. Email-link login uses `/dev/mailbox`; enabling social sign-in requires the evaluator's own provider settings and exact localhost callbacks. No new live OAuth flow or inference request was performed during this installation check.

## Remaining submission work

The owner supplied the [YouTube demo](https://youtu.be/BG9n8iLvT5U). The form was filled, saved and reviewed at 100% completeness, with repository/video links, Elixir and supporting evidence links. The owner then reported submitting on December 8, 2026; the receipt and hosted playback have not been independently inspected. The separate skill/lesson progress and recorded generated-versus-curated title-boundary discrepancy remain documented limitations.
