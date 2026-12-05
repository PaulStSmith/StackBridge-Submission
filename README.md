# StackBridge

A guided learning workspace that respects what you already know. Built for Proxify's Go beyond your stack challenge in Elixir.

## Product

First sign-in collects and saves skills, self-assessed levels, experience, a project goal and daily time budget. These stay with the account when goals change. StackBridge identifies gaps, builds an actionable path, tracks progress and lets an LLM coach propose changes without discarding completed work.

The current delivery is local/self-hosted; the former Azure/Neon service and public address are retired. Each learner signs in to a private server-stored workspace. Paths, progress and notebooks follow the account across devices when deployed. Planning and progress remain available if the LLM provider fails.

Every learning step now opens a shared **Learn → Practice → Prove** studio: an attributed resource, the practical exercise, and a persistent private notebook. The searchable library covers all **105 skills**, prioritizing free English material. Sources include full courses, tutorials, books, guides and learning hubs, labeled by format. Provider content opens on its original site; external services, accounts, software and optional labs can have separate costs. See [research and interface decisions](docs/learning-platform.md).

## Development

Requires Elixir 1.17+ and a compatible Erlang/OTP. This workspace was verified with Elixir 1.20.5, OTP 29, Phoenix 1.8.17 and SQLite. No database server or Node installation is needed.

On Windows, from the repository root:

```powershell
.\scripts\mix.ps1 local.hex --force
.\scripts\mix.ps1 setup
.\scripts\mix.ps1 phx.server
```

Open http://localhost:4000. The helper finds the official Windows installation and keeps Hex/Mix state in ignored workspace folders.

Optional local Google, GitHub and Microsoft sign-in use localhost callbacks and server-side environment variables. On this Windows workstation, `phx.server` also loads the ignored, user-encrypted credential file; explicit environment settings take precedence. See [local social sign-in](docs/local-social-sign-in.md) for setup, limitations and verification.

On other platforms, run `cd stack_bridge`, `mix local.hex --force`, `mix setup`, then `mix phx.server`.

Run checks with `.\scripts\mix.ps1 precommit` (or `mix precommit` inside `stack_bridge`). It compiles with warnings as errors, formats code and runs ExUnit. For a non-mutating format check, use `mix format --check-formatted`.

When upgrading an existing checkout, run `.\scripts\mix.ps1 ecto.migrate` (or `mix ecto.migrate`) before restarting. The migrations retain existing data; legacy shared profiles stay unowned rather than being assigned automatically. Sign up and use `/dev/mailbox` for local confirmation email.

### Using the planner

The header's **Appearance** selector offers **System**, **Light** and **Dark**, with blue accents in both palettes. System is the default and follows OS appearance changes automatically. A browser cookie remembers an explicit choice and applies it on the initial response; choose System to resume following the OS.

1. Register or sign in, then choose a goal, enter experience and a daily time budget and build the path.
2. Add skills and proficiency. Skills meeting the target disappear from the gap list.
3. Complete a step and reload: your account retains its progress.
4. Change goals or time budgets. Completed skill IDs remain recorded, even when temporarily outside the current path.
5. Ask the coach for practice guidance or a different learning order. Review its proposed changes and accept or dismiss them.

Use **Customize this goal** to add a learning requirement or restore a skipped one. Each step can be skipped for the current goal without deleting completed work. Added requirements include explicit prerequisites; taxonomy-only additions have a transparent 60-minute baseline exercise. Custom requirements reset when changing goals, while completion history remains. Changing daily minutes preserves an accepted coach order.

For an isolated synthetic workspace, run `.\scripts\demo.ps1` and open http://localhost:4001. It uses an ignored database under `.tools/` and leaves the main development workspace untouched.

### Guided learning

Choose **Start learning** on a path step, or browse **Library** in the header. Learn from the linked provider, try the local challenge, and save your notes and evidence. Reading/practice markers are self-reported and saved with the notebook. **Save & complete step** explicitly saves the notebook and path completion together. Opening a course never automatically marks completion. Notes survive goal changes and are not sent to the coach. StackBridge does not grade code, synchronize provider progress or issue course certificates.

### Project milestones and evidence

The Elixir goal now uses one [support-ticket project](docs/core-walkthrough.md), with concrete behaviors, connected exercises, C# comparisons and small starting actions. Required project checks stay authoritative when a learner accepts model-suggested practice; model evidence is supplementary. The walkthrough records both the real coach's usefulness and its missed requirement, and maps the flow to the hackathon brief.

New accounts complete `/onboarding` before building a path, with an explicit starting-fresh option. Returning learners can review their saved starting point without re-entering skills. Each curated project goal groups requirements into deliverables with observable evidence. New default paths introduce tests with the domain milestone; accepted orders remain intact. Save draft project evidence anytime, then explicitly confirm once its relevant skills are covered or completed. Evidence and skills survive goal changes; reopening a required skill reopens readiness without deleting evidence. This is learner self-assessment, not code grading or certification. See [onboarding and milestones](docs/onboarding-milestones.md).

### Generate a complete project curriculum

Choose **Design my curriculum** on My path. Confirm a destination and observable requirements, review generated milestones, develop their lessons and explicitly accept the full plan. Lessons include actions, checks, a bridge from your existing knowledge and reviewed resource links, with independent notes/evidence and progress. Existing skill completion and notebooks stay intact; replaced curricula remain archived. See [staged curriculum generation](docs/staged-curriculum.md) for setup, the real C# → Elixir run and the model's remaining teaching limitations.

