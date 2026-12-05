# Verification

Verified on December 4, 2026 with Elixir 1.20.5 / Erlang OTP 29 on Windows.

## Automated

- `scripts/mix.ps1 precommit`: passed; 25 tests, including requirement customization, accepted-order retention, provider boundaries and move-execution regressions.
- `scripts/mix.ps1 compile --warnings-as-errors`: passed.
- Python session-exporter suite: 2 tests passed.
- `scripts/mix.ps1 format --check-formatted`: passed.
- `scripts/mix.ps1 assets.build`: passed.
- `git diff --check`: passed.

The checks cover proficiency gaps and estimates, fully covered goals, progress retained across goal changes, persistence and reloads, invalid profile values, clearing experience, optimistic locking, malformed or failed provider responses, step-ID validation, explicit prerequisite ordering, preview/acceptance and stale-proposal rejection.

## Browser

Checked in Edge against the running localhost application:

- Save an experience profile and build a path.
- Add Git proficiency and see the corresponding gap disappear.
- Complete functional programming and see the remaining estimate and next step change.
- Reload and recover the saved profile, skill and completion.
- Ask the unavailable local provider for a proposal: see a recoverable error with the path still present.
- Inspect the desktop layout visually.

The development database contains synthetic example data from this smoke test and is ignored by Git.

## Real-model verification — December 4

- Installed official Ollama 0.40.21 and Qwen2.5 7B Instruct (`845dbda0ea48`) locally.
- Real inference runs on the RTX 4060. No paid API credentials are needed.
- `scripts/mix.ps1 stackbridge.coach.check` calls the actual configured HTTP endpoint with synthetic data, verifies the requested positional changes and checks completion preservation without saving a profile.
- A successful warm move-based smoke check took 1,790 ms. This is one measurement, not a latency guarantee; initial model loads take longer.
- Browser: requested ExUnit immediately after Elixir and Phoenix last. The model proposed moves, the app computed `functional, elixir, exunit, ecto, phoenix`, and the preview showed the original path unchanged until acceptance.
- Accepted the proposal, then reloaded. The new order persisted, functional programming remained completed, and Elixir remained the next unfinished step.
- Earlier permutation-only outputs sometimes claimed the requested order but supplied another. Rejected them without saving; replaced that contract with bounded explicit moves and deterministic list manipulation.
- Structured outputs constrain shape and IDs; the domain additionally rejects invalid anchors and prerequisite violations. Natural-language interpretation can still be imperfect, so acceptance remains explicit.

## Appearance verification — December 4

- Visually checked both blue light/dark palettes in Edge.
- Light and Dark overrides survived reloads and were rendered as the initial HTML preference.
- The selector retained Dark through a LiveView progress update; the temporary synthetic progress change was then restored.
- System mode reported `light dark`, matched the current dark OS preference and rendered the dark blue action color. Native CSS handles subsequent OS preference changes without a JavaScript media listener.
- Left the preview in System mode.

## Submission audit and reboot verification — December 4

