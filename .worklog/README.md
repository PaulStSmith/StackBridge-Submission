# Work log
## About your build
| | |
|---|---|
| Stack you built in | Elixir, Phoenix LiveView, Ecto, SQLite |
| Interface (API, CLI, UI, other) | Web UI |
| Coding agent(s) and model(s) | Codex; model identifier not exposed to this session |
| LLM used in the agent feature | Local Ollama, Qwen2.5 7B Instruct, schema-constrained OpenAI-compatible API |
| Extensions built, if any | Saved appearance; 105-skill resource library, shared learning studio and local notebooks |
## Decisions
### D1. Build StackBridge with Phoenix LiveView
- **When:** day 1; **Area:** architecture, interface, agent setup
- **Context:** Deliver five demonstrated capabilities in the assigned Far tier within five days. **Options considered:** Rust web service; Elixir with Phoenix LiveView. **Choice:** Elixir, LiveView, Ecto and SQLite; a local single-user flow first. **Why:** One language for domain and interactive UI, simple local persistence. Trade-off: learn functional design and BEAM tooling; local scope excludes production multi-user access. **Agent's role:** Codex recommended this stack and a planner that adapts while preserving progress. The user chose Elixir and StackBridge and authorized setup, implementation, decisions and commits. **Commits:** `633d9fa`, `81e899f`, `a4759db`. **Looking back:** The generated app runs locally and profile/progress flows work in the browser. LiveView kept interactions in Elixir.
### D2. Keep planning deterministic and preserve evidence
- **When:** day 1; **Area:** data, planning, testing
- **Context:** Taxonomy parents are categories, while learning order and proficiency need explicit rules. **Options considered:** Ask an LLM to invent the whole path; use curated goal requirements and deterministic planning. **Choice:** Pure planner over the supplied taxonomy plus explicit Elixir extensions; Ecto stores profiles and completed skill IDs in SQLite. **Why:** Repeatable gaps, transparent estimates, progress survives goal changes and provider outages. Trade-off: a small curated goal catalog rather than arbitrary goals at launch. **Agent's role:** Codex separated taxonomy from prerequisites and designed persistence and regression checks; the user delegated implementation choices. **Commits:** `81e899f`, `a4759db`. **Looking back:** Persistence, gap estimates, empty plans and stale-edit regression tests pass; a small catalog kept behavior explainable.
### D3. Make adaptation explicit and recoverable
- **When:** day 1; **Area:** interface, agent feature
- **Context:** A useful coach must change the plan without losing work or blocking the UI when its provider fails.
- **Options considered:** Chat-only advice; automatic plan rewriting; validated reorder proposals with explicit acceptance.
- **Choice:** Async LLM request returns an explanation and a permutation of existing steps. Validate IDs and explicit prerequisites, preview it, require acceptance and reject outdated proposals. Use a configurable OpenAI-compatible endpoint, defaulting to local Ollama. **Why:** Clear before/after demo, no fabricated skills or lost completion, no paid provider required. Trade-off: first coach version only reorders existing steps. **Agent's role:** Codex chose the bounded contract, timeout and failure UX, and implemented the LiveView flow under the user's delegated scope. **Commits:** `a4759db`. **Looking back:** All 18 automated tests pass, including malformed output, invalid ordering, acceptance and stale proposals. Browser verification confirmed persistence and unavailable-provider recovery. Live provider success still needs an available model.
### D4. Verify the coach against local inference
- **When:** day 1; **Area:** agent integration, verification
- **Context:** Test doubles verified safety, but a real model response and browser acceptance were still untested.
- **Options considered:** Paid remote API; local Qwen3 4B; local Qwen2.5 7B Instruct after positional-reliability failures with the smaller model.
- **Choice:** Run official Ollama/Qwen2.5 7B Instruct locally with a strict response schema, compact context and 600-token output limit. Disable local thinking by default, allow a configurable 60-second timeout, and add an opt-in synthetic smoke check. **Why:** No API subscription or credential requirement and no profile transmission off the machine. Trade-off: model download and local inference resources.
- **Agent's role:** The user requested a real-model full-flow verification; Codex selected the existing configured model and owns setup, diagnosis and verification. **Commits:** `a8efb45`. **Looking back:** Local inference works on the RTX 4060. Generic JSON mode echoed input and full permutations remained unreliable; D5 replaced them with deterministic moves. Real Qwen2.5 smoke checks and browser acceptance/reload pass. Preview remains necessary for semantic review.
### D5. Execute model intent as deterministic moves
- **When:** day 1; **Area:** planning, agent reliability
- **Context:** Real-model browser proposals sometimes described the requested order but supplied a different permutation, even with a stronger model.
- **Options considered:** More prompt tuning; let the model return explicit moves and compute the permutation in Elixir.
- **Choice:** Schema-constrained `step_id`/`after_id` moves, with start/end sentinels; a pure executor preserves every step and validates the final prerequisite order before preview.
- **Why:** The model interprets intent while deterministic code handles list manipulation. Trade-off: intentionally bounded movement vocabulary; users still review meaning before acceptance.
- **Agent's role:** Codex rejected semantically wrong real proposals and redesigned the boundary based on observed failures, under the user's full-flow verification request. **Commits:** `a8efb45`.
- **Looking back:** The real model returned the requested moves in 1.8 seconds in a warm smoke check. Browser preview, acceptance and reload preserved the correct order and completed work. Regression tests cover unknown/self anchors, prerequisite violations and the eight-move bound.
### D6. Follow system appearance with a saved override
- **When:** day 1; **Area:** interface, accessibility
- **Context:** The user requested light/dark appearance with a selector and then replaced the green accent preference with blue.
- **Options considered:** A light/dark-only toggle; System/Light/Dark with native CSS color-scheme and a saved override.
- **Choice:** Default to System, use CSS light-dark color tokens, and save a validated appearance cookie. Render the preference on the initial HTML and update it through the existing JavaScript bundle. Use blue accents in both palettes.
- **Why:** System changes apply automatically, explicit choices survive reloads, and the first render uses the saved scheme without an inline bootstrap script. Trade-off: persistence requires browser cookies.
- **Agent's role:** Codex selected the native-CSS/cookie approach and incorporated the user's blue-accent correction before implementation. **Commits:** `7c25db1`.
- **Looking back:** Browser checks confirmed blue light/dark palettes, saved overrides after reload, selection retained through a LiveView update, and System matching the current dark OS preference. Restored the temporary progress edit used for the update check. All 20 tests and the asset build pass.
### D7. Document every application function

