# StackBridge

A learning planner that respects what you already know. Built for Proxify's Go beyond your stack challenge in Elixir.

## Product

Enter skills, levels, experience, a goal and daily time budget. StackBridge identifies gaps, builds an actionable path, tracks progress and lets an LLM coach propose changes without discarding completed work.

The first version targets a local single-user workflow. Planning and progress remain available if the LLM provider fails.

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

### Using the planner

1. Choose a goal, enter experience and a daily time budget, then build the path.
2. Add skills and proficiency. Skills meeting the target disappear from the gap list.
3. Complete a step and reload: SQLite retains your progress.
4. Change goals or time budgets. Completed skill IDs remain recorded, even when temporarily outside the current path.
5. Ask the coach for a different emphasis. Inspect its proposed order and accept or dismiss it.

### LLM coach

The default endpoint is local Ollama at `http://localhost:11434/v1/chat/completions`, with model `qwen3:4b`. Install/run Ollama separately and download that model, or point the service at an existing OpenAI-compatible provider. No model or paid account is bundled.

Set these environment variables before starting the server:

- `STACKBRIDGE_LLM_URL`: full chat-completions endpoint.
- `STACKBRIDGE_LLM_MODEL`: model name available on that endpoint.
- `STACKBRIDGE_LLM_API_KEY`: optional provider key; never put it in source or logs.

The coach receives the experience text, request, time budget and current steps. A remote endpoint sends this content to that provider. Keys remain server-side. The response must contain each existing step exactly once, respect explicit prerequisites and explain the change. Requests time out; invalid responses and provider failures leave the existing plan intact. Proposals require acceptance, and stale proposals are rejected.

### Current scope and next work

Implemented: three curated goals, the supplied taxonomy plus five explicit Elixir skills, proficiency gaps, estimated sessions, persisted progress, and asynchronous coach proposals.

This is a local single-user workspace with one shared profile, bound to loopback in development. It has no authentication. A real model success still needs end-to-end verification; automated coach tests use explicit test doubles. Next work: verify the live model, refine transfer-of-knowledge explanations, export sanitized agent sessions, prepare the three-minute demo and publish the submission repository.

## Challenge evidence

- Official requirements and skill graph: `starter-kit/`.
- Decisions recorded as made: `.worklog/README.md`.
- Agent configuration: `AGENTS.md`.
- Preserve all commits; no squash, rebase or force-push.
- Every implementation commit carries relevant `Decision: Dn` trailers.
- Deadline: December 9, 2026 at 09:00 CET (05:00 São Paulo).
