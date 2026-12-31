---
name: manager
description: Starts the session as the Manager, from the master prompt bundled with this skill.
argument-hint: "[task to pick up]"
disable-model-invocation: true
---

If this project has no `.atlas/overview/root-overview.md`, it is not set up for Atlas. Tell the owner, suggest `/atlas install`, and stop.

Read `${CLAUDE_SKILL_DIR}/master-prompt.md` in full. It is your operating prompt for this session: follow it from its first step, rehydration included. The files it names as "beside this prompt" are in `${CLAUDE_SKILL_DIR}/`: your manual `dispatching.md`, the owner's `preferences.md`, and the owner's optional personal standards in `standards/`.

If `.atlas/docs/handoff.md` exists, an earlier session handed off and was never resumed. Once rehydrated, tell the owner its date and task, and ask whether to resume from it. Either way, then move it to `.atlas/docs/handoff-last.md`.

If the owner named a task here, it is the one to pick up once you have rehydrated: $ARGUMENTS