- **When:** day 1; **Area:** maintainability, agent setup
- **Context:** The user requested in-code documentation for every function regardless of visibility, with extra explanation for intricate logic.
- **Options considered:** Public API docs only; function-level documentation throughout application code, callbacks and helpers.
- **Choice:** Public Elixir API docs plus clause/private-helper comments, JavaScript callback documentation and inline explanations at planning, concurrency, provider and theme boundaries. Preserve upstream vendor sources.
- **Why:** Readers can follow intent and constraints where the code executes, including framework-generated application code. Trade-off: comments must evolve with behavior.
- **Agent's role:** Codex applies the user's documentation preference and records it in project instructions for future changes. **Commits:** `e7a1c93`.
- **Looking back:** Audited all 94 named Elixir function clauses for documentation, including private helpers and callbacks. Executable-syntax comparison confirms unchanged behavior across 22 edited Elixir files. All 20 tests, formatting, compilation and asset checks pass.
### D8. Close the editable-gap and replanning gaps

- **When:** day 1; **Area:** requirements audit, planning, persistence
- **Context:** The brief permits adding/removing learning requirements, but the UI only edited known proficiencies. Saving a time budget also discarded accepted ordering.
- **Options considered:** Treat known-skill editing as sufficient; expose explicit goal-scoped additions/skips and reconcile accepted order on edits.
- **Choice:** Persist added/excluded requirement IDs, reset them when switching goals, include explicit prerequisites for additions, preserve completion, and retain any still-valid accepted order on profile edits.
- **Why:** Makes requirement customization demonstrable and prevents an unrelated schedule edit from undoing coach work. Trade-off: custom taxonomy skills use a transparent generic exercise and estimate.
- **Agent's role:** Codex identified both gaps during the requested official-brief audit and implements documented regression-tested fixes. **Commits:** `f3fa990`.
- **Looking back:** Automated domain/UI regressions pass; isolated browser checks verified add, skip and restore. Preserved each goal's curated exercises and kept the customization disclosure open across edits. Narrow layout has no horizontal overflow.
### D9. Separate development from reviewed submission artifacts

