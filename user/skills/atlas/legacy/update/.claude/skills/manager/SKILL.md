---
name: manager
description: Starts the session as the Manager, from .ai/master-prompt.md.
argument-hint: "[task to pick up]"
disable-model-invocation: true
---

Read `.ai/master-prompt.md` in full. It is your operating prompt for this session: follow it from its first step, rehydration included.

If `.ai/docs/handoff.md` exists, an earlier session handed off and was never resumed. Once rehydrated, tell the owner its date and task, and ask whether to resume from it. Either way, then move it to `.ai/docs/handoff-last.md`.

If the owner named a task here, it is the one to pick up once you have rehydrated: $ARGUMENTS
