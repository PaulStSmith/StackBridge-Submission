# StackBridge

A guided learning workspace that respects what you already know. Built for Proxify's Go beyond your stack challenge in Elixir.

## Product

Enter skills, levels, experience, a goal and daily time budget. StackBridge identifies gaps, builds an actionable path, tracks progress and lets an LLM coach propose changes without discarding completed work.

Each learner signs in to a private server-stored workspace. Paths, progress and notebooks follow the account across devices when deployed. Planning and progress remain available if the LLM provider fails.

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

On other platforms, run `cd stack_bridge`, `mix local.hex --force`, `mix setup`, then `mix phx.server`.

Run checks with `.\scripts\mix.ps1 precommit` (or `mix precommit` inside `stack_bridge`). It compiles with warnings as errors, formats code and runs ExUnit. For a non-mutating format check, use `mix format --check-formatted`.

When upgrading an existing checkout, run `.\scripts\mix.ps1 ecto.migrate` (or `mix ecto.migrate`) before restarting. The migrations retain existing data; legacy shared profiles stay unowned rather than being assigned automatically. Sign up and use `/dev/mailbox` for local confirmation email.

### Using the planner

The header's **Appearance** selector offers **System**, **Light** and **Dark**, with blue accents in both palettes. System is the default and follows OS appearance changes automatically. A browser cookie remembers an explicit choice and applies it on the initial response; choose System to resume following the OS.

1. Register or sign in, then choose a goal, enter experience and a daily time budget and build the path.
2. Add skills and proficiency. Skills meeting the target disappear from the gap list.
3. Complete a step and reload: your account retains its progress.
4. Change goals or time budgets. Completed skill IDs remain recorded, even when temporarily outside the current path.
5. Ask the coach for a different emphasis. Inspect its proposed order and accept or dismiss it.

Use **Customize this goal** to add a learning requirement or restore a skipped one. Each step can be skipped for the current goal without deleting completed work. Added requirements include explicit prerequisites; taxonomy-only additions have a transparent 60-minute baseline exercise. Custom requirements reset when changing goals, while completion history remains. Changing daily minutes preserves an accepted coach order.

For an isolated synthetic workspace, run `.\scripts\demo.ps1` and open http://localhost:4001. It uses an ignored database under `.tools/` and leaves the main development workspace untouched.

### Guided learning

Choose **Start learning** on a path step, or browse **Library** in the header. Learn from the linked provider, try the local challenge, and save your notes and evidence. Reading/practice markers are self-reported and saved with the notebook. **Save & complete step** explicitly saves the notebook and path completion together. Opening a course never automatically marks completion. Notes survive goal changes and are not sent to the coach. StackBridge does not grade code, synchronize provider progress or issue course certificates.

### LLM coach

The default endpoint is local Ollama at `http://localhost:11434/v1/chat/completions`, using **Qwen2.5 7B Instruct**. Install/run Ollama and download the model, or point the service at an existing provider supporting JSON-schema outputs. No paid account is required for local inference.

```powershell
ollama pull qwen2.5:7b-instruct
```

Keep Ollama running when using the coach. On Windows the installed app owns the local server; don't also start a second `ollama serve` process on the same port. This model downloads about 4.7 GB and runs on the verified RTX 4060. Cold starts can take longer than warm requests.

The real-model smoke check uses synthetic data without modifying saved profiles:

```powershell
.\scripts\mix.ps1 stackbridge.coach.check
```

It checks that the model returns a valid changed order, follows a concrete positional request, and preserves completed work. This is an opt-in integration check; normal tests do not require Ollama.

Set these environment variables before starting the server:

- `STACKBRIDGE_LLM_URL`: full chat-completions endpoint.
- `STACKBRIDGE_LLM_MODEL`: model name available on that endpoint.
- `STACKBRIDGE_LLM_API_KEY`: optional provider key; never put it in source or logs.
- `STACKBRIDGE_LLM_TIMEOUT_MS`: bounded response timeout, default `60000`.
- `STACKBRIDGE_LLM_REASONING_EFFORT`: defaults to `none` for loopback endpoints; unset by default for remote providers. Set to an empty string to omit the field.

The coach receives the experience text, request, time budget and current step names/completion. A remote endpoint sends this content to that provider. Keys remain server-side. The provider must support JSON-schema structured outputs. The model returns a short explanation and up to eight explicit moves (after a known step, to the start, or to the end). A pure Elixir executor computes the final order, preserves every step and validates prerequisites. Output is limited to 600 tokens. Requests time out; invalid responses and provider failures leave the existing plan intact. Proposals require acceptance, and stale proposals are rejected. Inspect the proposed order: structural validation cannot guarantee that an LLM understood every natural-language preference.

### Current scope and next work

Implemented: three curated goals, the supplied taxonomy plus five explicit Elixir skills, editable learning requirements, proficiency gaps, estimated sessions, persisted progress, and asynchronous coach proposals.

Email-link authentication supports optional passwords and configured Google, GitHub and Microsoft sign-in. Learning reads and writes enforce account ownership. Development uses SQLite and production uses PostgreSQL; the container, release migration command, SMTP configuration and health check are prepared. See [deployment and provider setup](docs/deployment.md) before hosting. Live hosting, email delivery and real social callbacks still need configuration and verification. Qwen2.5 7B Instruct is verified through real-model smoke checks and browser preview, acceptance and reload with completion preserved. Normal automated tests use explicit test doubles; run the opt-in check above for real inference. See `docs/verification.md` for evidence, `docs/submission-audit.md` for checklist status and `evidence/README.md` for the sanitized session export policy. The final hosted screen recording and submission form remain to be completed.

## Challenge evidence

- Official requirements and skill graph: `starter-kit/`.
- Decisions recorded as made: `.worklog/README.md`.
- Agent configuration: `AGENTS.md`.
- Preserve all commits; no squash, rebase or force-push.
- Every implementation commit carries relevant `Decision: Dn` trailers.
- Deadline: December 9, 2026 at 09:00 CET (05:00 São Paulo).
