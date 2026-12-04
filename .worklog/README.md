# Work log

## About your build

| | |
|---|---|
| Stack you built in | Elixir, Phoenix LiveView, Ecto, SQLite |
| Interface (API, CLI, UI, other) | Web UI |
| Coding agent(s) and model(s) | Codex; model identifier not exposed to this session |
| LLM used in the agent feature | Provider configurable; not selected yet |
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
- **Looking back:** Pending implementation evidence.

### D2. Keep planning deterministic and preserve evidence

- **When:** day 1
- **Area:** data, planning, testing
- **Context:** Taxonomy parents are categories, while learning order and proficiency need explicit rules.
- **Options considered:** Ask an LLM to invent the whole path; use curated goal requirements and deterministic planning.
- **Choice:** Pure planner over the supplied taxonomy plus explicit Elixir extensions; Ecto stores profiles and completed skill IDs in SQLite.
- **Why:** Repeatable gaps, transparent estimates, progress survives goal changes and provider outages. Trade-off: a small curated goal catalog rather than arbitrary goals at launch.
- **Agent's role:** Codex separated taxonomy from prerequisites and designed persistence and regression checks; the user delegated implementation choices.
- **Commits:** Locate with `git log --grep="Decision: D2" --oneline`; fill hashes in the next update.
- **Looking back:** Pending test results.

## Anything else

- Official brief, taxonomy, stack tiers and original work-log template are retained in `starter-kit/`.
- Raw coding sessions are not yet exported. Sanitized session evidence is required before submission.
