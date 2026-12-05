# StackBridge: complete presenter walkthrough

Prepared December 5, 2026. This is the **full product tour**, with actions,
spoken explanation and visible checks. Allow roughly 20–30 minutes plus sign-in
and model waiting; this duration is a planning estimate, not a timed rehearsal.
For the submission, use the separate [three-minute cut](demo-short-script.md)
and [clean TTS narration](demo-narration.txt). Do not try to fit this entire tour
into the hackathon video.

The main curriculum flow was exercised in Edge with real Codex generation;
[verification](verification.md) records what passed. Optional branches below are
a presenter runbook, not a claim that every branch was rehearsed in that session.
A narrated short cut is now recorded; see [recorded demo](demo-recording.md). The full optional tour remains a presenter runbook.

## Before presenting

1. Use an ordinary Windows terminal, without administrator elevation. To start:

   ```powershell
   $env:STACKBRIDGE_LLM_BACKEND = 'codex'
   $env:STACKBRIDGE_CODEX_MODEL = 'gpt-5.6-sol'
   .\scripts\mix.ps1 phx.server
   ```

   If the server is already running with Codex, leave it running. The Windows
   helper exits its invoking shell; launch commands in separate invocations.
   See [Codex setup](codex-backend.md) if installation/login needs attention.
2. Prepare a fresh synthetic account for a beginning-to-end presentation.
   Example: `stackbridge-tour-01@example.invalid`; change the suffix for each
   fresh run. Development messages appear in `/dev/mailbox`, not an external inbox.
   Never delete/reset personal or preserved demo accounts to prepare a take.
3. Use `http://localhost:4000` consistently if showing real social providers:
   their registered callbacks use localhost. The already-open synthetic rehearsal
   uses `http://127.0.0.1:4000/curriculum`, has an accepted curriculum and sample
   completion, and is suitable for inspection rather than a fresh generation take.
   These hostnames have separate cookies. Do not switch between them mid-story.
4. Keep real email addresses, mailbox contents, password-manager popups, provider
   tokens and terminal logs outside the recording. Use your own approved provider
   test account for the optional social branch; do not accidentally link a real
   identity to a disposable learner. The core tour needs no social login.
5. Open this script on a second screen. Prepare the three brief fields below for
   pasting. Use a readable viewport and hide unrelated browser tabs/notifications.
6. A normal run generates 2–5 milestones. The latest rehearsal generated four
   and used about 45 seconds of observed waiting across all stages. Titles,
   lesson count, timings and estimates may change. Follow the actual proposal.

Opening explanation:

> StackBridge helps an experienced developer turn an existing skill set into a
> concrete project in a new stack. Today the starting point is C sharp, and the
> destination is a small support-ticket application in Elixir. We will define
> the behavior, review a generated curriculum, and keep a trail of work and evidence.

## Main path: from sign-in to a saved curriculum

### 1. Create a learner account

**Do:** Open `/users/log-in`. Point to the Email field and the Google, GitHub and
Microsoft buttons. Choose **Sign up**, enter the synthetic email and click
**Create an account**. Open `/dev/mailbox` in a separate tab, choose only that
account's new message, and follow its link. Choose the offered confirmation/login
option. If confirmation lands on the profile page, use **My path** to continue.

**Say:**

> An account owns the starting skills, learning paths and notebooks. A password
> is optional: an email link can establish the session. In this local setup the
> message goes to a development mailbox. This is not an external email delivery test.

**Check:** The new learner reaches onboarding when opening My path. A fresh
account must not display another learner's notes or completed work.

### 2. Declare the starting point once

**Do:** In **Current skill**, add **C#**, **Advanced**; add **Git**, **Working**.
Enter the experience below. Choose **Build an Elixir web app** and 30 minutes/day.
Click **Save my starting point & build my project path**.

```text
Experienced C# developer using xUnit and EF Core; new to Elixir.
```

**Say:**

