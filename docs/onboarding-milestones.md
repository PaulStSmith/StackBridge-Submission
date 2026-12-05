# Saved starting skills and project milestones

Decision D32, December 4, 2026. Codex implemented the owner's direction to
collect current skills once and organize learning around observable project work.

New authenticated learners reach `/onboarding` from My path, regardless of whether
they used email or a social provider. They select known taxonomy skills and
self-rated familiarity, working proficiency or advanced proficiency, or explicitly
declare that they are starting fresh. Experience, goal, daily minutes and skills
are committed together. Skill-selector drafts are not persisted until submission;
reloading an unfinished questionnaire discards those drafts. Existing saved
profiles migrate as onboarded. Saved skills are account-owned, reusable across
goals/devices and editable through the starting-point review link.

The supplied taxonomy remains a list of skills, not a prerequisite graph. Curated
milestone definitions supply project deliverables for the three existing goals:

| Goal | Deliverables |
|---|---|
| Elixir web app | Tested domain, interactive interface, durable data |
| Backend API | Working endpoint, durable data, container and CI delivery |
| React frontend | Accessible responsive form, typed stateful application, browser journey test |

New default ordering follows those milestones, introducing ExUnit with domain
work. Accepted learner/coach ordering remains authoritative. Added requirements
appear in a project-extension milestone. Skipped requirements are excluded from
readiness; their omission is reflected in the milestone's active skill list.
Source-language proficiency does not automatically satisfy a target-language
requirement. These are curated project scaffolds, not arbitrary generated curricula
or a promise that a learner is production-ready after completing every card.

Milestone evidence is a bounded, escaped 2,000-character learner record keyed by
goal and milestone. Drafts can be saved before readiness. Confirmation requires
nonblank evidence and all active relevant skills covered by declared proficiency
or explicitly completed. It never marks skills complete automatically. Reopening
a skill reopens readiness while preserving the stored assertion/evidence; changing
goals retains both skills and goal-specific evidence. One optimistic update checks
account ownership and prevents stale writes. No model grades evidence.

Up to twenty declared skills are included in coach context for personalization.
Notebooks and project milestone evidence remain excluded. Existing malformed
output/provider failure/spending tests still pass; paid Azure access stays off.

## Verification

188 tests passed locally, covering first-path redirects, explicit beginner entry,
skill reuse, invalid forms, evidence readiness, reload persistence, reopening,
goal changes, stale/cross-account writes, custom requirements and private-context
exclusion. Existing coach and lifetime budget regressions remain green.
Browser checks used a synthetic local account: saved a C# skill, submitted
onboarding, saved draft domain evidence, reloaded, and verified retained skill and
evidence. Onboarding and milestone forms were visually checked in both themes;
appearance was restored afterward. Formatting and warnings-as-errors compilation
are required before the implementing commit. Hosted deployment and the approved
account reset are recorded separately after runtime verification.

The owner's historical resume was read locally as background. It is not bundled,
sent to a model, committed as test data, or treated as proof of current proficiency.
Account-reset scripts and credentials remain outside version control. Resetting
accounts must not reset the singleton lifetime AI spending ledger.

## Deployment and approved reset

Implementation `39631a9` passed public verify run
[47464345421](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47464345421)
on SQLite/PostgreSQL, including production-container migration/readiness checks.
Image publish run
[47464391940](https://github.com/PaulStSmith/StackBridge-Submission/actions/runs/47464391940)
succeeded. Azure's image was read back as
`ghcr.io/paulstsmith/stackbridge:39631a9d90f96a3938389b41d9903384a4e3cd1a`.
Health returned 204; the updated public privacy disclosure returned 200 and
contained this release's project-evidence text, confirming the new container.
The local real-model practice smoke check passed in 10,186 ms with unchanged
order/completion; the exercise was valid but generic, not a quality benchmark.

After explicit owner confirmation, one database transaction preserved the demo
learning row under the approved existing account and deleted only the other two
named accounts. Unexpected inventory/target data would abort the operation. A
digest of every learning column except ownership/revision matched before/after;
the lifetime AI ledger was verified unchanged. Credentials/social identities were
not copied. The app was restarted to disconnect deleted accounts' active sockets.
The owner's personal account was then re-registered through the live form, its
email arrived, and confirmation/sign-in landed on `/onboarding`. Its skill
assessment remains unsubmitted for the owner's review. Account addresses, raw
resume contents and maintenance scripts are intentionally absent from git.
