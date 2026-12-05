# Submission audit

Official spec checked on December 4, 2026 against `proxify-hackathons/go-beyond-your-stack-starter`, README blob `6414353b958ef08012eab47d4a74b8d870054a2a`. It matches the saved starter brief. Deadline: December 9 at 09:00 CET / 05:00 São Paulo.

| Requirement | Implementation / evidence | Status |
|---|---|---|
| Assigned stack | Dashboard assigned Far from C#/.NET: Rust or Elixir. Service uses Elixir, Phoenix LiveView, Ecto and SQLite. | Met |
| Solo, coding agents required | One participant using Codex; agent instructions, preserved commits and redacted session export included. | Met |
| Start after kickoff | Initial commit `633d9fa`, December 4 at 08:36 São Paulo; kickoff was 05:00 São Paulo. No earlier application commits. | Met |
| Store skills, levels, experience and goal | SQLite profile, three curated goals, 0–3 skill levels, validated experience and daily time budget. | Met |
| Gap analysis from supplied skill graph | Organizer taxonomy is preserved; explicit learning prerequisites remain separate from category parents. Known proficiency removes covered gaps. | Met |
| Add/remove learning requirements | Add known taxonomy skills, expand explicit prerequisites, skip/restore goal-scoped requirements, retain completion. | Implemented; regression tests pass |
| Learning path | Ordered exercises, completion evidence, estimated minutes and daily sessions. Generic taxonomy additions have a documented baseline. | Met |
| Progress / path changes | Completion persists across reloads and goals; next unfinished step and remaining effort update. Schedule edits retain accepted coach order. | Met |
| Real LLM feature | Ollama and optional normal-user Codex CLI support practice/order proposals and staged curriculum generation with explicit review/acceptance. | Real stages, rolled-back persistence and full LiveView flow verified; teaching requires review |
| LLM failure handling | Bounded requests, no automatic retries, malformed output rejected; CLI timeout/exit/cancellation and saved-work preservation tested. | Automated + browser failure verified |
| Run locally | Windows helper and cross-platform Mix instructions, SQLite setup, provider configuration and real-model smoke check. | Met |
| Public repository | `https://github.com/PaulStSmith/StackBridge-Submission`; private development counterpart is `PaulStSmith/StackBridge`. | Published; identical preserved history |
| README / stack entry | Root README states stack and complete local commands; submission text prepared separately. | Prepared |
| Decision log under 200 lines | `.worklog/README.md`, recorded with implementation, decision trailers and commit references. | Met; under 200 lines |
| Guided learning extension | All 105 skills have an attributed starting resource; common Learn/Practice/Prove studio and private persistent notebooks. | Implemented; account isolation and browser checks pass |
| Agent configuration and session logs | Both AGENTS files; allowlisted, redacted real-session snapshot with provenance and tested exporter. | Published; filtered snapshot and provenance included |
| Preserve git history | No squash, rebase or force-push. Private/public remotes share the same reviewed history. | Met; both remotes verified |
| No secrets/client material | Raw sessions, databases, local caches and `.env` files excluded. Redacted evidence omits all tool arguments/outputs and internal context. | Reviewed before publication |
| Demo video | Screen recording only, at most 3 minutes, all five capabilities visibly running; real model success and failure included. | Recording and hosting pending |
| Submission form | Project name, summary, full description, repository URL, demo URL and stack. | Draft text prepared; not submitted |

The service supports private authenticated local workspaces. The former Azure/Neon deployment was retired at the owner's request; local SQLite, development email and Ollama require no cloud hosting. Goals remain curated. Google, GitHub and Microsoft sign-in were verified before the owner-requested account reset; fresh accounts must link providers again. Appearance and authentication extend the brief. The focused [ticket-project walkthrough](core-walkthrough.md) maps the actual core experience to all five capabilities, documents an observed model omission and the resulting completion-contract fix. Azure resources were removed rather than waiting for model account review; local real-model coaching works. The demo recording and submission remain pending.