> I declare the skills I already use and the experience I want to build on.
> These levels are my assessment. C sharp experience helps explain Elixir, but
> it does not automatically make me proficient in Elixir. My starting point is
> saved so I do not have to describe it again for every project.

**Check:** My path displays C# 3, Git 2, the Elixir goal and the saved experience.
For a learner with no prior skills, show the alternative **I am starting fresh;
I have no skills to add yet** instead of inventing a proficiency.

### 3. Explain the foundation path and its gaps

**Do:** On **My path**, show **Your starting point**, the covered-Git message,
the unfinished skill cards, estimates and **UP NEXT**. Point to the ticket project
and its observable behavior. Do not assume a fixed session count.

**Say:**

> The foundation path separates what I already cover from the gaps ahead.
> Git is covered; Elixir, testing, the interface and persistence still need work.
> Each card has an action and a definition of done. These initial requirements
> and prerequisites are curated. Proxify's taxonomy supplies the vocabulary;
> its category hierarchy is not treated as a learning prerequisite graph.

**Check:** Read one actual action and its DONE WHEN text. Explain that these
estimates support planning and are not measured predictions of learning speed.

### 4. Add, skip and restore a learning requirement

**Do:** Expand **Customize this goal**. Select **SQLite** in **Learning requirement**
and use **Add to path**. Find its new card, use **Skip for this goal**, then
**Restore** in the skipped list. Read the actual labels if they include the skill
name. Leave the chosen final state visible; this may change counts and estimates.

**Say:**

> I can extend the goal with another skill, or skip and restore a requirement.
> This changes the active path, not my history. Removing a requirement from this
> goal does not erase an existing notebook or completion record.

**Check:** SQLite appears, disappears from active work when skipped, and returns
when restored. Do not present an added requirement as a declared proficiency.

### 5. Open the learning studio and save an original notebook

**Do:** Open the Elixir card's **Start learning** link. Walk down **Learn**,
**Practice**, **Prove**, then the notebook. Read the resource provider/format and
open **Open learning material** in its new tab; return to StackBridge. Save:

```text
Original skill notebook: compare C# object mutation with returning a new Elixir value.
```

**Say:**

> Learn links to an attributed resource on its original provider's website.
> Practice gives me a small project action. Prove records what I observed.
> StackBridge is not hosting these courses or checking external course completion.
> My private skill notebook belongs to this skill and remains available when the
> plan changes. Notebook and evidence text are excluded from coach prompts.

**Check:** Click **Save notebook**, reload, and show the saved text. Opening the
course alone must not mark anything complete. Leave the reading/practice flags
unchecked unless explaining them as a synthetic rehearsal.

### 6. Demonstrate foundation progress

**Do:** Return to My path. For this synthetic demonstration, toggle the functional
programming card complete. Observe **UP NEXT** and remaining effort. To show the
normal learning route, explain that the studio also offers **Save & complete step**.

**Say:**

> For this rehearsal I am simulating completion so we can see the progress
> controls work. The next unfinished action and remaining estimate update.
> Completion is a learner assertion; StackBridge has not executed my code or
> independently certified that I understand functional programming.

**Check:** The completed card stays marked after reload. Leave the Elixir notebook
saved in step 5 untouched. Keep this simulation explicit in recorded narration.

### 7. Confirm the generated curriculum's destination

**Do:** Click **Design my curriculum**. If revisiting the current rehearsal,
click **Open my curriculum**, then expand **Design a replacement curriculum**.
Enter the following exact sample inputs.

**What do you want to be able to build?**

```text
Rebuild a small C# support-ticket tracker in Elixir with SQLite and LiveView.
```

**What must it do? One observable requirement per line**

```text
Trim titles; accept 1–120 characters; reject blanks and 121 characters; new tickets start open.
Closing returns a closed copy and leaves the original unchanged; repeated close returns {:error, :already_closed}.
List only open tickets; persist closed status after restarting; reject forged status input.
```

**Constraints and boundaries**

```text
Local-only synthetic project; free English resources; no authentication, email, billing or distributed services.
```

**Say:**