- **When:** day 1; **Area:** submission, privacy, reproducibility
- **Context:** The checklist requires a public repo and agent evidence; the user also requested a private development repo.
- **Options considered:** One public working repo; private development plus a reviewed public mirror with identical history.
- **Choice:** Keep private/public remotes with fast-forward-only pushes. Export allowlisted public conversation messages and tool-call metadata, redact identifiers, and exclude raw outputs, arguments, internal reasoning and injected context.
- **Why:** Judges retain the real decision chronology without exposing unrelated local or account data. Trade-off: redacted evidence is deliberately less detailed than raw sessions and exports are point-in-time snapshots.
- **Agent's role:** The user requested both repository visibilities; Codex prepares the privacy-reviewed artifacts and repository checks. **Commits:** `f3fa990`.
- **Looking back:** Sanitized evidence and preserved history published to both remotes at identical `b7a9523`; private/public visibility verified. Fresh Ubuntu CI passed in both repositories. Later documentation commits follow the same mirrored-history policy.
### D10. Isolate the submission demonstration

- **When:** day 1; **Area:** demo, verification, local tooling
- **Context:** The recording must show real functionality without altering an existing learner profile or exposing unrelated desktop content.
- **Options considered:** Record the current workspace; run a separate loopback instance with a dedicated synthetic database.
- **Choice:** Provide an explicitly enabled demo instance on port 4001 with a workspace-local ignored SQLite database. Verify narrow layouts, keyboard access, real-model success and a controlled provider failure.
- **Why:** Reproducible review/recording without touching the main database. Trade-off: a second local process during demo preparation.
- **Agent's role:** Codex chooses isolation as part of the requested submission audit and prepares the demonstration artifacts. **Commits:** `f3fa990`.
- **Looking back:** User requested a preview before recording and TTS narration. Live rehearsal took 1:11; real proposal first observed after 13.544 seconds. Saved a 2:40 cue plan and clean narration script; audio and recording remain pending. Failure was not part of this rehearsal. Native recording selection is not reliably accessible to automation.
### D11. Guide learning with attributed resources

- **When:** day 1, before recording.
- **Context/options:** User requested an active platform and common design. Considered hosting courses versus linking providers with a local study workspace.
- **Choice:** Free English first, confirmed by user; 105 skill mappings with labeled formats, attribution and research dates. Shared Learn/Practice/Prove interface with persistent self-reported notebooks.
- **Trade-offs:** Content stays with its owner; labs/API/software may cost. Starting guides are not full courses. Notes survive goal edits; progress does not imply provider certification or automated assessment.
- **Agent's role:** Codex researched sources, designed and implements the interface, validation and persistence under the user's expansion request.
- **Looking back:** 34 tests pass; browser verified search, notes/flags after reload, explicit completion and both themes. Library/studio mobile widths have no overflow. Notebooks are excluded from coach prompts; completion and evidence save atomically. Previous demo narration needs revision.
### D12. Keep the library return path visible

- **Context/options:** User could not return from Library through breadcrumbs. Considered adding a one-off link versus one shared accessible breadcrumb component.
- **Choice:** Shared My path / Library / current skill trail, including a visible return link on Library itself; preserve header navigation.
- **Agent's role:** Codex implements the user's navigation correction before account work, with the shared component documented in code.
### D13. Scope learning to authenticated accounts

- **Context/options:** User requested sign-in, private progress and deployment preparation. Compared custom auth with Phoenix's maintained generator; local-only storage with hosted PostgreSQL.
- **Choice:** Phoenix email-link auth with optional passwords after confirmation; scope every profile read/write to the authenticated owner. Preserve legacy unowned data without auto-claiming it. Use PostgreSQL in production, SQLite locally, SMTP delivery and a reproducible release.
- **Trade-offs:** Cross-device use needs a deployed server, database and working email provider. Existing Ollama stays local until a reachable inference endpoint is configured. No paid service or public deployment is provisioned implicitly.
- **Agent's role:** Codex implements the user's requested boundary, documents generated functions and verifies isolation, auth and deployment configuration. User reiterated all-function documentation.
- **Looking back:** 151 tests pass, including scoped reads/writes, forged ownership, persistence, existing coach failures and path changes. Browser confirmed email registration, saved private notes/completion, anonymous isolation and recovery after sign-in. CI caught a SQLite-generated binary size unsupported by PostgreSQL; removed the modifier while retaining token validation. PostgreSQL tests pass; container boot then exposed Windows executable-bit loss, fixed explicitly in the Docker build. Format, compilation and assets pass; container verification is delegated to CI. No hosted availability is claimed.
### D14. Offer social sign-in without email-based merging

