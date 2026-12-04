# StackBridge demo: rehearsal and narration cues

**Superseded draft:** the guided learning platform now adds a course library and Learn/Practice/Prove workspace. These measured timings remain historical; revise and rehearse the cues and narration before a submission recording.

Status: rehearsed live on December 4, 2026; no recording or narration audio created. The user requested a preview before recording. Use only the application, synthetic data and the real local model.

## Measured rehearsal

Elapsed wall-clock times include desktop-tool round trips, commentary and a failed automation attempt to check a button as an HTML checkbox. That attempt did not change progress; clicking the button succeeded. These are observed rehearsal timings, not a finished video duration or fresh-profile benchmark.

| Milestone | Elapsed |
|---|---:|
| Save experience on the existing synthetic profile | 0:01 |
| Add SQLite to the path | 0:12 |
| Skip/restore SQLite; complete functional programming | 0:33 |
| Send real coach request | 0:41 |
| Valid proposal visibly available | 0:53 |
| Accept, change daily minutes to 60 and reload | 1:04 |
| Show light theme and return to System | 1:11 |

The proposal was first observed 13.544 seconds after submitting the request. This includes observation overhead, not exact inference latency. Git level 2 and Docker were already present. The rehearsal added SQLite, retained completion and accepted order after reload, and reduced the remaining schedule from 17 to 9 sessions when the budget doubled. Provider failure was not exercised in this rehearsal; previous failure checks remain documented in `verification.md`.

## Narrated recording plan: 2:40

Use `demo-narration.txt` as clean TTS input. Render each paragraph separately so pauses align with the cues below. Start around 140 words per minute; measure actual duration after synthesis. Hold each screen until its spoken section finishes. The 2:40 plan is a target, not a measured audio duration, leaving 20 seconds below the submission limit.

The script contains 287 whitespace-delimited words: about 123 seconds at 140 words per minute, leaving about 37 seconds for screen holds and model latency. This is a calculation, not synthesized audio. Pronunciation hints for the eventual TTS engine: C# is written as “C sharp”; pronounce API as letters and ExUnit as “ex unit.” Audition SQLite and Proxify before rendering the final track.

| Time | Screen action | Narration paragraph |
|---|---|---:|
| 0:00–0:12 | Show the header and starting-point form. | 1 |
| 0:12–0:37 | Enter C# API developer experience, choose Elixir web, set 30 minutes. Add Git at level 2, then save. Keep the saved values visible. | 2 |
| 0:37–0:59 | Show covered Git and gaps. Expand customization; select SQLite, add it, skip it, then restore it. | 3 |
| 0:59–1:20 | Show an exercise, DONE WHEN and estimates. Complete functional programming; show Elixir as next. | 4 |
| 1:20–2:01 | Enter “Move ExUnit immediately after Elixir and put Phoenix last.” Submit; hold while the real model responds. Show the preview and original order before accepting. | 5 |
| 2:01–2:24 | Accept, set 60 minutes/day, save and reload. Show completed functional programming, Elixir followed by ExUnit, and Phoenix last. | 6 |
| 2:24–2:40 | Switch Light, Dark, then System. Finish on the overview. | 7 |

## Preparation and honesty checks

- Use the isolated port-4001 workspace. Prepare a fresh synthetic profile before the final take; the rehearsal workspace already contains Git, Docker, SQLite, completion and accepted order. Do not reset the main database.
- Warm Ollama, but show the actual request, response and acceptance. If a call fails or exceeds the coach scene, retake or adjust the edit; never fabricate a proposal.
- Capture the application viewport only. Scroll to the theme selector before switching; locator-driven rehearsal selection changed the theme while the selector was outside the viewport.
- The script describes local single-user scope and curated prerequisites. Taxonomy category parents are not learning prerequisites.
- The main take demonstrates all five capabilities and appearance. It does not show provider failure. To add failure, rehearse a controlled failure in the isolated instance, shorten other scenes, and revise cues and narration. Do not label it rehearsed until observed.
- No source tour, test-output tour, slides or title cards are needed in this application-only take. The repository contains decisions, CI and sanitized agent evidence.
- After synthesis, measure every paragraph and the assembled track; adjust pauses before recording. Verify the exported video is below 3:00 and actions remain legible.