> Now I move from the foundation skill path to a project curriculum. The starting
> point is reused from my profile. I supply a destination and behavior that we can
> observe, including failure cases and the boundaries of the exercise. We are
> rebuilding familiar business behavior, not asking for a generic list of courses.

**Check:** The page shows the saved starting experience. Distinguish the exercise's
no-authentication constraint from StackBridge's own account feature. There is no
embedded C# reference server or generated runnable ticket app inside StackBridge.

### 8. Generate and review the milestones

**Do:** Click **Confirm brief & propose milestones**. Show the loading indicator,
then **PROPOSAL · NOT APPLIED**. Read each actual milestone's outcome, dependencies
and requirement coverage. The rehearsal sequence was domain rules → ExUnit →
persistence → LiveView, but do not recite it if this run returns another sequence.

**Say:**

> This is a real Codex request. The CLI runs under my normal Windows user without
> administrator elevation, and inference goes to OpenAI through the signed-in
> Codex account. The model proposes the project milestones. StackBridge checks
> their structure, known skills, coverage references and dependency order.
> A valid structure still needs a human review for useful and correct teaching.

**Check:** No new accepted curriculum exists yet, or the previous accepted one is
still below the draft. If generation fails, follow step 18; do not substitute a
saved example and describe it as a new response.

### 9. Develop and inspect every lesson

**Do:** Click **Review & develop next milestone**, wait for the developed count to
increase, and inspect the lesson before clicking again. Repeat until every stage
is developed. Point to its objective, **From what you know**, actions, checks,
resource and minutes. Show one concrete title-boundary check and one persistence
or forged-status check. Scroll deliberately rather than reading the whole page.

**Say:**

> Generation is staged so I can inspect manageable proposals. Each milestone gets
> a compact lesson: what to build, a bridge from my existing experience, actions,
> observable checks and a resource. Here, returning a new value replaces tracked
> object mutation, and persistence is explicit. A course link supports the work;
> it does not replace the project's acceptance checks.

> I still review the details. In particular, ignoring a status field is not the
> same as explicitly rejecting a forged field. Estimates such as thirty minutes
> per lesson are suggestions, and may be optimistic for a beginner.

**Check:** Review all stages, including the last one, before accepting. Complete
coverage references do not prove semantic coverage. No code grading, complete
textbook generation or verified learning outcomes are implied.

### 10. Accept the complete proposal

**Do:** Click **Accept this curriculum**. Show **YOUR ACCEPTED CURRICULUM**, the
original behavior contract, demonstrated count, remaining minutes and next lesson.
If the content is unsuitable, use **Keep my current plan** instead.

**Say:**

> This is the point where I decide to save the proposal. Generation itself does
> not rewrite my plan. The original requirements remain visible as the completion
> contract. The foundation skill path and this generated curriculum have separate
> progress, so a new lesson cannot silently inherit a different exercise's evidence.

**Check:** The proposal becomes the accepted curriculum. The original skill path
and notebooks remain available. A concurrent workspace change should require a
fresh proposal rather than overwrite newer work.

### 11. Save lesson notes and demonstrate recovery

**Do:** In the first lesson, enter the following and click **Save lesson notebook**.
For the synthetic progress demonstration only, check **I demonstrated these checks**.

**Lesson notebook:**

```text
UI rehearsal: compare C# tracked mutation with an Elixir function returning a new ticket value.
```

**Evidence:**

```text
UI rehearsal only: verified saving and reloading notes and progress. No learner code was executed; this is not a mastery claim.
```

Reload. Show both saved fields, the updated demonstrated count, remaining effort
and next lesson. Use **Open existing skill notebook** to show the original text
from step 5. Return to My path and show the retained functional completion.

**Say:**

> The lesson's notebook and evidence survive reload. The next suggested lesson
> advances, while my original skill notebook and completed work remain intact.
> In real learning I would record the tests and behavior I actually checked.
> This sample evidence only demonstrates the interface and storage.