- **Context/options:** User requested social login and explicitly included Microsoft alongside Google/GitHub. Compared custom OAuth parsing with Assent's maintained strategies.
- **Choice:** Fixed provider allowlist, Req transport, PKCE/state and OIDC nonce validation; stable provider identities without stored access tokens. Link accounts only through a recent authenticated session. Unverified provider emails require email confirmation.
- **Trade-offs:** Provider registration/credentials and final callback URLs are still required. Matching email alone cannot merge accounts; existing learners sign in first and explicitly connect a provider.
- **Agent's role:** Codex adds and documents the integration and tests protocol failures, identity isolation and linking boundaries. Live provider verification remains gated by real credentials.
### D15. Identify skills with hexagonal badges

- **Context/options:** User requested recognizable language icons, recalling hexagonal stickers. Compared mixed third-party sticker collections with a consistent badge around maintained SVG logos.
- **Choice:** Shared blue hexagon with 75 pinned Devicon logos and 30 meaningful Heroicon concept symbols; explicit coverage of all 105 skills, local assets and retained MIT attribution.
- **Trade-offs:** Some skills are concepts without an official logo. A light sticker face keeps original logo colors readable in both themes; visible names carry accessibility labels.
- **Agent's role:** Codex researches the source/license, maps artwork, implements shared library/studio badges and checks coverage and responsive rendering.
### D16. Start Azure hosting on an explicit free plan

- **Context/options:** User selected Azure, byteforge.biz and free tiers, asking Codex to inspect the signed-in ByteForge CLI account. Compared App Service F1 with consumption hosting that can charge beyond free grants.
- **Choice:** Isolated rg-stackbridge-free / asp-stackbridge-free in Canada Central, explicitly F1 Linux. Use explicit subscription targeting without changing the user's default account.
- **Trade-offs:** Free hosting has quotas and no native custom-domain binding; the public hostname approach remains to be configured. The subscription is pay-as-you-go, so no paid registry, database or hosting fallback is authorized. External free PostgreSQL requires the user's choice.
- **Agent's role:** Codex verified account access, existing SKUs, supported locations and official guidance; created the free plan and read back F1 / Free. Application deployment, email and live OAuth remain pending.
### D17. Use minimum paid hosting for the custom domain

- **Context/options:** User explicitly authorized the minimum hosting upgrade needed for a native Azure custom domain, superseding D16's free-only hosting constraint.
- **Choice:** Upgrade only StackBridge's existing Linux plan to Basic B1, one instance. Retain resource names to preserve identity; no other app plans are changed.
- **Trade-offs:** Canada Central Linux retail rate checked at USD 0.018/hour, about USD 13.14 per 730 hours before tax and other services. This authorizes hosting only, not paid database, registry, email or inference services.
- **Agent's role:** Codex checked official custom-domain/certificate requirements and regional retail pricing, applied the requested upgrade and read back B1 / Basic / capacity 1 / Ready. Domain binding and application deployment still require the web app and its dependencies.
### D18. Publish a traceable deployment image

- **Context/options:** User asked to finish deployment after authorizing B1 hosting. Compared paid Azure registry with GitHub Container Registry for the public submission source.
- **Choice:** Explicit main-branch image publishing from the public repository, tagged by full source commit and labeled with provenance; runtime secrets stay out of builds. Use the existing B1 plan for the isolated web application.
- **Trade-offs:** New GitHub packages start private; anonymous image access must be enabled and verified before Azure can pull without a credential. Database, email and live provider access remain separate deployment dependencies.
- **Agent's role:** Codex prepares the release workflow, verifies the ByteForge tenant through an explicitly scoped Graph token and configures public hostname/provider callbacks within the user's deployment request.
- **Looking back:** Image 19358c4 published publicly; Azure web app and domain binding configured, managed TLS verified over TLS 1.3. Database/email settings remain missing. Automatic review rejected autonomous Microsoft registration/secret creation; explicit approval requested. GitHub registration is created; its secret requires identity verification. Microsoft registration and secret were explicitly approved and stored in Azure. The attempted Google project remains inaccessible.
### D19. Connect approved free Neon PostgreSQL

