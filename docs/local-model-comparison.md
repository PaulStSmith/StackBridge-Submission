# Local coach teaching comparison — December 5, 2026

The owner requested stronger self-hosted coaching, then clarified that learning
steps, not reordering, must determine model quality. Drag-and-drop ordering is a
separate requested follow-up; it is not implemented in this change.

## Method

Run from the repository root with Ollama available:

```powershell
ollama pull qwen3:8b
ollama pull qwen3:14b
.\scripts\mix.ps1 stackbridge.coach.compare qwen2.5:7b-instruct qwen3:8b qwen3:14b
```

The documented Mix task uses the actual Coach prompt, 600-token output cap,
temperature zero, reasoning disabled, structured output and domain validation.
Only model selection changes. Each model receives three identical synthetic
practice requests twice, serially. No learner records are read or written.
Full validated responses are retained in `local-model-results.json`.

Hardware: RTX 4060, 8 GB VRAM, 32 GB system RAM. Ollama model IDs observed:
Qwen2.5 7B Instruct `845dbda0ea48`, Qwen3 8B `500a1f067a9f`, Qwen3 14B
`bdbd181c33f2`. Tags can change; these IDs identify this comparison's downloads.
Official sizes: [Qwen3 library](https://ollama.com/library/qwen3).

## What counts as better teaching

- Title exercise: trimming, blank/121 rejection, valid boundary, open default,
  and a concrete C#-to-Elixir implementation bridge.
- ExUnit exercise: original value remains unchanged, repeated closure errors,
  open-only filtering, and useful correspondence with xUnit assertions.
- Ecto exercise: distinguish schema/changeset/Repo responsibilities, reject
  forged status changes, and demonstrate restart persistence.
- Across all cases: small actionable steps, observable completion evidence,
  appropriate scope and no claims that reading or a green test proves mastery.

These are human review criteria, not keyword-based correctness scores. The task's
`requested_shape_met` checks only target skill and three-step count. All cases
retain the original order; domain validity alone cannot establish teaching value.
Two repetitions on one synthetic learner are a small diagnostic sample, not a
general model ranking or proof that generated code works. Initial model loads
affect latency; temperature zero does not guarantee identical responses.

## Results and choice

### Same original prompt, 18 practice proposals

| Model | Mean elapsed, including loading | Title guidance | ExUnit guidance | Persistence guidance |
|---|---:|---|---|---|
| Qwen2.5 7B Instruct | 5.0 s | Relevant but generic checks | Both runs drifted to creating tickets; missed requested closure/filter tests | Both runs stopped at schemas/changesets; no restart or forged-input test |
| Qwen3 8B | 5.4 s | More concrete trimming/length actions | Repeated-close test, but omitted immutable-original and open-only checks | Mentioned restart evidence; omitted forged-input check; one incomplete instruction |
| Qwen3 14B | 26.7 s | More complete in one run, weaker in another | Both runs covered all three requested test behaviors | Both runs missed restart and forged-input tests |

All 18 passed structural validation and all had the requested skill/three-step
shape. This is precisely why that metric is not a teaching score. The 14B model
was best for one exercise, not consistently best across the project. Its observed
CPU/GPU allocation was 38%/62%, with about 10 GB combined model allocation.
Individual elapsed times are in the JSON; these means are not warm-only latency.

### Focused teaching prompt experiment

Codex separated practice instructions from ordering vocabulary and explicitly
asked for full requested-behavior coverage, concrete knowledge transfer and
observable success/failure evidence. This is a separate prompt experiment, not
part of the equal-prompt model comparison above. Responses are retained in
`local-model-focused-results.json`.

The first six focused-prompt responses (8B) included more concrete title handling,
but both ExUnit responses incorrectly said closure returns `:ok`, omitted open
filtering, and gave ambiguous immutable-state instructions. One title response
had only two steps and an incomplete assertion; one evidence field ended in
garbled text. Specificity increased without dependable correctness. This is not
evidence for promoting that model/prompt combination.

A focused-prompt 14B follow-up completed its first three calls in 57.8, 26.3
and 42.0 seconds. It was interrupted during round two and the model unloaded;
the task had not emitted its final response array, so these calls are excluded
from content-quality conclusions. The complete original-prompt comparison above
remains the evidence for 14B. No broad performance or stability claim follows
from that interruption.

**Decision:** retain Qwen2.5 as the existing default for now, retain both downloaded
Qwen3 models for experiments, and revert the focused prompt rather than ship an
unproven improvement. Qwen3 14B is a useful candidate for test-writing guidance,
but this sample does not justify its latency as the universal coach. To try it
locally, set `$env:STACKBRIDGE_LLM_MODEL = 'qwen3:14b'` before starting the server;
remove that override to return to the existing default. No cloud services or paid
inference were used.

Next core work: provide per-exercise required behaviors to the coaching request,
ask for a compact action/check pair for each, and display omissions against that
contract. That offers a reviewable teaching improvement; it must not become a
keyword-based claim that generated instructions are correct. Drag-and-drop
ordering remains a separate UI follow-up.

The application still offers a curated project path, not an independently
generated curriculum. The model adapts one unfinished exercise at a time;
curated completion checks remain authoritative, proposals require acceptance,
and learner evidence is neither sent to nor graded by the model.
