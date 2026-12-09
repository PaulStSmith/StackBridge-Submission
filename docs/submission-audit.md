# Submission audit

Official README rechecked on December 7, 2026 against `proxify-hackathons/go-beyond-your-stack-starter/main/README.md`; its five capabilities and submission checklist match the saved starter brief. Deadline: December 9 at 09:00 CET / 05:00 São Paulo.

| Requirement | Implementation / evidence | Status |
|---|---|---|
| Assigned stack | Dashboard assigned Far from C#/.NET: Rust or Elixir. Service uses Elixir, Phoenix LiveView, Ecto and SQLite. | Met |
| Solo, coding agents required | One participant using Codex; agent instructions, preserved commits and redacted session export included. | Met |
| Start after kickoff | Initial commit `633d9fa`, December 4 at 08:36 São Paulo; kickoff was 05:00 São Paulo. No earlier application commits. | Met |
| Store skills, levels, experience and goal | SQLite profile, three curated goals, 0–3 skill levels, validated experience and daily time budget. | Met |
| Gap analysis from supplied skill graph | Organizer taxonomy is preserved; explicit learning prerequisites remain separate from category parents. Known proficiency removes covered gaps. | Met |
| Add/remove learning requirements | Add known taxonomy skills, expand explicit prerequisites, skip/restore goal-scoped requirements, retain completion. | Met; add/remove shown in approved demo and regression tests pass |
| Learning path | Ordered exercises, completion evidence, estimated minutes and daily sessions. Generic taxonomy additions have a documented baseline. | Met |
| Progress / path changes | Completion persists across reloads and goals; next unfinished step and remaining effort update. Schedule edits retain accepted coach order. The demo shows Git retained after removing a requirement and reloading. | Met; skill and curriculum progress are separate |
| Real LLM feature | Ollama and optional normal-user Codex CLI support practice/order proposals and staged curriculum generation with explicit review/acceptance. | Real stages, rolled-back persistence and full LiveView flow verified; teaching requires review |
| LLM failure handling | Bounded requests, no automatic retries, malformed output rejected; CLI timeout/exit/cancellation and saved-work preservation tested. | Automated + recorded review failure, explicit retry and new successful review |
| Run locally | Cross-platform setup/launcher installs application dependencies, isolated PDF support and missing native Codex CLI; explicit system prerequisites and account sign-in. Optional OAuth configuration and local email fallback documented. | Fresh Windows setup, isolated SQLite/assets, HTTP startup and PDF extraction verified December 8; other platforms not executed |
| Public repository | `https://github.com/PaulStSmith/StackBridge-Submission`; private development counterpart is `PaulStSmith/StackBridge`. | Published; identical preserved history |
| README / stack entry | Root README states stack and complete local commands; submission text prepared separately. | Prepared |
| Decision log | `.worklog/README.md`, recorded with implementation, decision trailers and commit references. | Maintained; Constantin Teodorescu explicitly waived the 200-line cap in Discord, December 7, 2026 at 04:01 as displayed (timezone unspecified; D55). |
| Guided learning extension | All 105 skills have an attributed starting resource; common Learn/Practice/Prove studio and private persistent notebooks. | Implemented; account isolation and browser checks pass |
| Agent configuration and session logs | Both AGENTS files; allowlisted, redacted real-session snapshot with provenance and tested exporter. | Filtered current-session snapshot refreshed; original snapshot retained separately |
| Preserve git history | No squash, rebase or force-push. Private/public remotes share the same reviewed history. | Met; both remotes verified |
| No secrets/client material | Raw sessions, databases, local caches and `.env` files excluded. Redacted evidence omits all tool arguments/outputs and internal context. | Reviewed before publication |
| Demo video | Screen recording only, at most 3 minutes, all five capabilities visibly running; real model success and failure included. | Approved locally (2:54.01), 1080p, 1.2× narration; [YouTube link supplied by owner](https://youtu.be/BG9n8iLvT5U), playback not independently verified |
| Submission form | Project name, summary, full description, repository URL, demo URL, Elixir stack and supporting evidence links. | Owner reported submission on December 8, 2026, after the completed draft was saved; receipt not independently inspected |

The service supports private authenticated local workspaces. Local SQLite, development email and Ollama require no cloud hosting; Codex CLI is an optional online backend. Goals remain curated. Fresh Google login and resume extraction were verified in the recorded onboarding flow after the owner-requested reset. Other provider checks remain those previously recorded. Appearance and authentication extend the brief. The focused [ticket-project walkthrough](core-walkthrough.md) maps the actual core experience to all five capabilities, documents an observed model omission and the resulting completion-contract fix. Real-model coaching works with the documented backends. The owner approved the revised local demo. The owner supplied the YouTube demo link on December 8, 2026; the owner reported submitting the form on December 8, 2026.

## Final review findings and boundaries

- The latest demo covers all five capabilities: profile, editable gaps, learning path, done/next/path changes, and agent success/failure/recovery. See [scene mapping](demo-recording.md).
- The current full ExUnit suite passes 224 tests; focused onboarding and resume tests also passed. Static validation and passing tests do not establish generated teaching quality.
- My path skill progress and generated curriculum lesson progress are separate. Requirement edits do not silently rewrite accepted lessons. The recorded generated title rule (3–100) differs from the curated exercise (1–120); reconcile this before implementing the learner project.
- README now names Python/`pypdf` and signed-in Codex CLI prerequisites for resume/curriculum/review. Direct local Phoenix replaces the retired IIS proxy; the local Python environment fix was verified through actual PDF onboarding.
- Media remains ignored. The owner supplied the hosted video URL; independent playback verification was unavailable through the web tool. Form submission was reported by the owner on December 8, 2026; no independently inspected receipt is claimed.
