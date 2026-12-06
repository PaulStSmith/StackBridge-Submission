# Staged curriculum generation

Onboarding’s **Let’s start learning** saves the learner’s skills, proficiency,
experience, project objective and availability, then generates a complete proposal
through the signed-in Codex CLI. Existing learners can use **My path → Design my
curriculum** (`/curriculum`) to edit the destination and requirements first.

1. Define the program objective, observable acceptance criteria and constraints.
2. CLI supplies a Before you build section with concrete tooling, project-scaffold
   commands and verification, then plans a sequential course: objective and missing prerequisites, cumulative
   development steps, then integration/tests and preparation for evaluation.
   Every development step depends on its immediate predecessor.
3. CLI chooses how many lessons each step needs from this learner’s actual
   background. Lessons teach necessary concepts with explanations/examples,
   a bridge from known skills, actions, a cumulative program deliverable and
   checks. There is no one-or-two-lesson instructional target.
4. Onboarding develops all stages automatically; the manual designer can still
   expand stages individually. Review technical accuracy and accept the full
   proposal explicitly. Failure preserves successful draft stages for explicit
   retry. Reloading discards an unaccepted draft without restarting inference.
5. Work through the lessons in order. Save notes anytime; confirming a newly
   taught lesson requires earlier lessons to be demonstrated first. Historical
   compact curricula retain their existing completion behavior. Completion is
   self-reported evidence, not proof that code ran or mastery was established.
6. Use **Review your program with CLI** during development and after completing
   the lessons. Paste the source and tests with filename headings. Reviews are
   code reviews: prioritized findings, file/line references where established,
   confidence, requirement coverage and concrete next changes. Final evaluation
   requires all lessons to have completion evidence. Save feedback explicitly;
   it never changes the plan or completion flags automatically.

CLI inference uses the operator’s account allowance and sends context to OpenAI.
The existing adapter disables tools: review is static inspection of the supplied
source, not filesystem access, compilation, test execution or certification.
Only explicitly submitted source and completion flags enter review; private
notebook/evidence text stays excluded. Submitted source is not persisted with
feedback; its SHA-256 identifies the reviewed snapshot. Saved feedback survives
reloads and goal changes and is separated by curriculum identity. Later progress
is labeled as changed. Previous reviews do not certify subsequently changed code.

Run `mix ecto.migrate` before using the new `curriculum_reviews` persistence field.
Normal CLI setup remains in [Codex backend](codex-backend.md). The manual HTTP
backend retains its 600-token spending bound and may be unsuitable for long
teaching responses; that allowance was not raised silently.

Response safety guards allow up to 32 steps and 64 lessons per step, with up to
4,000 characters of teaching per lesson; these are resource limits, not requested
course sizes. CLI retains its 64 KB output and timeout bounds. Oversized output
fails rather than silently truncating lessons. Code submissions are currently
limited to 16 KB UTF-8 to fit the adapter’s 32 KB request bound; include relevant
source and tests, and expect uncertainty when a full project does not fit. Large
repository ingestion and executable evaluation are not implemented. Review
history retains the latest ten saved reports per curriculum.

## What is grounded and what must be reviewed

The prompt receives declared experience, up to twenty known skills, completed
skill labels, daily time, the confirmed brief, available resource labels and the
current milestone. It excludes account identity, existing notebooks, project
evidence and curriculum lesson notes/evidence. Available vocabulary comes from
the selected technology goal plus declared skills; choose the matching goal on
My path first. This is a bounded small-project curriculum, not an arbitrary
degree program or an unrestricted search across unknown technologies.