### LLM coach

The default endpoint is local Ollama at `http://localhost:11434/v1/chat/completions`, using **Qwen2.5 7B Instruct**. Install/run Ollama and download the model, or point the service at an existing provider supporting JSON-schema outputs. No paid account is required for local inference.

```powershell
ollama pull qwen2.5:7b-instruct
```

Keep Ollama running when using the coach. On Windows the installed app owns the local server; don't also start a second `ollama serve` process on the same port. This model downloads about 4.7 GB and runs on the verified RTX 4060. Cold starts can take longer than warm requests.

The real-model smoke check uses synthetic data without modifying saved profiles:

```powershell
.\scripts\mix.ps1 stackbridge.coach.check
.\scripts\mix.ps1 stackbridge.coach.check --practice
```

These checks verify a concrete positional request and an adapted exercise with smaller practice steps, preserving completed work. They use synthetic profiles; normal tests do not require Ollama. See [coach evaluation](docs/coach-evaluation.md) for measured local results and the unresolved Azure account-review block.

For a teaching-focused comparison, run `.\scripts\mix.ps1 stackbridge.coach.compare qwen2.5:7b-instruct qwen3:8b qwen3:14b` after downloading those local models. It compares actual title-validation, ExUnit and persistence exercises twice per model without saving learner data. See [local model comparison](docs/local-model-comparison.md) for the full responses, hardware costs and human assessment; reordering is not used as a teaching benchmark.

Set these environment variables before starting the server:

- `STACKBRIDGE_LLM_URL`: full chat-completions endpoint.
- `STACKBRIDGE_LLM_MODEL`: model name available on that endpoint.
- `STACKBRIDGE_LLM_API_KEY`: optional provider key; never put it in source or logs.
- `STACKBRIDGE_LLM_TIMEOUT_MS`: bounded response timeout, default `60000`.
- `STACKBRIDGE_LLM_REASONING_EFFORT`: defaults to `none` for loopback endpoints; unset by default for remote providers. Set to an empty string to omit the field.

Alternatively, use the installed **Codex CLI** under your normal signed-in Windows user (no administrator elevation):

```powershell
codex login status
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
.\scripts\mix.ps1 phx.server
```

This opt-in development backend runs the CLI without its command sandbox, as requested by the project owner, with shell tools/integrations disabled and disposable working directories. It sends the same bounded generation context to OpenAI using your Codex account allowance; it is **not offline inference or covered by the Azure dollar ledger**. Model access depends on your account. It requires the verified CLI 0.147.0 flags; `STACKBRIDGE_CODEX_EXECUTABLE` optionally sets its native executable path and `STACKBRIDGE_CODEX_TIMEOUT_MS` defaults to `120000`. No CLI installer or sign-in UI is built into StackBridge. CLI output is byte-bounded; HTTP's 600-token generation limit does not apply to Codex. See [setup, failure checks and curriculum comparison](docs/codex-backend.md).

The coach receives experience, goal, request, time budget and current step names/levels/completion; notebooks are excluded. Keys remain server-side. **Practice guidance** proposes one unfinished exercise, two or three concrete practice steps and observable completion evidence without reordering. **Learning order** proposes up to eight known-ID moves while keeping accepted exercises intact. Pure domain validation bounds text, preserves membership/completion and checks prerequisites. Nothing is saved until explicit acceptance; a single revision-checked write persists accepted changes. HTTP output is limited to 600 tokens; the optional CLI uses the byte/time bounds documented above. Invalid responses, stale proposals and provider failures leave the plan intact. Review the content: structural validation cannot guarantee instructional quality or correct interpretation of a request. Remote inference remains disabled; cloud hosting was retired at the owner's request; its lifetime spending guard is documented in [Azure AI setup](docs/azure-ai.md).

### Current scope and next work

Implemented: three curated goals, the supplied taxonomy plus five explicit Elixir skills, editable learning requirements, proficiency gaps, estimated sessions, persisted progress, and asynchronous coach proposals.

Email-link authentication supports optional passwords and configured Google, GitHub and Microsoft sign-in. Learning reads and writes enforce account ownership. Development uses SQLite and production uses PostgreSQL; the container, release migration command, SMTP configuration and health check are prepared. See [deployment and provider setup](docs/deployment.md) before hosting. Cloud hosting was retired at the owner's request. Run locally with SQLite, the development mailbox and Ollama; see [cloud retirement](docs/cloud-retirement.md). Qwen2.5 7B Instruct is verified through real-model smoke checks and browser preview, acceptance and reload with completion preserved. Normal automated tests use explicit test doubles; run the opt-in check above for real inference. See `docs/verification.md` for evidence, `docs/submission-audit.md` for checklist status and `evidence/README.md` for the sanitized session export policy. The final screen recording and submission form remain to be completed; no hosted service is required.

## Challenge evidence

- Official requirements and skill graph: `starter-kit/`.
- Decisions recorded as made: `.worklog/README.md`.
- Agent configuration: `AGENTS.md`.
- Preserve all commits; no squash, rebase or force-push.
- Every implementation commit carries relevant `Decision: Dn` trailers.
- Deadline: December 9, 2026 at 09:00 CET (05:00 São Paulo).