**Check:** For four thirty-minute lessons, one simulated completion leaves 1/4,
90 minutes and three thirty-minute sessions. Use the actual numbers if the model
returned different lessons. Generated-lesson completion does not automatically
mark the related foundation skill mastered.

## Extended tour: all other user-facing components

### 12. Change time, goal and saved starting skills

**Do:** On My path, change **Minutes per day** from 30 to 60, then **Update my path**.
Show fewer daily sessions with unchanged work. Temporarily choose **Ship a backend
API** or **Build a React frontend**, save, then return to **Build an Elixir web app**.
Reopen the curriculum and original notebook. Show **Review my saved starting point**
and its editable skill list; save only deliberate changes.

**Say:**

> Time changes the schedule, not the amount of work already completed. Goals have
> their own active requirements and curriculum. Returning to Elixir recovers its
> saved work. The profile's known skills can be reused without repeating onboarding.

**Check:** Restore 30 minutes and the Elixir goal for the next presenter. Skill
selector drafts on onboarding require its final save; do not promise draft recovery.

### 13. Record project milestone evidence

**Do:** On My path, show **Your project milestones**: tested domain, interactive
interface and durable data. Save a draft evidence note with the confirmation
checkbox clear. Explain the readiness message. Only demonstrate confirmed completion
when the relevant active skills are covered/completed and the evidence is nonblank.

**Say:**

> Skill activities support a deliverable. This project evidence says what I built
> and checked. Draft evidence can be saved early, but a milestone cannot be confirmed
> until its active skills are ready and there is evidence. The model does not grade it.

**Check:** Do not mark all skills complete solely to make the screen look finished.
If reopening a required skill, explain that readiness reopens while evidence stays.

### 14. Ask the coach for focused practice

**Do:** In **Make this path yours**, choose **Practice guidance**. Enter:

```text
Keep my order. Adapt only ExUnit into two or three small practice steps using my C# validation-testing experience. Include observable success and failure checks.
```

Click **Improve my learning path**. Show the proposal before accepting. If useful,
accept it, then open the ExUnit studio to inspect the saved exercise. Otherwise
reject it and explain why. Do not promise identical output or exact adherence.

**Say:**

> This smaller coaching action adapts one unfinished foundation exercise. Practice
> mode keeps the order unchanged. Generated evidence supplements the project's
> original checks; it cannot remove requirements such as the repeated-close error.
> I can reject a structurally valid but unhelpful answer.

**Check:** This feature changes the foundation exercise, not the already accepted
generated curriculum. Completed work must remain intact.

### 15. Show ordering proposals as a separate action

**Do:** Choose **Learning order** and request:

```text
Move ExUnit immediately after Elixir and put Phoenix last. Keep every step and completed work.
```

Review the computed preview and prerequisite constraints; accept only if it fits.
If already in that order, explain the no-op or choose a meaningful permitted move.

**Say:**

> Ordering is separate from teaching. The model proposes bounded moves, and domain
> code computes and validates the resulting path. This is not our teaching-quality
> benchmark. There is no drag-and-drop ordering control in the current interface.

**Check:** Order changes never imply mastery or change the generated curriculum's
dependencies. Repeatedly requesting the same order is not evidence of better learning.

### 16. Tour the library and navigation

**Do:** Click **Library**. Show the 105-skill count, hex-style skill artwork and
**My path / Library** breadcrumb. Search **Elixir**, then **Ecto**, then a provider
name. Show the result count, resource format/provider and **Open learning workspace**.
Try a nonsense query to show no matches; clear it. Open one studio and use its
breadcrumb to return to Library or My path.

**Say:**

> The library gives every available skill an attributed starting resource. Free
> English material comes first, and formats vary: courses, tutorials, guides and
> references. This is a curated starting library, not a course marketplace or a
> complete curriculum for every subject. External providers can have their own
> accounts, software requirements and optional paid services.

**Check:** Library and public lesson descriptions can be browsed signed out.
Saving private work requires sign-in; another learner's notebook is not public.

### 17. Replace a curriculum without discarding earlier notebooks

