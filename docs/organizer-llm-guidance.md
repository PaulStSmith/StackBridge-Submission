# Organizer LLM guidance and local Codex proposal

Recorded on 2026-12-05 by Codex at Paulo's request. This note preserves the
organizer message separately from our interpretation and proposed implementation.

## Source and attribution

- Platform: Proxify Slack, thread in a channel whose visible name starts with
  `#hackathon-2…`; the full channel name is not visible.
- Sender: Julia Basysta.
- Recipient: Mahmoud (addressed by first name; full identity not shown).
- Message timestamp: **2026-12-05 at 06:48 local time**, America/Sao_Paulo
  (UTC−03:00), based on the screenshot's 06:48 and Paulo's clarification
  that it was today, local time.
- Evidence: screenshot supplied by Paulo in this conversation. The screenshot
  itself shows the time, but not the date or timezone.
- [Slack source link supplied by Paulo](https://proxify.slack.com/archives/C0CM2646JDD/p1796463553850749?thread_ts=1796463553.850749&cid=C0CM2646JDD).
  Channel ID: `C0CM2646JDD`. The link's message timestamp matches its
  `thread_ts`, so it points to the thread's parent message. Its encoded time is
  **2026-12-05 at 06:39:13.850749 local time** (09:39:13.850749 UTC),
  earlier than Julia's screenshot time of 06:48. Keep these timestamps distinct;
  this link is thread context, not verified as Julia's reply permalink.
  The Slack page has not been read; attribution and quoted text remain based
  on the supplied screenshot.
- The earlier message being answered is not visible, so its wording is unknown.

## Julia's message to Mahmoud

Transcribed from the supplied screenshot; emoji represented as text.

> Hey Mahmoud [wave]
>
> Judges score from your demo video and your code, so you don’t need us to set
> keys on a scoring machine. Use your own key while you build and record.
>
> Just mention in your README which variables to set if needed to run it locally.
> Also, for context, mention what purpose the LLM API call serves.
>
> Show the LLM feature working in your video. Judges also look at how it behaves
> when an LLM call fails, so make sure a missing or failing key gives a clear
> message rather than a crash.
>
> Hope this helps [smile]

## Paulo's direction and Codex's interpretation

In this project conversation on 2026-12-05 (individual message times unavailable),
Paulo proposed using **Codex CLI as StackBridge's AI backend**. He clarified that
the application and demo would run locally on his machine, where the CLI is
already installed. The immediate scope therefore does not require an installer
or a general CLI setup/login flow.

Codex initially interpreted the organizer message as guidance for the existing
Ollama setup. Paulo corrected that interpretation and identified the local Codex
CLI alternative. Codex then outlined a possible integration: invoke Codex
noninteractively for curriculum/coaching proposals, retain domain validation and
explicit acceptance, and report failed calls without losing saved progress.

This is a **proposed integration, not an implemented or verified change**.
Installation is known from the local command lookup; successful execution and
authentication for this application still need verification. Existing Codex
access remains subject to its account limits.

Julia did **not** explicitly approve Codex CLI, subscription authentication or
this architecture. Compatibility is our interpretation of her message and the
brief's LLM/agent wording, not an organizer statement about Codex.

## Follow-through if implemented

- Document the local Codex prerequisite and what its calls do in the README.
- Demonstrate a real successful call in the video.
- Preserve validation and acceptance before changing the learner's plan.
- Show a clear recoverable failure while saved plans and progress remain usable.
- Thread context link is recorded above; add Julia's direct reply link if obtained.

## Retrieving the Slack source

On mobile, open the thread, press and hold Julia's reply and choose
**Copy link** / **Copy link to message**. Copy the reply's own link rather than
only the parent thread link. On desktop, use the message's more-actions menu.
If locating it again, search for `"Judges score from your demo video"`, then
filter by Julia, the channel or `on:2026-12-05` as needed.
