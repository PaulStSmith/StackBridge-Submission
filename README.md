# StackBridge

A guided learning workspace that respects what you already know. Built for Proxify's Go beyond your stack challenge in Elixir.

Start with your skills and experience, choose a project objective, and learn by building it. Codex CLI can read an uploaded resume, develop a sequential project curriculum, and review submitted code. Every generated plan requires your acceptance; failures leave saved work available.

The approved [2:54 demo](docs/demo-recording.md) shows profile import, gap customization, a project curriculum, progress retained after a path change, and CLI review failure followed by a successful retry. Watch [Proxify Hackathon - Go Beyond](https://youtu.be/BG9n8iLvT5U) on YouTube. The owner reported submitting the challenge form on December 8, 2026.

## Product

First sign-in collects and saves skills, self-assessed levels, experience, a project goal and daily time budget. These stay with the account when goals change. StackBridge identifies gaps, builds an actionable path, tracks progress and lets an LLM coach propose changes without discarding completed work.

The current delivery runs locally with SQLite. Each learner signs in to a private server-stored workspace. Paths, progress and notebooks are stored separately for each account. Planning and progress remain available if the LLM provider fails.

Every learning step now opens a shared **Learn → Practice → Prove** studio: an attributed resource, the practical exercise, and a persistent private notebook. The searchable library covers all **105 skills**, prioritizing free English material. Sources include full courses, tutorials, books, guides and learning hubs, labeled by format. Provider content opens on its original site; external services, accounts, software and optional labs can have separate costs. See [research and interface decisions](docs/learning-platform.md).

## Development

System prerequisites: **Git, Python 3.10+ (with pip/venv), Elixir 1.17+ and compatible Erlang/OTP**. Install the runtimes using the [official Elixir instructions](https://elixir-lang.org/install/) and [Python downloads](https://www.python.org/downloads/), then open a new terminal. Linux installations may also need their distribution's `python3-venv` and compiler/build-tool packages for native Hex dependencies. This workspace was verified with Elixir 1.20.5, OTP 29, Phoenix 1.8.17 and SQLite. No database server, Node installation or Ollama model is needed for the default Codex workflow.

From the repository root, install all application dependencies:

```powershell
python scripts/setup.py
python scripts/run.py
```

On macOS/Linux, use `python3` for both commands. Setup checks system prerequisites, creates an ignored `.tools/python` virtual environment, installs pinned `pypdf`, reuses an existing Codex CLI (including `STACKBRIDGE_CODEX_EXECUTABLE`) or downloads the pinned native CLI 0.147.0 into `.tools/codex` with SHA-256 verification, installs Hex/Rebar and Mix dependencies, migrates SQLite and builds the assets. It does not install OS runtimes, change permanent PATH, create provider registrations or copy credentials. Windows/macOS/Linux x64 and ARM64 native CLI packages are supported. Existing CLI versions are reported and reused; 0.147.0 is the adapter's verified version.

Resume extraction, onboarding curriculum generation and code review require **your own signed-in Codex CLI account**, even when the separate path coach uses Ollama. If sign-in is missing, setup exits with status 2 after installing the app and prints the CLI login command. Complete `codex login` (use the printed local executable path if it was downloaded), then rerun setup. Setup checks sign-in without running inference; it cannot guarantee model access or available account allowance. The launcher selects the setup environment and defaults the coach to Codex while preserving an explicitly configured backend. `--core-only` skips CLI installation/sign-in checks for profile/path/notebook use without AI.

Open **http://localhost:4000**, register with an email address, then open **http://localhost:4000/dev/mailbox** to follow the development email link. Local email is not delivered to your inbox. Social login is optional and **not configured by installation**: supply your own Google/GitHub/Microsoft app credentials and exact localhost callbacks using [these instructions](docs/local-social-sign-in.md#fresh-install). No OAuth secret is distributed in the public repository.

### Codex CLI setup

`python scripts/setup.py` reuses your existing CLI or installs the verified native version locally. Complete **your own CLI sign-in**, then rerun setup and start the app. If setup installed the local Windows binary, run:

```powershell
& ./.tools/codex/codex.exe login
& ./.tools/codex/codex.exe login status
python scripts/setup.py
python scripts/run.py
```

If setup reused a CLI already on PATH, use `codex login` and `codex login status` instead. On macOS/Linux, the downloaded executable is `./.tools/codex/codex`; use `python3` for setup/startup. Follow the browser flow using your own account with Codex access. A desktop or website sign-in alone does not establish that the CLI is authenticated. See the [complete Codex setup guide](docs/codex-backend.md#installation-and-sign-in) for model/path/timeout settings, an alternative device-code login, verification and troubleshooting.

### Optional social-login setup

After installing, follow the [social-login installation guide](docs/local-social-sign-in.md#fresh-install): register a Google, GitHub or Microsoft web app, add its exact `http://localhost:4000/auth/<provider>/callback` address, enter its credentials using the documented terminal prompts, then restart StackBridge. The guide includes provider-specific steps, Windows encrypted storage, macOS/Linux environment configuration, account linking and troubleshooting. Configure only the providers you want; email-link login through `/dev/mailbox` remains available without them. Merely creating a `.env` file does not configure the application.

### Lower-level Mix commands

For Mix-only setup (does not install Python dependencies or Codex CLI), on Windows:

On Windows, from the repository root:

```powershell
.\scripts\mix.ps1 local.hex --force
.\scripts\mix.ps1 setup
.\scripts\mix.ps1 phx.server
```

For direct Phoenix hosting and automatic startup under your Windows user, see [local server setup](docs/local-server.md). It uses the same localhost address, Google callback and existing SQLite data.

Open http://localhost:4000. The helper finds the official Windows installation and keeps Hex/Mix state in ignored workspace folders.

Optional local Google, GitHub and Microsoft sign-in use localhost callbacks and server-side environment variables. On this Windows workstation, `phx.server` also loads the ignored, user-encrypted credential file; explicit environment settings take precedence. See [local social sign-in](docs/local-social-sign-in.md) for setup, limitations and verification.

On other platforms, the lower-level equivalent is `cd stack_bridge`, `mix local.hex --force`, `mix local.rebar --force`, `mix setup`, then `mix phx.server`. Prefer the Python setup/launcher above for PDF and CLI dependency discovery.

Run checks with `.\scripts\mix.ps1 precommit` (or `mix precommit` inside `stack_bridge`). It compiles with warnings as errors, formats code and runs ExUnit. For a non-mutating format check, use `mix format --check-formatted`.

When upgrading an existing checkout, run `.\scripts\mix.ps1 ecto.migrate` (or `mix ecto.migrate`) before restarting. The migrations retain existing data; legacy shared profiles stay unowned rather than being assigned automatically. Sign up and use `/dev/mailbox` for local confirmation email.

### Using the planner

The header's **Appearance** selector offers **System**, **Light** and **Dark**, with blue accents in both palettes. System is the default and follows OS appearance changes automatically. A browser cookie remembers an explicit choice and applies it on the initial response; choose System to resume following the OS.

1. Register or sign in, review your skills, optional experience, project goal and daily time budget, then choose **Let’s start learning**. Codex CLI generates milestones and step-by-step lessons automatically; review and accept the curriculum before using it. Generation failures retain saved work and offer an explicit retry.
2. Add skills and proficiency. Skills meeting the target disappear from the gap list.
3. Complete a step and reload: your account retains its progress.
4. Change goals or time budgets. Completed skill IDs remain recorded, even when temporarily outside the current path.
5. Ask the coach for practice guidance or a different learning order. Review its proposed changes and accept or dismiss them.

Use **Customize this goal** to add a learning requirement or restore a skipped one. Each step can be skipped for the current goal without deleting completed work. Added requirements include explicit prerequisites; taxonomy-only additions have a transparent 60-minute baseline exercise. Custom requirements reset when changing goals, while completion history remains. Changing daily minutes preserves an accepted coach order.

For an isolated synthetic workspace, run `.\scripts\demo.ps1` and open http://localhost:4001. It uses an ignored database under `.tools/` and leaves the main development workspace untouched.

### Guided learning

Choose **Start learning** on a path step, or browse **Library** in the header. Learn from the linked provider, try the local challenge, and save your notes and evidence. Reading/practice markers are self-reported and saved with the notebook. **Save & complete step** explicitly saves the notebook and path completion together. Opening a course never automatically marks completion. Notes survive goal changes and are not sent to the coach. StackBridge does not execute learner code, synchronize provider progress or issue course certificates. Optional CLI code reviews provide static feedback, not verified test results or certification.

### Project milestones and evidence

The Elixir goal now uses one [support-ticket project](docs/core-walkthrough.md), with concrete behaviors, connected exercises, C# comparisons and small starting actions. Required project checks stay authoritative when a learner accepts model-suggested practice; model evidence is supplementary. The walkthrough records both the real coach's usefulness and its missed requirement, and maps the flow to the hackathon brief.

New accounts complete `/onboarding` before building a path, with an explicit starting-fresh option. Returning learners can review their saved starting point without re-entering skills. Each curated project goal groups requirements into deliverables with observable evidence. New default paths introduce tests with the domain milestone; accepted orders remain intact. Save draft project evidence anytime, then explicitly confirm once its relevant skills are covered or completed. Evidence and skills survive goal changes; reopening a required skill reopens readiness without deleting evidence. This is learner self-assessment, not code grading or certification. See [onboarding and milestones](docs/onboarding-milestones.md).

### Generate a complete project curriculum

Onboarding’s **Let’s start learning** saves your starting point and generates a full curriculum using Codex CLI. It sends your saved skills, proficiency, experience, daily availability and the selected project objective with its observable requirements, excluding notebooks and private evidence. Each bounded stage is validated before the next begins, and the full proposal requires acceptance. Normal reloads do not restart generation. Alternatively, choose **Design my curriculum** on My path. Confirm a destination and observable requirements, review generated milestones, develop their lessons and explicitly accept the full plan. CLI chooses the necessary lessons for sequential program-development steps. Lessons include teaching explanations/examples, a cumulative program deliverable, actions, checks, a bridge from existing knowledge and reviewed resource links. Save notes anytime and demonstrate earlier lessons before completing later ones. Submit source and tests for CLI code reviews during development and a final review after all lessons are demonstrated. Findings include priorities, source locations where available, confidence and requirement coverage; explicitly saved reviews persist separately from progress. Reviews inspect supplied text without executing code. Source submission is currently limited to 16 KB; missing project context stays uncertain. Existing skill completion and notebooks stay intact; replaced curricula remain archived. See [staged curriculum generation](docs/staged-curriculum.md) for setup, the real C# → Elixir run and the model's remaining teaching limitations.

### LLM coach

The recommended `python scripts/run.py` launcher defaults the coach to **Codex CLI**, unless `STACKBRIDGE_LLM_BACKEND` is explicitly set. Direct Mix startup retains the HTTP/Ollama default. For the optional HTTP coach, the default endpoint is local Ollama at `http://localhost:11434/v1/chat/completions`, using **Qwen2.5 7B Instruct**. Install/run Ollama and download the model, or point the service at an existing provider supporting JSON-schema outputs. No paid account is required for local inference. Resume extraction, generated curricula and code reviews still require Codex CLI.

```powershell
ollama pull qwen2.5:7b-instruct
$env:STACKBRIDGE_LLM_BACKEND = 'http'
python scripts/run.py
```

Keep Ollama running when using the coach. On Windows the installed app owns the local server; don't also start a second `ollama serve` process on the same port. This model downloads about 4.7 GB and runs on the verified RTX 4060. Cold starts can take longer than warm requests.

The real-model smoke check uses synthetic data without modifying saved profiles:

```powershell
.\scripts\mix.ps1 stackbridge.coach.check
.\scripts\mix.ps1 stackbridge.coach.check --practice
```

These checks verify a concrete positional request and an adapted exercise with smaller practice steps, preserving completed work. They use synthetic profiles; normal tests do not require Ollama. See [coach evaluation](docs/coach-evaluation.md) for measured local results.

For a teaching-focused comparison, run `.\scripts\mix.ps1 stackbridge.coach.compare qwen2.5:7b-instruct qwen3:8b qwen3:14b` after downloading those local models. It compares actual title-validation, ExUnit and persistence exercises twice per model without saving learner data. See [local model comparison](docs/local-model-comparison.md) for the full responses, hardware costs and human assessment; reordering is not used as a teaching benchmark.

Set these environment variables before starting the server:

- `STACKBRIDGE_LLM_URL`: full chat-completions endpoint.
- `STACKBRIDGE_LLM_MODEL`: model name available on that endpoint.
- `STACKBRIDGE_LLM_API_KEY`: optional provider key; never put it in source or logs.
- `STACKBRIDGE_LLM_TIMEOUT_MS`: bounded response timeout, default `60000`.
- `STACKBRIDGE_LLM_REASONING_EFFORT`: defaults to `none` for loopback endpoints; unset by default for remote providers. Set to an empty string to omit the field.

To select **Codex CLI** explicitly under your normal signed-in Windows user (no administrator elevation):

```powershell
codex login status
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
.\scripts\mix.ps1 phx.server
```

This development backend runs the CLI without its command sandbox, as requested by the project owner, with shell tools/integrations disabled and disposable working directories. It sends the same bounded generation context to OpenAI using your Codex account allowance; it is **not offline inference or covered by the HTTP spending ledger**. Model access depends on your account. It requires the verified CLI 0.147.0 flags; `STACKBRIDGE_CODEX_EXECUTABLE` optionally sets its native executable path and `STACKBRIDGE_CODEX_TIMEOUT_MS` defaults to `120000`. The setup script installs a missing CLI; sign-in takes place through the CLI, outside the web app. CLI output is byte-bounded; HTTP's 600-token generation limit does not apply to Codex. See [setup, failure checks and curriculum comparison](docs/codex-backend.md).

The coach receives experience, goal, request, time budget and current step names/levels/completion; notebooks are excluded. Keys remain server-side. **Practice guidance** proposes one unfinished exercise, two or three concrete practice steps and observable completion evidence without reordering. **Learning order** proposes up to eight known-ID moves while keeping accepted exercises intact. Pure domain validation bounds text, preserves membership/completion and checks prerequisites. Nothing is saved until explicit acceptance; a single revision-checked write persists accepted changes. HTTP output is limited to 600 tokens; the optional CLI uses the byte/time bounds documented above. Invalid responses, stale proposals and provider failures leave the plan intact. Review the content: structural validation cannot guarantee instructional quality or correct interpretation of a request. Paid HTTP inference remains disabled; Codex uses the signed-in account allowance.

### Progress and teaching boundaries

The deterministic skill foundation on My path and generated curriculum lessons have separate progress records. A completed skill does not automatically complete generated lessons. Goal changes preserve skill completion and archive accepted curricula by goal; changing requirements updates the foundation without silently rewriting an accepted curriculum.

Generated teaching needs review. The recorded curriculum selected 3–100 title characters while the curated ticket exercise specifies 1–120; the starting curriculum brief currently carries broad milestone requirements rather than every detailed project boundary. Reconcile those details before treating the generated plan as the project contract. This limitation is not hidden by structural validation or passing application tests.

### Current scope and next work

Implemented: three curated goals, the supplied taxonomy plus five explicit Elixir skills, editable learning requirements, proficiency gaps, estimated sessions, persisted progress, and asynchronous coach proposals.

Email-link authentication supports optional passwords and configured Google, GitHub and Microsoft sign-in. Learning reads and writes enforce account ownership. Run locally with SQLite and the development mailbox; optional social sign-in is documented in [local social sign-in](docs/local-social-sign-in.md). Choose Ollama or the opt-in Codex CLI backend. Qwen2.5 7B Instruct is verified through real-model smoke checks and browser preview, acceptance and reload with completion preserved. Normal automated tests use explicit test doubles; run the opt-in check above for real inference. See `docs/verification.md` for evidence, `docs/submission-audit.md` for checklist status and `evidence/README.md` for the sanitized session export policy. The approved [local narrated demo](docs/demo-recording.md) is 174.01 seconds at 1080p, with 1.2× narration. The owner supplied the [YouTube demo](https://youtu.be/BG9n8iLvT5U); the owner reported submitting the challenge form on December 8, 2026. No hosted application service is required.

## Challenge evidence

- Recorded demo: [export verification and remaining delivery steps](docs/demo-recording.md).
- Presenter guides: [complete product walkthrough](docs/demo-script.md), [three-minute demo cut](docs/demo-short-script.md) and [clean TTS narration](docs/demo-narration.txt).
- Official requirements and skill graph: `starter-kit/`.
- Decisions recorded as made: `.worklog/README.md`.
- Agent configuration: `AGENTS.md`.
- Preserve all commits; no squash, rebase or force-push.
- Every implementation commit carries relevant `Decision: Dn` trailers.
- Deadline: December 9, 2026 at 09:00 CET (05:00 São Paulo).