- Isolated demo: add, skip and restore Docker through the browser; disclosure remains open during edits.
- Narrow viewport: 390 × 844, client width and scroll width both 375; no horizontal overflow.
- Keyboard spot check: tabbing from Appearance reaches the profile goal without a focus trap. This is not a complete accessibility audit.
- After reboot: all 25 application tests and both exporter tests passed; the real-model smoke check passed in 9,679 ms.
- Full preserved history and sanitized evidence published to the private development repository and public submission repository; both initially matched `b7a9523`.
- Fresh Ubuntu CI passed in both repositories: [public run](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47345248982), [private run](https://github.com/PaulStSmith/StackBridge/actions/runs/47345244364).

## Guided learning expansion — December 4

- Guided learning expansion: 34 tests pass, including full catalog coverage, search, notebook validation/persistence, atomic completion, stale writes, unknown routes and coach prompt exclusion. Browser verified search, notebook flags/text after reload and explicit completion. Desktop light/dark and both mobile library/studio layouts checked; at 390 × 844 the client and scroll widths were both 375. These results supersede the earlier 25-test count.

## Accounts and deployment preparation — December 4

- 151 ExUnit tests pass locally, superseding the earlier count. Coverage includes independent profiles and notebooks, rejected cross-account and forged-owner writes, email/password/session flows, social identity linking, all three Assent authorization strategies with PKCE/state and OIDC nonce, invalid state, expired attempts and callback reuse.
- Required format check and warnings-as-errors compilation pass; browser assets build successfully. Public and private functions, callbacks, clauses and test helpers have in-code documentation or explanatory comments.
- Browser: registered a synthetic learner using the development-only mailbox, confirmed email, saved a path and private Elixir notebook/completion, reloaded, logged out, confirmed the public lesson showed no private notes, then signed in again and recovered saved work. No external email was sent.
- Library breadcrumbs show My path / Library, with a shared accessible trail in lesson views. Anonymous planner access redirects to sign-in; public course discovery remains available.
- Production uses PostgreSQL, a non-root release container, database health check, verified SMTP STARTTLS and Secure cookies. CI now checks both database adapters and boots the production container; results must be read back before claiming production-image verification.
- Google, GitHub and Microsoft have configuration, UI and validated identity/session boundaries. No real provider credentials, live callbacks, public hosting, SMTP delivery or multi-device hosted walkthrough have been verified. See `deployment.md` for setup and remaining checks.

## Skill artwork — December 4

Skill artwork: all 105 mappings pass local-asset/symbol coverage checks (152 ExUnit tests total). Browser checked branded and conceptual hex badges, Elixir search, both appearance themes and the lesson heading. At 390 × 844 the lesson client and scroll widths were both 375; no horizontal overflow. SVG provenance and licensing are recorded in `skill-icons.md`.

## Remaining submission work (current)

- Record and host the screen-only demo, under three minutes. The native recording selection overlay could not be controlled reliably through desktop automation; no completed video is claimed.
- Insert the hosted demo URL and submit the prepared form text.

## Hosted SMTP rollout � December 4

- Dedicated Zoho app credential authenticated successfully over certificate-verified STARTTLS and was transferred only to Azure settings.
- Azure health returned 204; anonymous planner access redirected to sign-in; production LiveView connected over WebSockets. Registration persisted an owned test account, but its initial confirmation hit `max_path_length_reached`.
- Corrected SMTP certificate chain depth to five, retaining CA and hostname verification. Local format check, warnings-as-errors compilation and all 152 tests pass. Public CI passed both database adapters and container checks; image publishing succeeded for `a1a2f5f`.
- Azure targets that immutable image and starts `/app/bin/server` directly; release-supervised migrations reported already up.
- After explicit approval of the Gmail destination, real Zoho confirmation and login messages arrived. Consumed confirmation, saved a path and Elixir notebook/evidence/completion, reloaded and logged out. Anonymous studio access did not expose the saved notebook. A separate in-app browser initially redirected to login, then consumed a newly delivered magic link and recovered the same profile, completed step and notebook/evidence. This verifies independent-browser recovery, not a physical second-device test.
- Social-provider callback status below supersedes the earlier pending setup. The planner currently labels persisted paths "Saved locally" even with hosted PostgreSQL; this wording is cosmetic and should be updated.

## Live social-provider verification � December 4

All checks below used the actual deployed HTTPS app, actual provider authorization/token callbacks and existing Neon-backed learning data; no mocked provider or database edit established a session.

| Check | GitHub | Google | Microsoft |
|---|---|---|---|
| Explicit consent and account linking | Passed | Passed | Passed; human passkey verification |
| Log out of StackBridge, then use provider login | Passed | Passed | Passed |
| Correct existing account restored | Passed | Passed | Passed |
| Existing path and completed Elixir step recovered | Passed | Passed | Passed |
| Private notebook and evidence recovered | Passed | Passed | Passed |

- GitHub initially refused an automatic merge with an existing email account, as designed. Recent email sign-in followed by explicit Account-settings linking succeeded.
- Google uses External/Testing with the approved test user; public production publishing is pending. Microsoft used the ByteForge personal account; organizational tenant policy/admin consent is outside this verification.
- Azure read-back confirmed all seven required provider setting names without exposing values; final `/health` returned 204. Dedicated OAuth credential values stayed in memory and Azure. The temporary transfer process was stopped and its nonce file removed.
- No application code changed in this setup. Existing 152-test/dual-adapter CI results remain the code baseline; live browser checks above verify the new external configuration.

## Deployed logo and provider branding � December 4

Live header visually verified in both light and dark themes; appearance restored to System. Server-declared PNG favicon returned 200/image/png and matched the approved logo byte-for-byte by SHA-256. Browser automation's injected favicon badge was excluded from that server verification.

GitHub confirmed its app-logo update after the upload/crop flow. Microsoft accepted its logo with HTTP 204. Google's ownership issue was resolved outside the rejected branding attempt: the exact DNS proof was already present when inspected; a fresh console showed verified branding. Published that verified brand and read back that it is shown to users, plus External/In production audience status. No duplicate DNS or OAuth credential/scope changes were made. This does not claim a new school-account sign-in test.

## Two-step login rollout � December 4

- 154 ExUnit tests pass; explicit format verification and warnings-as-errors compilation passed. Final CI run 47434874616 passed SQLite, PostgreSQL and production-container readiness; image run 47434876223 published the immutable `fcef822` release. A separate formatting correction was committed after the template formatter's first pass left whitespace; history was preserved.
- Deployed image `ghcr.io/paulstsmith/stackbridge:fcef822298f0f2feacf19a4b151240fb0e5d140b`. Health returned 204. Both email and password card states were visually reviewed in light/dark, all three provider images loaded, and Change email returned to the first step with the selected email retained.
- Live deliberately invalid password showed the generic error and retained the selected email for retry. Sending a login link with an empty password succeeded; the approved mailbox received the new message. Valid-password session creation and remember-me cookie issuance were verified with synthetic credentials in automated tests, without changing the user's production password.
- Link requests use server-selected email even if hidden inputs are forged. Unknown emails get the same response. Sensitive reauthentication remains pinned to the current user. The Remember me checkbox controls password-login persistence; emailed-link confirmation retains its own device-session choice. Appearance restored to System after live checks.


## User profiles and avatar privacy - December 4

- Profile editing stays on the existing `/users/settings` route inside the browser/authenticated pipeline and authenticated LiveView session. Its recent-authentication guard remains because email/password/provider linking share the page. No public profile or image bucket was introduced.
- 161 ExUnit tests pass: account isolation, unchanged credentials/email on name save, explicit external avatar selection, fixed provider image hosts, three identities on one account, checked logos, malformed crop rejection, saved crop reload and removal on source change. Format and warnings-as-errors checks pass.
- Local browser synthetic account: saved a name, selected a PNG fixture through the picker, adjusted zoom and horizontal position, saved/reloaded. Header/profile images loaded at 256px with circular presentation. Both themes reviewed; System restored. Original decoding stays in browser; server bounds PNG size/dimensions, validates chunk boundaries/CRCs and strips ancillary chunks. No original photos or raw sessions included.
- Gravatar reference: https://docs.gravatar.com/rest/hash/ . Hashes are disclosed as personal data, alongside IP/browser exposure. ANPD rights reference: https://www.gov.br/anpd/pt-br/assuntos/titular-de-dados-1/direito-dos-titulares . Policy describes actual operations and manual rights/deletion handling, without promising immediate backup erasure or legal certification.
- Existing social accounts require a fresh provider sign-in/link to populate previously discarded photo URLs. Microsoft basic OIDC may not supply a photo; no additional Graph permission requested. Current users can set a name or upload immediately.

Microsoft follow-up: official Graph v1.0 photo API supports delegated User.Read for personal accounts (https://learn.microsoft.com/en-us/graph/api/profilephoto-get?view=graph-rest-1.0). Added optional Import Microsoft photo, separate from ordinary sign-in scopes, with existing-link/recent-authentication checks, signed handshake intent, fixed own-photo Graph endpoint, bounded JPEG streaming/storage and no retained bearer token. Provider errors/absent photos preserve authentication and existing artwork. The Picture source option is explicitly labeled Use Gravatar. Later automated tests cover import binding, scope separation, own-photo requests and unavailable/oversized responses. Earlier basic-scope limitation describes the original rollout only.
Final optional-import suite: 165 tests passed; explicit format verification and warnings-as-errors compilation passed. Live Microsoft consent/photo retrieval is still separate from these synthetic boundary tests.

Profile release deployed: ghcr.io/paulstsmith/stackbridge:8c8eac194731c3bf546602cabb6b2146ca2c8d68. Final CI 47442136745 passed SQLite/PostgreSQL and production container/database readiness; image publish 47442137711 succeeded. Azure active-image read-back matched, /health returned 204 and /privacy returned 200 with the Microsoft photo and Gravatar disclosures. Edge blocked live account inspection because another extension panel was open; no live Microsoft User.Read consent or photo-success claim is made. The full crop/name flow and both themes were verified locally before deployment, with synthetic data.


## Profile interaction refinements - December 4

- Implemented D27: image drop target/picker, avatar dropdown, immediate picture selection with preserved name/email drafts, combined identity save, named provider icons and optional collapsed Set/Change Password.
- 166 ExUnit tests passed. Coverage includes unchanged-email name saves, invalid-email rollback, pending confirmation, newest-request invalidation, stable account ID, delivery failure, three provider labels/checks, current-password rejection in LiveView and direct POST, forged hidden email rejection and old-session revocation. Two native Node tests verify shared picker/drop routing, multi-file rejection, source limits and asynchronous cancellation without adding dependencies. CI runs these input tests as well.
- Local synthetic browser: menu opened, labels and placement reviewed, Escape closed it; switching to initials applied immediately while a name draft remained, selecting a fixture activated crop fitting, crop and combined name save succeeded, and Set Password expanded/collapsed without entering credentials. Drop zone reviewed in light/dark; System restored. No production password or email changed. Native OS file dragging itself was not automated; drop event routing is covered by the Node test and the picker/shared crop path by the browser.
- Name and requested email validate together. Confirmation is delivered to the new address; the original sign-in email remains active until the token is used. Repeated requests invalidate earlier links. A reported delivery failure rolls back database changes; delivery outside the database cannot itself be rolled back. The existing authenticated route and recent-authentication guard are retained.

D27 deployment: final verify run 47445644076 passed both adapters, the two Node input tests and production container/database readiness; image run 47445644209 succeeded. Azure selected ghcr.io/paulstsmith/stackbridge:0e910f9aa4aac41bc33b8a587357a1d58e14030f; health returned 204 after rollout. Live authenticated Library header displayed the new picture dropdown with visible Edit Profile/Logout, and Escape closed it. Local synthetic provider cards were also visually checked with GitHub/Google/Microsoft labels under their images in both themes. No production profile, password, email or linked identity was changed by this verification. Temporary preview tabs/processes were closed.


## Lifetime AI budget and offline input limits - December 4

179 ExUnit tests pass, with explicit formatting and warnings-as-errors compilation. Shared SQL reservations protect the final remaining slot across concurrent workers, persist across worker boundaries, retain failed-call reservations and reject missing accounting. Disabled access, expired pricing, unknown models, oversized prompts and token overflow cannot reach transport. Published English/arithmetic/Japanese token counts pass; long unbroken chunks use a safe byte upper bound. Budget-paused LiveView retains usable progress.

CI 47454971390 passed SQLite/PostgreSQL and production-container checks, including tokenizer reference counting and empty budget read-back through RPC in the running release. Publish 47454851029 succeeded. Azure selected bc702eb8a9aa9669c29fa0651be43dee7f36b54a; health returned 204 and AI public access remained Disabled. Production planner loaded, but the current account had no saved path; no production profile was created or changed to test coaching. No paid inference requests were made. Quota and remote activation remain separate from deploying these safeguards.
