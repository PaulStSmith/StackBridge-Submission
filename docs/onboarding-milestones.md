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
output/provider failure/spending tests still pass; paid HTTP inference stays off.

## Verification

188 tests passed locally, covering first-path redirects, explicit beginner entry,
skill reuse, invalid forms, evidence readiness, reload persistence, reopening,
goal changes, stale/cross-account writes, custom requirements and private-context
exclusion. Existing coach and lifetime budget regressions remain green.
Browser checks used a synthetic local account: saved a C# skill, submitted
onboarding, saved draft domain evidence, reloaded, and verified retained skill and
evidence. Onboarding and milestone forms were visually checked in both themes;
appearance was restored afterward. Formatting and warnings-as-errors compilation
are required before the implementing commit. Account preservation decisions are recorded in the decision log.

The owner's historical resume was read locally as background. It is not bundled,
sent to a model, committed as test data, or treated as proof of current proficiency.
Account-reset scripts and credentials remain outside version control. Resetting
accounts must not reset the singleton lifetime AI spending ledger.

## Resume import

Onboarding has manual controls beside a document drop area (stacked on mobile). Drop a file up to 5 MB to process it immediately, or choose a file and click Apply resume to send locally extracted text to the signed-in Codex CLI account, regardless of the selected coach backend. Upload percentage is followed by an indeterminate reading/CLI status. Review matches and the proposed experience summary, then choose Apply these suggestions; new skills use suggested Familiar/Working/Advanced levels and existing levels are retained. Nothing persists until Save my starting point. A resume is evidence for self-assessment, not verified mastery.

Requires Python on PATH and `pypdf` for PDFs. Text, HTML, RTF, DOCX, ODT and text-based PDF are readable; scanned PDFs need OCR and legacy binary documents need export. Documents with over 40 PDF pages or 24 KB extracted UTF-8 text are rejected. The picker accepts any file, but unreadable files return a recoverable error. Original uploads and temporary extraction copies are removed after processing; raw resume text is not stored in profile data. Only the explicitly reviewed skills, levels and experience summary are saved with the profile. CLI availability and normal account limits apply. Production CLI enablement follows the existing development-only gate.

Proficiency matching uses concrete resume responsibilities: a mention alone suggests Familiar; independent delivery supports Working; explicit design and troubleshooting can support Advanced. Titles and years alone do not establish a level. Suggestions remain editable self-assessment estimates, not verified mastery. Invalid levels and duplicate skill IDs reject the proposal.

The optional “How have you used these skills?” field below skills describes projects, work or study. It supports up to 2,000 characters, reloads from the saved profile and stays editable in the skills editor. CLI proposes a concise first-person summary using only resume-supported facts and omitting identifying details; applying the preview replaces the experience draft, and the normal Save action persists it.

## Start learning from onboarding

**Let’s start learning** saves the starting point, then opens curriculum generation using the signed-in Codex CLI regardless of the practice coach backend. The selected project objective and curated observable deliverables become the initial brief. Milestones and their lessons develop sequentially without additional clicks; the complete result stays a proposal until accepted. Saved skills, experience, proficiency and availability inform generation; notebooks and evidence are excluded. A failed stage stops generation and offers an explicit retry, preserving successful draft stages and saved work. Normal reloads do not repeat inference. Edit Skills keeps its existing save behavior.
