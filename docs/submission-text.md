# Submission form draft

## Project name

StackBridge

## Short summary

A learning planner that builds on your existing skills, preserves progress as goals change, and lets a local LLM coach propose a better path without silently rewriting it.

## Full description

StackBridge helps developers move from their current skills to a new project or stack. It stores skill proficiency, experience, a goal and daily time budget; compares them with curated requirements grounded in the supplied Proxify taxonomy; and generates ordered hands-on exercises with estimates and concrete completion criteria.

Users can add learning requirements, skip or restore them, mark steps complete, and see what's next. Completed work survives path and goal changes. Changing a time budget preserves an accepted learning order rather than discarding the coach's work. A searchable library covers all 105 skills with attributed free English starting resources, clearly labeled as courses, tutorials, books, guides or learning hubs. Every skill opens the same Learn/Practice/Prove workspace with an exercise and persistent private notes and evidence. External content stays on its provider's site; activity is learner-reported.

The coach uses a real local Qwen2.5 7B Instruct model through Ollama. It proposes explicit moves, not an unverified whole-plan rewrite. Pure Elixir code executes those moves, preserves every step, checks prerequisites and presents a preview. The user must accept before changes are saved. Timeouts, malformed responses, invalid moves and stale proposals leave the saved path intact.

Built in Elixir with Phoenix LiveView, Ecto, SQLite locally and PostgreSQL in production, from a C#/.NET home stack in the assigned Far tier. The UI supports System/Light/Dark appearance with blue accents. Local setup, automated checks, a real-model smoke test, decision log, agent configuration and sanitized session evidence are included. The application supports private learner accounts with email-link authentication, optional passwords and configured Google, GitHub and Microsoft sign-in. Three curated goals remain the starting point. A production container and deployment instructions are included; hosting and live provider setup remain pending.

## Stack built in

Elixir

## Repository

https://github.com/PaulStSmith/StackBridge-Submission

## Demo video

Pending: attach the hosted screen recording after checking duration and all five capabilities.