Resources resolve through the reviewed library: the model cannot introduce URLs.
Short reference notes address known Ecto/EF Core confusions, checked against
[Ecto's component overview](https://hexdocs.pm/ecto/Ecto.html) and
[EF Core change tracking](https://learn.microsoft.com/en-us/ef/core/change-tracking/).
These are reviewed snippets, not live retrieval of entire courses. In particular,
EF Core change tracking must not be described as inherently immutable, and an
Ecto changeset alone does not save a record.

Pure domain validation checks bounds, known skills, complete behavior-reference
coverage, ordered dependencies and all expanded stages. **A behavior ID attached
to a lesson does not prove that the instructions teach it correctly.** The review
page and accepted plan retain the original requirements as the completion
contract. Curriculum generation is implemented; autonomous instructional quality
assurance and code grading are not claimed.

## Preservation and concurrency

The additive migration creates empty `curricula` and `curriculum_records` maps.
Acceptance updates only the authenticated profile's curricula map with optimistic
locking. It does not rewrite skills, skill completion, accepted coach exercises,
milestone evidence or existing notebooks. Concurrent edits invalidate a draft
rather than overwrite newer work. A changed goal retains every curriculum and
lesson record for returning to that goal later.

Each goal has an active generated curriculum. Replacing it archives the previous
lesson text; its notes, evidence and completion remain readable in **Previous
curricula and retained notebooks**. Canonical content hashes identify lessons:
identical content reuses its record, changed content gets a fresh record and
never inherits a different exercise's completion claim. Old records are retained.
Generated-lesson completion never silently declares a taxonomy skill mastered.

## Verification — December 5, 2026

- 197 ExUnit tests pass. Coverage includes the complete LiveView flow, reload,
  explicit acceptance, preservation, regeneration/history, goal changes, forged
  ownership, stale proposals/writes, malformed model JSON/references/graphs,
  provider failure, explicit retry and disabled remote inference.
- `mix stackbridge.curriculum.check` generated the entire C# → Elixir ticket
  curriculum using local Qwen3 8B, reviewed its structural contract, then verified
  acceptance and notebook persistence in a short rolled-back SQL transaction.
  The synthetic account and records did not remain. Inference ran before opening
  that transaction so model latency did not hold SQLite's write lock.
- Final grounded run: five milestones/lessons, 32,259 ms including all model
  stages and the persistence check. See [full synthetic result](curriculum-real-example.json).
  This is one measurement, not a statistical latency or teaching-quality result.
- Human inspection still found weak suggestions: status protection is sometimes
  described as rejecting invalid values rather than rejecting external status
  assignment, and early lessons omit explicit trimming checks that appear later.
  Do not treat the saved example as an expert-approved curriculum.
- A separate synthetic browser account displayed the real output in light/dark
  themes; lesson notes, evidence and completion survived reload, while its original
  skill notebook/completion remained intact. Appearance was restored to System.
  The user's personal and existing demo accounts were not edited.

The real-model check can be repeated without permanent learner changes:

```powershell
$env:STACKBRIDGE_LLM_MODEL = 'qwen3:8b'
.\scripts\mix.ps1 stackbridge.curriculum.check
```

## Code-review verification — December 6, 2026

The real CLI reviewed intentionally defective synthetic `lib/ticket.ex` in about
16 seconds. It identified missing title normalization/validation, repeated-close
handling and open-only filtering at the supplied function locations. It also
identified absent persistence, interface and tests, without claiming execution.
[Full static report](code-review-example.json) retains requirement assessments
and prioritized findings. Completion flags in that check were simulated solely
to exercise the final-review gate; no learner code was executed, no real learner
was read and no review was written to the database.

The first expanded teaching run exposed premature full-program integration in an
early milestone. Expansion now receives the whole course sequence, prior program
deliverables and an explicit final-step flag. A second run produced six steps and
17 lessons in 134,320 ms and verified persistence in a rolled-back transaction;
its first step defines acceptance skeletons and its last performs integration.
Inspection also exposed missing explicit project-scaffold instructions; the
current outline schema therefore requires concrete setup prerequisites before
any coding lesson. The accompanying [project example](project-curriculum-example.json)
records real synthetic generation, not an independently certified course.

Automated checks cover more than two lessons per step, predecessor dependencies,
ordered completion with editable drafts, setup-contract validation, real CLI
request shaping, full UI review/save/reload, rejected stale/cross-account writes,
malformed feedback and provider failure. Model output still needs human review
for technical correctness and whether its explanations are sufficient.

The final prerequisite-aware CLI run produced six steps and 15 lessons in 142,377 ms, including concrete tool checks, project scaffolding and test/server verification instructions. Acceptance and persistence were again verified with all synthetic database writes rolled back. The linked project example is this final run. Its lesson counts were 3, 2, 2, 2, 3 and 3, chosen by CLI for the synthetic learner.

Final `mix precommit` under the normal signed-in user passes all 224 tests. The stale OAuth assertion now checks saved experience on onboarding; native cancellation passes under that user rather than the restricted test identity. Formatting and warnings-as-errors compilation pass.