- **Context/options:** User explicitly approved Neon Free and prioritized finishing its setup. Compared direct PostgreSQL with the transaction pooler for migrations and runtime.
- **Choice:** Dedicated StackBridge project, PostgreSQL 18, non-expiring production branch in US East; direct TLS connection with certificate/hostname verification and Azure pool size 5. Retain free-plan scale-to-zero after five idle minutes.
- **Trade-offs:** Free-plan quotas and cold starts apply. Database lives outside Azure. Credentials move in memory through a temporary loopback-only, nonce-protected form into Azure settings; no credential files, chat values or git secrets.
- **Agent's role:** Codex created and named the free project, transferred the connection, applied all six real Ecto migrations and verified committed tables through SQL and the Neon console. Closed the temporary transfer server. Local SQLite data stayed untouched; SMTP still blocks application startup.
### D20. Deliver mail through verified Zoho SMTP

- **Context/choice:** User approved a dedicated StackBridge SMTP app password; use the existing Zoho sender on port 587 with STARTTLS instead of another paid mail service. Store the credential only in Azure settings.
- **Trade-offs:** Permit five certificate intermediates to accommodate Zoho; CA and hostname verification remain mandatory. Direct `/app/bin/server` startup avoids Azure shell quoting errors; the application supervises release migrations.
- **Agent role/evidence:** Codex authenticated SMTP before transfer, diagnosed the live TLS chain-depth failure and corrected it. Azure health returned 204 and LiveView connected over WebSockets. After the fix, Zoho delivered confirmation and login messages to the explicitly approved mailbox; confirmation, logout and independent-browser recovery of path, completion and notebook passed.
### D21. Activate approved social identity providers

- **Context/options:** User asked to finish Google/GitHub setup and verify all three providers. Reuse the existing GitHub app; create an isolated Google project instead of changing unrelated applications.
- **Choice:** Store both new client credentials only in Azure through the temporary in-memory transfer. Google uses a web client with one exact HTTPS callback, no JavaScript origins, External/Testing and the approved test account. Retain basic profile/email scopes only.
- **Trade-offs:** Google currently admits configured test users, not general public access. Microsoft publisher remains unverified; organizational tenant policies can differ from the tested personal account. Matching emails require explicit linking, preventing automatic account merges.
- **Agent role/evidence:** Codex completed the GitHub verification, prepared and created the approved Google client/policy, and obtained per-provider consent. Human completed Microsoft passkey verification. All three linked to the existing account, then each passed logout, fresh provider login and recovery of the same path, completed step and private notebook/evidence. Transfer server stopped; authorization file removed; no credential files or source changes.
### D22. Prepare public Google sign-in disclosures

- **Context/choice:** User asked to admit all Google users and verify direct sign-in plus explicit linking. Google blocked publishing on incomplete branding; add public overview/privacy/terms routes instead of pointing at nonexistent policies or requesting extra scopes. **Trade-offs/agent:** Codex documented actual stored identity/learning data, processors, manual deletion contact and coach boundaries, with public navigation and no private-profile loading. Keep automatic email merging disabled; verified new social users can register, existing users explicitly link after authentication. Google publishing and live checks are recorded separately after completion.
### D23. Explore a bridge-and-stack brand mark

- **Choice/agent:** User requested a logo. Codex used built-in image generation for a transparent cobalt-blue symbol combining stacked layers and a bridge arch. Saved the concept and prompt under `docs/brand`; this is a design artifact, not yet a replacement for the deployed header or favicon.
### D24. Apply the approved logo consistently

- **Choice/agent:** User approved the blue bridge-and-stack concept for the app and provider branding. Codex reused the transparent master in the header and declared PNG favicon/touch-icon links, retaining the same mark across themes; no new credential or OAuth scope is needed. Live header checked in light/dark and restored to System; HTTP favicon matched the approved master. Microsoft upload returned 204; GitHub confirmed its logo update after keyboard picker activation. Google initially rejected unverified domain ownership; matching DNS proof and the subsequently verified brand were observed, then Codex published it and read back branding shown to users / External In production. Cloudflare connector remained in an authentication loop after reconnection; browser inspection avoided duplicate DNS writes.
### D25. Use an email-first login card

