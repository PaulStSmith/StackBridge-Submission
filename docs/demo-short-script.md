# StackBridge: three-minute submission cut

This cue sheet is a retake plan. A **2:56.72 local export is now complete**; see [recording verification](demo-recording.md). Use the
[complete presenter walkthrough](demo-script.md) for the full product tour.
The latest real Codex browser run took about 45 seconds of model waiting, but
latency and milestone count vary. Target 2:58; verify the exported recording is
strictly within the three-minute limit. Keep the complete product tour separate.

## Prepare the take

- Use a fresh synthetic learner on the working Codex instance at
  `http://127.0.0.1:4000`. Sign in and finish onboarding before recording. Save
  C# advanced and Git working, with the Elixir goal and 30 minutes/day.
- Seed the original Elixir notebook through the UI, as described in the full
  guide. Leave functional programming unfinished and no curriculum accepted.
  The current rehearsal account is already progressed; do not describe it as fresh.
- Prepare the exact three-field ticket brief from full-guide step 7 for paste.
  Prepare the clearly labeled rehearsal notebook/evidence from step 11.
- Rehearse Add to path / Skip / Restore before taking the video. If needed,
  leave SQLite skipped after the demonstration to return to the original active
  requirements before generation. Counts should match the actual final state.
- Start the optional failure instance below before recording. Confirm its page
  can show the same synthetic account and saved workspace. Do not make new
  credentials, revoke a provider or sign out of Codex to manufacture a failure.
- Capture only the application. Keep terminal commands and mailbox/provider
  authentication outside the take. Do not include secrets or unrelated tabs.

## Prepare the controlled failure scene

This scene was subsequently captured in the recorded cut. The setup below is retained for retakes.
In a **separate ordinary terminal**, from the repository root:

```powershell
$env:STACKBRIDGE_LLM_BACKEND = 'codex'
$env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
$env:STACKBRIDGE_CODEX_EXECUTABLE = Join-Path (Get-Location) '.tools/intentional-missing-codex.exe'
if (Test-Path -LiteralPath $env:STACKBRIDGE_CODEX_EXECUTABLE) { throw 'Choose a nonexistent fixture path.' }
$env:PORT = '4001'
.\scripts\mix.ps1 phx.server
```

This second instance uses the same local development database but deliberately
cannot launch Codex. It does not change the working server's environment or
Codex account. It remains bound to loopback. Use the same hostname as the main
take: `http://127.0.0.1:4001/curriculum`. Cookies may allow the same session; if
not, complete an ordinary synthetic-account sign-in through its development
mailbox before recording. Avoid personal accounts and OAuth on the failure port.

Visit the failure page **after accepting/saving the main curriculum**, or reload
it then, so its snapshot includes that saved state. Expand the replacement brief,
fill it, request milestones, and verify the expected unavailable message plus
retained accepted curriculum. Return to port 4000 afterward. Stop only the
failure terminal with Ctrl+C when finished. A later normal launch must not inherit
that terminal's intentionally bad executable override.

## Cue sheet

Use [demo-narration.txt](demo-narration.txt) as eight clean TTS paragraphs. Render
paragraphs separately and measure the synthesized durations; speed is only a
starting estimate. Keep screen actions synchronized with the actual voice.

| Target time | Action | Spoken paragraph |
|---|---|---:|
| 0:00–0:12 | My path: show the app and C#→Elixir destination. | 1 |
| 0:12–0:35 | Show known C#/Git, experience and goal; change/save daily time back to 30 with Update my path. Show covered Git and remaining gaps. | 2 |
| 0:35–0:55 | Customize: SQLite → Add to path → skip → restore. Simulate completing functional programming and show next/remaining work. | 3 |
| 0:55–1:10 | Design my curriculum; paste destination, three requirements and constraints. Submit the real request. | 4 |
| 1:10–2:05 | Review the real outline. Develop every milestone explicitly and show one bridge plus checks while requests run. Keep proposal-not-applied visible. | 5 |
| 2:05–2:28 | Accept; save first lesson's labeled sample notes/evidence and simulated completion; reload. Show retained notebook/next lesson, then original skill notebook if time allows. | 6 |
| 2:28–2:46 | Open the prepared unavailable instance, request a replacement, show its clear error and the retained accepted work. | 7 |
| 2:46–2:58 | Return to working curriculum, leave System appearance, show saved next action and finish. | 8 |

The waiting allowance is included in the cue sheet, not added afterward. Do not
accept a stage before reviewing the actual response merely to satisfy a timestamp.
A five-milestone response or slow request can overrun this plan. Retake/rebalance
the scenes if necessary. Never fabricate a response, splice a saved proposal in
as a new generation, or call a not-yet-rehearsed failure scene verified. If edits
shorten waiting, clearly disclose that and preserve the real request/result/
acceptance sequence; check the recording rules before choosing an edited take.

## What this cut proves

| Required capability | Visible proof |
|---|---|
| Store the starting profile | Saved experience, skills, goal and daily time; profile save in view. |
| Gap analysis and requirement edits | Covered Git, target gaps, add/skip/restore. |
| A learning path | Concrete project contract and generated milestone/lesson proposal. |
| Progress and next action | Explicit simulated completion, changed remaining work/next lesson and reload. |
| Real LLM integration and recovery | Real Codex stages with acceptance; controlled unavailable backend retaining work. |

Authentication, avatars, social linking, all library details, curriculum history,
secondary goals and the source/evidence tour belong in the full walkthrough,
not this cut. The short video should demonstrate a useful core rather than try
to enumerate every extension. The model does not execute or grade the learner's
project, and the proposed curriculum is not a complete programming course.

## Narration timing and pronunciation

The clean text contains 362 whitespace-delimited words. At 140 words/minute
that is about 155 seconds of speech, before synthesized pauses. Speech
and model waiting overlap; the actual voice, clicks, scrolling and waits still
need a timed rehearsal. The recorded export and measured media durations are documented separately in the recording verification.

Pronounce C sharp, ex unit, E F Core, Ecto, Phoenix LiveView and S Q Lite
consistently. Audition Elixir and Proxify in the selected voice. Finish below
three minutes with legible actions; do not solve overruns by making the speech
uncomfortably fast.
