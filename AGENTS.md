# StackBridge

Build in Elixir with Phoenix LiveView, Ecto and SQLite. Keep planning and progress rules in pure domain modules, outside LiveView handlers. Use the organizer's skills.json as a taxonomy, not as an invented prerequisite graph.

## History and decisions

- Keep `.worklog/README.md` under 200 lines. Record real decisions when made, with alternatives, trade-offs and the agent's role.
- Include each decision in the same commit as its implementation or earlier. Add `Decision: Dn` trailers to implementing commits.
- Preserve history: never squash, rebase or force-push.
- Commit subjects: `type(scope): imperative summary`, at most 50 characters. Blank second line, then concrete `●` bullets. Decision trailers come last.

## Verification

- Run `mix format --check-formatted`, `mix compile --warnings-as-errors` and relevant `mix test` checks before committing implementation.
- Test persistence, path changes retaining progress, malformed agent output and provider failure.
- Keep runtime keys in environment variables. Never commit secrets, client data or raw session logs.
- Treat LLM output as an untrusted proposal. Validate it and require acceptance before changing the plan.

## Agent evidence

Codex is the coding agent. Record meaningful agent contributions and human steering in the decision log. The desktop keeps raw session logs outside this repository; export and sanitize paths, emails, account IDs and secrets before submission. Do not claim those logs are already included.