**Do:** Treat this as optional extra inference. Open **Design a replacement curriculum**,
change the destination or a requirement meaningfully, generate and review every
stage, then explicitly accept. Expand **Previous curricula and retained notebooks**.
If no replacement was made, explain why that history section is absent.

**Say:**

> A replacement archives the previous curriculum's lesson text and retained notes
> and evidence. Identical lesson content can reuse its record; changed exercises
> receive their own identity instead of inheriting a different completion claim.
> Merely requesting a replacement does not replace the accepted plan.

**Check:** Read an old notebook entry in the history. This walkthrough is not
complete evidence that replacement happened unless you actually perform it.

### 18. Demonstrate a recoverable model failure

**Do:** Use the deliberately unavailable **second local instance** described in
[the short-script preparation](demo-short-script.md#prepare-the-controlled-failure-scene).
Sign into the same synthetic account if required. Open `/curriculum`, expand the
replacement form, fill the brief and request milestones. Show the Codex-unavailable
message and scroll to the still-present accepted curriculum and notebook. Return
to the working port-4000 app afterward. No account login or secret is revoked.

**Say:**

> This second local instance deliberately points at a missing CLI executable.
> It is a controlled provider-availability test. StackBridge gives a recoverable
> message; it does not invent a successful response, retry automatically, or erase
> my accepted curriculum and saved work. I can keep studying and retry explicitly
> once the backend is available.

**Check:** This browser fault-injection scene was captured in the [recorded cut](demo-recording.md). Existing
automated failure tests are documented separately. A missing CLI is one example;
timeout, nonzero exit and malformed proposals also have recoverable handling.

### 19. Show a stale-edit boundary, if time permits

**Do:** Use two tabs for the same synthetic account. In A, finish an unaccepted
curriculum draft. In B, save an original skill notebook edit. Back in A, try to
accept the older draft. Show the workspace-changed error and retained notebook.
Generate afresh to continue; a rejected transient draft may need to be rebuilt.

**Say:**

> Saved state has a revision. An older proposal cannot overwrite work saved in
> another tab. The application asks for a fresh proposal instead of silently
> dropping that newer work.

**Check:** This is a concurrency boundary, not an offline editing or draft-sync
feature. Do not reload a valuable unaccepted draft expecting it to be retained.

### 20. Tour the profile menu and account details

**Do:** Click the profile image, then **Edit Profile**. Show Name, Email and the
single **Save profile** action. Change a synthetic display name and save. Explain
email change without changing a real address during a general tour.

**Say:**

> The profile image opens Edit Profile and Log out. Name and requested email are
> validated together. An email change sends a confirmation link to the new address;
> the old address stays active until confirmation. Repeating the request replaces
> the previous pending link. Sensitive changes can ask me to reauthenticate.

**Check:** If intentionally demonstrating email change, use a dedicated test
address and the development mailbox. Failed delivery must not be presented as a
successful change. There is no instant, unverified replacement of the login email.

### 21. Choose and crop a profile image

**Do:** Show **Picture source** and switch to **Initials**. Point out available
social photos and **Use Gravatar**. With a nonpersonal fixture, use **Drop an image
here or choose a file**, adjust Zoom, Horizontal position and Vertical position,
then **Save cropped picture**. Show the circular result in the header and reload.

**Say:**

> A picture can come from an upload, an available linked provider, initials, or
> optional Gravatar. Selection applies independently of the name/email save.
> The browser fits the image into a square crop displayed as a circle. The original
> image stays on the device; StackBridge stores the bounded crop.

> Gravatar is an explicit choice: it sends an email-derived hash and connection
> information to Gravatar. Social photos also contact the selected provider.

**Check:** PNG, JPEG or WebP, up to 5 MB. Use Cancel to discard an unsaved crop.
Do not promise every provider/account supplies a photo. Microsoft's separate
**Import Microsoft photo** action uses optional User.Read consent and may find no photo.

### 22. Explain linked identities and password alternatives

**Do:** Show the GitHub, Google and Microsoft names/logos. Point to any green
checks. On an approved real test account, an unchecked provider starts explicit
linking; complete provider identity/consent manually when requested. After linking,
log out and sign in through that provider to show the same account is recovered.
Do not perform this on the disposable synthetic account by accident.

**Say:**

> Green checks mean these identities are connected to this one account. All three
> providers can be linked. A matching email does not silently merge accounts:
> I sign into the existing account and connect the provider explicitly. A new
> provider identity can also create an account and lead into onboarding.

**Do:** Show **Set Password** if none exists, or **Change Password** otherwise.
Expand the form without revealing credentials. Explain New password, Confirm new
password and, for changes, Current password. Leave actual credential entry to
the account owner outside the recording.

**Say:**

> Passwords are optional; I can keep using social login or email links. Changing
> an existing password requires the current password. The application stores a
> salted password hash, not a readable password, and password changes revoke old
> sessions. Remember me controls the device-session choice during sign-in.

**Check:** On `/users/log-in`, demonstrate Email → **Log in** → Password,
**Verify password**, **Send login link**, **Remember me**, and **Change email**.
The first email step does not disclose whether that address has an account.

### 23. Show appearance, public information and sign-out

**Do:** Switch Appearance to Light, Dark and System. Show the logo/favicon and
resource icons against both backgrounds; finish in System. Open **About**,
**Privacy**, then **Terms** in the footer. End with the profile menu's **Log out**
if concluding the account tour, or leave the curriculum open for discussion.

**Say:**

> Appearance can follow the operating system or use an explicit preference.
> The public information pages explain the product, data handling and terms.
> Account data, optional images and model requests have different processing paths.
> Codex sends generation context to OpenAI, while notebook and evidence text stay
> excluded. The app currently runs on this local machine; this is not a public
> cross-device service or an offline Codex model.

**Check:** The policy describes manual rights/deletion handling; there is no
self-service account deletion or data-export button to demonstrate. After sign-out,
opening My path requires authentication and public lessons must not expose notes.

## Presenter-only technical appendix

Use this in discussion, not as mandatory scenes in an application-only video.

| Component | What to explain accurately |
|---|---|
| Phoenix LiveView | Interactive server-rendered app; domain planning/progress rules live outside handlers. |
| Ecto and SQLite | Account-owned persistence for the current local app; reload recovery is not just browser storage. |
| Skill taxonomy | 100 organizer entries plus five explicit Elixir extensions; separate curated prerequisites. |
| Codex / Ollama | Server environment selects the backend; there is no in-app model-upgrade/payment selector. Ollama runs locally; Codex uses online account inference. |
| Validation and acceptance | Untrusted model proposals, bounded structure/references, explicit acceptance and revision checks; no guarantee of instructional correctness. |
| Failure controls | Byte/time limits, no app-level automatic retry, native child cleanup, recoverable messages. HTTP spending controls are separate from Codex account allowance. |
| Health | `/health` is a lightweight readiness endpoint, not a monitoring dashboard. |
| Development mailbox | `/dev/mailbox` previews local development delivery; it is not a normal learner inbox or a provider integration. |
| Agent evidence | Decision log, preserved commits, AGENTS instructions and sanitized evidence live in the repository, not the learning UI. No raw logs or secrets belong in the recording. |

Closing explanation:

> StackBridge's core is a controlled learning workflow: reuse the starting point,
> define an observable project, review a generated route, do the work and retain
> evidence. It helps make the next action concrete. It does not execute the learner's
> project, verify mastery or turn an optimistic estimate into a learning guarantee.

## Finish and hand-back

- Return to the Elixir goal and intended time budget; leave System appearance.
- Keep the accepted curriculum and clearly labeled rehearsal notes for inspection.
- Close provider/mailbox tabs that could expose personal information.
- Stop only the temporary failure instance when finished; keep the working app up.
- Before recording, rehearse the short cut and measure actual audio and video.
  The full tour, the fault-injection browser scene and the TTS track are not all
  claimed as timed/rehearsed merely because this script exists.
