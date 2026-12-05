# Staged curriculum generation

Open **My path → Design my curriculum** (`/curriculum`) after onboarding. The
existing skill path remains available as a foundation and notebook library.

1. Confirm a concrete destination, 1–8 distinct observable requirements (one per
   line), and constraints. The current skill profile supplies the starting point.
   The ticket project is prefilled for the Elixir goal; all brief text is editable.
2. Ask the model to propose 2–5 project milestones, their outcomes, related skills
   and dependencies. This sequence is generated, not copied from the curated path.
3. Review the milestones and explicitly develop the next one. Each request
   generates one compact lesson with an objective, a conceptual bridge, actions,
   observable checks, an estimate and a reviewed learning resource. Repeat until
   every milestone has lessons. A failed stage keeps the successful draft stages.
4. Review the complete curriculum against the original requirements and accept
   it explicitly. Until then, the saved curriculum is unchanged. Drafts live in
   the LiveView session; reload/disconnect may discard them.
5. Work through the lessons, save notes and evidence, then explicitly confirm
   demonstrated checks. Progress, remaining effort, daily sessions and the next
   suggested lesson update. This is self-assessment, not automated grading.

Generation reuses the configured model. The verified local setup is:

```powershell
ollama pull qwen3:8b
$env:STACKBRIDGE_LLM_MODEL = 'qwen3:8b'
.\scripts\mix.ps1 ecto.migrate
# Run server startup as a separate command; the Windows helper exits its shell.
.\scripts\mix.ps1 phx.server
```

The global default model remains unchanged. No cloud deployment or retraining
is needed. HTTP stages use the same 600-token limit, disabled automatic retries,
provider-failure behavior and paid-inference reservation gate as the existing
coach. An optional [Codex CLI backend](codex-backend.md) uses the same schema and
validation with separate byte/time bounds and the operator's Codex allowance;
it sends context to OpenAI rather than running a local model. A first attempt permitting two lessons failed at a real
stage; compact one-lesson requests subsequently completed. That observation does
not establish the provider's exact failure cause.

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
