# Work log

## About your build

| | |
|---|---|
| Stack | Elixir, Phoenix LiveView, Ecto, SQLite |
| Interface | Authenticated local web UI |
| Coding agent | Codex; coding-session model identifier unavailable |
| Agent feature | Codex CLI GPT-5.6 Sol for curriculum/code review; configurable Ollama for coaching |
| Extensions | Resume-assisted onboarding, resources, notebooks, project evidence and code reviews |

## Reading this log

This is a condensed record of the choices that explain the current build. Committed decision IDs D1-D42 are unchanged; related choices share an entry. Removed deployment detours and detailed verification chronology remain in Git: `git show e1ea6ff:.worklog/README.md`. Commit trailers locate implementation: `git log --grep="Decision: D39" --oneline`.

Uncommitted onboarding/resume entries previously reused D40-D42. They are consolidated below as D43-D47, before their implementations are committed. D48 records this cleanup. No committed IDs or Git history were rewritten.

## Decisions

### D1. Use Phoenix LiveView and local SQLite
- **Choice/why:** Elixir, LiveView and Ecto keep the domain and interactive UI in one stack; SQLite makes local setup simple. Alternative: the assigned Rust stack. Trade-off: learning functional/BEAM conventions.
- **Steering/agent:** The owner chose Elixir and StackBridge; Codex recommended the architecture and implemented it. Initial commits: `633d9fa`, `81e899f`, `a4759db`.

### D2, D8. Keep gap analysis deterministic and editable
- **Choice/why:** Pure domain modules derive proficiency gaps and learning order from curated goals using the supplied taxonomy. Category parents are not prerequisites. Add/skip/restore requirements without deleting completed work; schedule edits retain valid accepted ordering.
- **Steering/agent:** Codex identified missing requirement-editing controls during the brief audit. Alternative: model-invented requirements and ordering. Trade-off: three curated goals; taxonomy-only additions use a disclosed baseline exercise/estimate.

### D3, D5, D31. Validate proposals before changing a plan
- **Choice/why:** Async coach calls propose practice or known-ID moves; deterministic code checks membership, dependencies and revision before explicit acceptance. Provider failure leaves planning and saved work usable.
- **Steering/agent:** The owner requested real-model verification and stronger guidance. Codex replaced unreliable full permutations with bounded moves. Trade-off: structural validity cannot establish instructional correctness; no automatic rewriting or retries.

### D7, D9. Keep code and agent evidence reviewable
- **Choice/why:** Document application functions and intricate invariants; maintain private development and reviewed public repositories with preserved history. Export allowlisted, sanitized session evidence instead of raw logs or tool output.
- **Steering/agent:** The owner required function documentation and both repository visibilities. Codex implemented documentation and the tested exporter. Trade-off: redacted, point-in-time evidence omits internal/tool detail. Raw desktop sessions remain outside the repository.

### D11. Link learning resources and preserve learner notes
- **Choice/why:** Use attributed, free-English-first resources for all 105 skills, with a shared Learn/Practice/Prove studio and persistent private notebooks. Alternative: host course content.
- **Steering/agent:** The owner requested active learning and a common interface; Codex researched and mapped resources. Trade-off: external accounts/labs can cost money; completion is self-reported, not provider synchronization or certification.

### D13, D14. Enforce account ownership and explicit identity linking
- **Choice/why:** Phoenix email-link/password authentication and optional Google/GitHub/Microsoft sign-in scope every learning read/write to its owner. Use stable provider identities, recent-session linking, state/PKCE/nonce checks and no stored provider tokens.
- **Steering/agent:** The owner requested private workspaces and all three providers; Codex implemented isolation and failure tests. Alternative: custom auth or automatic email-based merging. Trade-off: provider setup is external; matching email alone never merges accounts.

