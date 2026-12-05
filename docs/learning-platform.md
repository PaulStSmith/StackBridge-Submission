# Guided learning design

The library covers all 105 available skills: 100 organizer entries and five Elixir extensions. Each has one curated English starting resource. Free learning content comes first; vendor services, API calls, labs, certificates and subscriptions are separate. Courses, tutorials, books, guides, references and learning hubs are labeled separately. This is a starting library, not a full reviewed curriculum for every skill.

## Research and attribution

Live source research: December 4, 2026. `stack_bridge/priv/learning_resources.tsv` records skill ID, resource title, provider, source URL, format, access category and research method. `page` means the destination was opened (some require JavaScript); `search` means official-source search metadata was used where extraction was incomplete. This is not enrollment, full-course quality review or uptime monitoring.

Sources include [Elixir School](https://elixirschool.com/en/lessons/basics/basics), [MDN](https://developer.mozilla.org/en-US/curriculum/), [Postman LiftOff](https://www.postman.com/liftoff/), [OpenLearn](https://www.open.edu/openlearn/money-business/leadership-management/project-management-the-start-the-project-journey/content-section-0), [Android Basics](https://developer.android.com/courses/android-basics-compose/course), and [Figma beginners](https://help.figma.com/hc/en-us/sections/30880632542743-Figma-Design-for-beginners). Broad skills use scoped examples: NoSQL uses document databases; Mobile uses Flutter; Data Analytics uses pandas; REST API uses Java/Spring. They do not cover the whole field.

Link to providers with attribution; do not copy their course text or imply ownership, partnership, embedding rights or automatic completion verification. No new paid account is required by StackBridge. Courses open separately; the learner returns to the same notebook.

## Common interface

A quiet learning studio: preserve blue accents, System/Light/Dark and generous reading space. Shared navigation connects My path and Resource library. Every skill uses the same rhythm:

1. **Learn:** provider, format, language, access note, research date, course/tutorial link and a self-reported reading checkbox.
2. **Practice:** the goal-specific exercise, separate from full external course duration, and a practice checkbox.
3. **Prove:** local notes and completion evidence, then explicitly mark a current path step complete.

The lesson has a blue chapter header, numbered study sections and a notebook alongside it. Searchable library cards show skill, format and provider. Mobile places the notebook after the lesson with no fixed overlay. This is implemented in native HTML/CSS rather than an image mockup.

## Persistence

Notes and activity flags belong to skill IDs independently of goal requirements. Validate bounded text, booleans and known IDs; keep optimistic locking. Opening a link never marks completion. Notebook text is not sent to the coach. Completion is learner-reported evidence, not a certificate or automatic assessment; old completion has no new gate.

The [complete presenter walkthrough](demo-script.md) now covers the studio, library and generated curricula. The separate [short demo cut](demo-short-script.md) still needs a timed rehearsal with its updated narration.
