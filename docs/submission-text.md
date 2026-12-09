# Submission form draft

Status: completed draft saved at 100% completeness; the owner reported submitting on December 8, 2026. Submission receipt has not been independently inspected.

Challenge page: https://hackathons.proxify.io/hackathons/agentic-engineering-with-proxify/challenges/learning-paths

Submission form: https://hackathons.proxify.io/submission?hackathon=agentic-engineering-with-proxify

## Project name

StackBridge

## Short summary

Bring your existing skills and experience, choose a project objective, and learn by building with an agent-generated curriculum, persistent progress and reviewable code feedback.

## Full description

StackBridge helps developers move from their current skills to a new stack or project. It stores skills, proficiency levels, experience, a goal and daily availability. The supplied Proxify taxonomy grounds the skill catalog; explicit curated learning dependencies remain separate from taxonomy categories. Users see missing skills, add or remove requirements, track completion and see the next step. Completed work survives path and goal changes.

Onboarding supports manual skills and optional resume import through the signed-in Codex CLI account. The learner reviews the extracted skills, levels and experience before saving. “Let’s start learning” saves the profile and starts a project curriculum: prerequisites, dependent development milestones and as many lessons as the learner and objective need, within operational limits. Lessons include explanations, bridges from existing knowledge, actions, cumulative deliverables, checks and attributed resources. The complete generated proposal requires acceptance.

Learners save private lesson notes and evidence, then explicitly record completion. Skill foundation progress and generated lesson progress are separate. CLI can inspect submitted source and tests during development, with a final review available after all lessons are demonstrated. Reviews provide prioritized findings, source locations where available, requirement coverage and next actions. Source is not executed; code review is guidance rather than grading or verified test results. Saved reviews do not automatically complete lessons.

The demo includes a real unavailable-CLI failure, retained saved feedback, an explicit retry after restoring availability, and a new successful review. Generation and review errors do not erase accepted plans or saved progress. A separate coach supports practice guidance and validated order proposals through Ollama or Codex CLI. The library covers 105 skills with attributed starting resources and persistent private notebooks.

Built in Elixir, Phoenix LiveView, Ecto and SQLite, from the assigned Far tier with C#/.NET as the home stack. The app runs locally with private accounts, email-link login and optional configured social sign-in. The README documents dependencies, provider configuration, limitations and checks. Generated teaching still needs review: the recorded curriculum's title-length choice differs from the curated project exercise and should be reconciled before implementation.

## Stack built in

Elixir

## Repository

https://github.com/PaulStSmith/StackBridge-Submission

## Demo video

Approved local export: `artifacts/demo-v3/StackBridge-Jeff-final-demo.mp4` — 174.01 seconds, screen recording with narration at 1.2×. See [recording and capability mapping](demo-recording.md).

**Title:** Proxify Hackathon - Go Beyond

**Hosted viewer URL:** https://youtu.be/BG9n8iLvT5U

## Supporting links included in the saved form

- Decision log: https://github.com/PaulStSmith/StackBridge-Submission/blob/main/.worklog/README.md
- Sanitized agent session evidence: https://github.com/PaulStSmith/StackBridge-Submission/tree/main/evidence
- Agent configuration: https://github.com/PaulStSmith/StackBridge-Submission/blob/main/AGENTS.md