### D6, D15, D24-D27. Make appearance and profile changes explicit
- **Choice/why:** System/Light/Dark with a saved cookie; blue accents, local skill badges and the approved bridge logo. Email-first sign-in, one profile editor and opt-in avatars/provider photos keep changes deliberate.
- **Steering/agent:** The owner directed appearance, branding and profile behavior; Codex implemented shared components and persistence. Trade-offs: appearance uses cookies, external avatars are optional, and email/security changes retain verification and recent-authentication boundaries.

### D30. Fail closed on paid HTTP inference
- **Choice/why:** Atomically reserve lifetime spend before paid HTTP calls; reject over-budget/oversized input without retries or automatic refunds. Alternative: alerts, memory counters or accounting after the call.
- **Steering/agent:** The owner imposed a US$5 total ceiling; Codex implemented the durable guard and tokenizer. Trade-off: uncertain outcomes retain reservations. Paid HTTP inference remains disabled; Codex CLI uses account allowance outside this ledger.

### D32, D33. Build toward an observable project outcome
- **Choice/why:** Save starting skills once; use concrete project deliverables and evidence. The Elixir goal connects domain rules, tests, LiveView and persistence through one ticket tracker rather than unrelated exercises.
- **Steering/agent:** The owner challenged the platform premise and requested a C#-to-Elixir walkthrough. Codex connected the exercises and retained required checks after observing weaker model guidance. Trade-off: learner assertions and evidence are not executed-code assessment.

### D34-D36, D40. Deliver locally and keep public policies separate
- **Choice/why:** Local SQLite delivery satisfies the brief without ongoing cloud hosting. Retire StackBridge cloud resources, preserve learning data and keep localhost OAuth credentials in an ignored user-encrypted vault. Publish only static policy/about pages on the existing website.
- **Steering/agent:** The owner requested cloud retirement and local social sign-in. Codex verified data preservation, removal of dedicated resources and provider recovery. Alternatives: continued paid hosting or plaintext credentials. Trade-offs: the app depends on the local machine; policy pages are not a hosted service.

### D38, D39. Generate curricula through validated stages and CLI
- **Choice/why:** Generate a brief, dependency-ordered steps and lessons before accepting the whole plan. Keep curricula/notebooks separate from skill records; archive replaced text using stable content identities. CLI uses the signed-in normal user, disabled tools and bounded ephemeral requests.
- **Steering/agent:** The owner requested full curricula, preservation of work and a Codex CLI backend. Codex implemented adapters, validation, cancellation and rolled-back real-model checks. Trade-offs: generation can fail; CLI sends context to OpenAI and uses account allowance. Notebook/evidence text is excluded.

### D42. Record real app behavior in an isolated demo
- **Choice/why:** Tab-only recording with a synthetic learner, real model success/failure, normal-speed interactions, explicit acceptance and reload. Alternative: slides or fabricated output.
- **Steering/agent:** The owner requested a three-minute demo and TTS; Codex captured and verified a 176.72-second local export. Trade-off: simulated completion proves persistence, not mastery. The recording predates the latest changes; review, hosting and submission remain pending in the delivery notes.

### D43. Review resume-derived skills and proficiency
- **Choice/why:** Extract documents locally, then ask text-only CLI to match catalog IDs and suggest bounded proficiency. Preview before applying; preserve existing levels and save only through the normal profile action. Drops process after upload completion; picker selections wait for Apply.
- **Steering/agent:** The owner requested resume import, proficiency estimates and visible drop behavior; Codex implemented the shared review flow. Alternatives: automatic overwrite or agent filesystem access. Trade-offs: Python/PDF support is required; unreadable documents fail recoverably and originals are temporary.

### D44. Keep skills in onboarding and a reusable editor
- **Choice/why:** Onboarding saves the learner's starting point; the profile-menu skills editor exposes and updates those same persisted skills. Goal and availability stay separate from skill editing.
- **Steering/agent:** The owner clarified that skills belong in onboarding and the editor demonstrates persistence. Codex reused the form/validation rather than creating separate storage. Trade-off: proficiency remains a revisable self-assessment.

