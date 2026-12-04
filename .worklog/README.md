# Work log

## About your build

| | |
|---|---|
| Stack you built in | Elixir, Phoenix LiveView, Ecto, SQLite |
| Interface (API, CLI, UI, other) | Web UI |
| Coding agent(s) and model(s) | Codex; model identifier not exposed to this session |
| LLM used in the agent feature | OpenAI-compatible endpoint; local Ollama qwen3:4b default, not yet live-verified |
| Extensions built, if any | None yet |

## Decisions

### D1. Build StackBridge with Phoenix LiveView

- **When:** day 1
- **Area:** architecture, interface, agent setup
- **Context:** Deliver five demonstrated capabilities in the assigned Far tier within five days.
- **Options considered:** Rust web service; Elixir with Phoenix LiveView.
- **Choice:** Elixir, LiveView, Ecto and SQLite; a local single-user flow first.
- **Why:** One language for domain and interactive UI, simple local persistence. Trade-off: learn functional design and BEAM tooling; local scope excludes production multi-user access.
- **Agent's role:** Codex recommended this stack and a planner that adapts while preserving progress. The user chose Elixir and StackBridge and authorized setup, implementation, decisions and commits.
- **Commits:** `633d9fa`; subsequent implementation commits use `Decision: D1`.
- **Looking back:** The generated app runs locally and profile/progress flows work in the browser. LiveView kept interactions in Elixir.

### D2. Keep planning deterministic and preserve evidence

- **When:** day 1
- **Area:** data, planning, testing
- **Context:** Taxonomy parents are categories, while learning order and proficiency need explicit rules.
- **Options considered:** Ask an LLM to invent the whole path; use curated goal requirements and deterministic planning.
- **Choice:** Pure planner over the supplied taxonomy plus explicit Elixir extensions; Ecto stores profiles and completed skill IDs in SQLite.
- **Why:** Repeatable gaps, transparent estimates, progress survives goal changes and provider outages. Trade-off: a small curated goal catalog rather than arbitrary goals at launch.
- **Agent's role:** Codex separated taxonomy from prerequisites and designed persistence and regression checks; the user delegated implementation choices.
- **Commits:** `81e899f`; subsequent refinements use `Decision: D2`.
- **Looking back:** Persistence, gap estimates, empty plans and stale-edit regression tests pass; a small catalog kept behavior explainable.

### D3. Make adaptation explicit and recoverable

- **When:** day 1
- **Area:** interface, agent feature
- **Context:** A useful coach must change the plan without losing work or blocking the UI when its provider fails.
- **Options considered:** Chat-only advice; automatic plan rewriting; validated reorder proposals with explicit acceptance.
- **Choice:** Async LLM request returns an explanation and a permutation of existing steps. Validate IDs and explicit prerequisites, preview it, require acceptance and reject outdated proposals. Use a configurable OpenAI-compatible endpoint, defaulting to local Ollama.
- **Why:** Clear before/after demo, no fabricated skills or lost completion, no paid provider required. Trade-off: first coach version only reorders existing steps.
- **Agent's role:** Codex chose the bounded contract, timeout and failure UX, and implemented the LiveView flow under the user's delegated scope.
- **Commits:** Locate with `git log --grep="Decision: D3" --oneline`; hashes will be added after verification.
- **Looking back:** All 18 automated tests pass, including malformed output, invalid ordering, acceptance and stale proposals. Browser verification confirmed persistence and unavailable-provider recovery. Live provider success still needs an available model.

## Anything else

- Official brief, taxonomy, stack tiers and original work-log template are retained in `starter-kit/`.
- Raw coding sessions are not yet exported. Sanitized session evidence is required before submission.