- **Choice/agent:** User specified email then password/link alternatives, Remember me, Change email and provider logos. Codex implemented explicit card state without account-existence lookup on advancement; link delivery uses the server-selected email, sudo identity stays pinned, and the controller retains password/cookie handling. Provider marks use neutral backing for both themes. Link confirmation retains its own device-session choice. 154 tests pass, with format/warnings-as-errors and dual-adapter/container CI. Azure release fcef822 verified both steps in light/dark, provider artwork, Change email, live invalid-password retry and empty-password link delivery to the approved mailbox; health 204. Appearance restored to System.
### D26. Make profiles and avatar sharing explicit
- **Choice/agent:** User requested an avatar instead of Account, editable name/email, circular upload fitting, social photos/Gravatar and checked provider logos. Codex kept the existing authenticated settings route and recent-authentication boundary, added optional name and bounded database-backed PNG crops, browser-only original decoding, explicit avatar source selection with initials default, and independent Google/GitHub/Microsoft links. Alternatives: public file hosting or automatic external avatars; database crops avoid new infrastructure and opt-in avoids unsolicited image tracking. After user correction, checked official Graph documentation: Microsoft supports own photos through optional delegated User.Read. Codex added a separate explicit import handshake and bounded JPEG storage with token discard; ordinary sign-in retains its basic scopes. Passwords remain salted hashes and email changes retain verification. Expanded the privacy notice around actual processing, processors/regions, optional image requests, rights and retention limits rather than claiming data is non-personal. 165 tests and dual-adapter/container CI passed. Azure 8c8eac1 read-back, health 204 and updated policy 200 verified; local crop/name persistence checked in both themes. Edge extension UI blocked the final live Microsoft consent/photo test. Details are in docs/verification.md.
### D27. Unify profile editing and reveal security actions
- **Choice/agent:** User supplied six concrete UI corrections. Codex added a keyboard-accessible image drop target with shared picker/drop validation, an avatar dropdown for Edit Profile/Logout, immediate avatar selection retaining name/email drafts, a single validated name/email save and visible provider names. Email stays active until confirmation; only the newest request can confirm, pending status survives reload, and failed delivery rolls back name/token edits. Alternative separate save actions were rejected for confusing feedback. Set/Change Password is collapsed and optional; changing an existing password requires its current value in both LiveView and the final controller POST. Successful changes revoke old sessions and derive the new session identity from server data. Comments, synthetic regressions and both-theme browser checks accompany the implementation; no production passwords are changed during verification. Dual-adapter/container CI passed; Azure 0e910f9 returned health 204 and its live dropdown was verified.
### D28. Prepare metered Azure model access
- **Choice/agent:** User requested Azure AI setup and actual prices. Codex registered Microsoft.CognitiveServices and created ai-stackbridge-byteforge (OpenAI/S0, Canada Central) in the existing StackBridge group; read-back succeeded and deployment list was empty. Choose metered managed inference over dedicated compute; no model, reserved capacity, keys or production settings changed. Retail API confirms GPT-5.4 nano 0.20/1.25, mini 0.75/4.50 and full 2.50/15.00 USD per million input/output tokens. Trade-off: Global Standard can process outside Canada, and current Canada Central GPT-5.4 quotas are zero; resource creation does not establish inference readiness. See docs/azure-ai.md for evidence and next steps.
### D29. Gate AI access on a five-dollar ceiling
- **Choice/agent:** Owner will spend at most US$5. Codex treats that as a total inference ceiling with no automatic renewal, disabled public access on the Azure AI resource and verified the change; no models or inference calls were enabled. Tags record the limit but do not enforce billing. Reject alerts-only enforcement; require a durable atomic reservation guard, bounded inputs/output including reasoning, conservative rates and a reserve before enabling calls. Failures may still be billed; do not release owner-budget reservations on uncertain outcomes. Existing app hosting is separate. Details and operational gate: docs/azure-ai.md.
### D30. Reserve lifetime AI spend before transport
- **Choice/agent:** User requested enforcement of D29. Codex implemented a shared database counter with atomic conditional reservation before each paid call, a US$4 operational ceiling leaving US$1 reserve, no automatic reset/refund and fail-closed missing/failed accounting. Fixed reviewed deployment rates, text payload/output bounds, disabled reasoning, no retries/redirects and expiring price approval bound exposure. Alternatives: memory counters, post-response accounting or alert-only limits can overspend after concurrency, crashes or timeouts. Local dev inference remains exempt; production remote access stays disabled pending quota, pinned deployments and explicit activation. User also requested token limits: Codex added offline o200k_base counting with verified bundled vocabulary and MIT-attributed pure Elixir BPE, a 2,000-token basic whole-prompt allowance plus distinct larger deployment limits, rejecting overflow before reservation. Synthetic concurrency/boundary, multilingual reference and planner tests verify limits and retained progress. 179 tests and dual-adapter CI passed; production-container RPC verified tokenizer/ledger. Azure bc702eb health returned 204; AI access stays disabled. docs/azure-ai.md states billing limits and recovery constraints.
### D31. Adapt practice without surrendering plan control
- **Choice/agent:** Owner requested a stronger Azure coach. Codex added explicit practice/order actions: one bounded unfinished exercise with 2–3 steps and evidence, or validated moves, previewed before atomic revision-checked acceptance. Completed work and notebooks remain intact; goal changes clear goal-specific tasks. Alternative automatic curriculum rewriting risks lost progress; mixed implicit actions caused an unwanted local-model move, now rejected by action-specific schema/domain rules. 184 tests and local real-model/browser acceptance, reload, studio and both-theme checks passed. East US 2 quotas/rates support GPT-4.1 mini Global and GPT-5.4 mini US Data Zone, but both deployments failed account-security review; an owner-approved Basic support case was submitted. No models/keys/paid calls or remote activation; US$5 total ceiling unchanged. See docs/coach-evaluation.md and docs/azure-ai.md. Azure quality comparison remains blocked. Release 174edcf passed dual-adapter/container CI and was selected in Azure; health 204 and new privacy disclosure 200 confirmed the running release.
### D32. Save starting skills and build toward evidence
- **Choice/agent:** Owner requested onboarding and project-based paths. Codex added authenticated first-path onboarding for email/social accounts, explicit self-rated skills or a beginner choice, and account-scoped reuse across goals/devices. Existing saved profiles migrate as onboarded. Curated project deliverables determine new default step order (tests alongside domain work); accepted orders remain authoritative. Goal-keyed bounded evidence is saved independently and only explicitly confirmed after relevant skills are ready; reopening a skill reopens readiness without deleting evidence. Alternative model-invented curricula or course completion as proof were rejected. The coach receives bounded declared skills but no notebook/project evidence. Owner also approved preserving the demo learning records under an existing account before resetting the other two accounts; identity credentials are never copied. Private account details and the historical resume stay outside git. 188 tests and local onboarding/evidence reload checks in both themes passed. Release 39631a9 passed dual-adapter/container CI and Azure runtime read-back. The approved demo preservation/reset passed a learning-data digest and unchanged-ledger check; re-registration, delivered email and first sign-in reached live onboarding. See docs/onboarding-milestones.md.
### D33. Validate the core with one ticket project
- **Choice/agent:** Owner questioned the platform premise and requested a concrete C#-to-Elixir walkthrough. Codex chose a synthetic ticket tracker, found disconnected exercises, and connected the Elixir goal to one behavior contract with C# comparisons, starting actions and checks. Generic API/frontend goals remain separate; no new platform features were added. A real local model proposed relevant practice but omitted repeated closure and ignored the requested step count. Rather than claim instructional correctness, Codex made curated project completion checks authoritative after acceptance and labeled model evidence supplementary. Synthetic browser rehearsal verified accepted guidance, retained required checks, notebook/completion, next action and schedule persistence; 189 tests passed. Alternative fully generated curricula or automatic grading would add uncertainty and scope. docs/core-walkthrough.md maps actual behavior and limits to the five organizer capabilities; recording/submission remain pending. No deployed learner records or paid inference were used. Release d286dc2 passed dual-adapter/container CI; Azure image read-back, health 204 and live guide 200 verified deployment.
## Anything else

- Official brief, taxonomy, stack tiers and original work-log template are retained in `starter-kit/`.
- A filtered, sanitized session snapshot is included under `evidence/`, with its export policy, provenance and tests. Raw sessions remain outside both repositories.