### D45. Describe experience as applied skills
- **Choice/why:** An optional field below skills asks how they were used in projects, work or study. CLI can propose a resume-supported summary; application and normal saving remain explicit. Reload restores it with the profile.
- **Steering/agent:** After comparing the brief, the owner requested the field and resume extraction. Codex reused the existing bounded field. Alternative: proficiency alone. Trade-off: experience supplies context, not verified qualifications; review can replace the editable draft.

### D46. Start curriculum generation from onboarding
- **Choice/why:** Let's start learning saves skills, experience, objective and availability, then generates all CLI stages automatically. Clean the start URL so reload does not repeat inference; retry only failed stages and require complete-plan acceptance.
- **Steering/agent:** The owner wanted a direct learning journey instead of a fixed path followed by separate generation. Codex connected the existing pipeline. Trade-off: generation takes time; unaccepted drafts live only in the current session.

### D47. Teach cumulative development and review the resulting code
- **Choice/why:** CLI chooses lesson depth for the learner. Concrete prerequisites precede sequential program increments; lessons include teaching, deliverables and checks. New lesson completion requires preceding work. Submitted source receives prioritized, located code-review findings and requirement assessments; saved reports never change completion automatically.
- **Steering/agent:** The owner rejected the compact lesson cap and clarified that evaluation should be a code review. Codex added whole-course/prior-deliverable context after real output exposed premature integration, plus explicit scaffold instructions. Alternatives: disconnected skills or unrestricted code execution. Trade-offs: static inspection only; operational guards are 32 steps/64 lessons, bounded CLI responses and 16 KB source. Missing context remains uncertain.
- **Evidence:** Real synthetic generation produced six steps/15 lessons in 142,377 ms and verified rolled-back persistence. Real static review found planted validation/closure/filter defects in 15,998 ms. All 224 tests, formatting and warnings-as-errors compilation passed under the normal user. Full examples and limitations: `docs/staged-curriculum.md`.

### D48. Keep the decision log focused on the final build
- **Choice/why:** Consolidate related choices and uncommitted drafts; remove superseded approaches, repetitive verification and UI micro-history from the reading path. Alternative: retain the full chronological narrative in this file.
- **Steering/agent:** The owner requested removal of backtracking; Codex condensed the log, checked committed IDs and corrected duplicate draft numbering. Trade-off: detailed chronology requires preserved Git history and supporting documents.

### D49. Keep the local IIS backend under the signed-in user
- **Choice/why:** IIS binds only localhost and proxies to a separate Phoenix port; a limited-token logon task retains normal-user CLI login and encrypted OAuth access. Alternative: run the application elevated or as an unrelated service identity. Trade-off: availability depends on the signed-in user; proxy modules affect machine-wide IIS configuration.
- **Steering/agent:** The existing pending local-deployment change is recorded before its first commit. Codex supplied signed-installer checks, IIS backup, targeted site/pool setup and explicit startup/rollback instructions. Local proxy health and LiveView transport checks are recorded in `docs/local-iis.md`; this commit does not redeploy IIS.

## Historical decision lookup

The following IDs remain traceable in commits and the earlier log; their detailed narratives are omitted here: D4 (initial model verification), D10/D41 (demo preparation), D12 (navigation), D16-D21 (retired deployment setup), D22 (policy preparation), D23 (logo concept), D28-D29 (retired Azure AI setup/budget framing), D37 (model comparison). Their surviving outcomes are covered above. No Git history was squashed, rebased or force-pushed.

## Evidence and delivery

- Official brief, taxonomy, tiers and original work-log template: `starter-kit/`.
- Agent configuration and sanitized session snapshot: `AGENTS.md`, `stack_bridge/AGENTS.md`, `evidence/`. The snapshot is not a complete raw-session export.
- Validation and real-model details: `docs/verification.md`, `docs/staged-curriculum.md`; recorded demo delivery: `docs/demo-recording.md`.
