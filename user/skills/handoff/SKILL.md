---
name: handoff
description: Hands the Manager's session over to a fresh context window - writes what the session alone knows to .atlas/docs/handoff.md, which a hook loads back after /clear or /compact. Use when the context is heavy but the work should go on, instead of letting it compact or starting over with /manager.
argument-hint: "[what the next window should focus on]"
---

# Handoff

The context is filling up and the work goes on. A compaction would summarize the session in one pass and keep what the model judges important at that moment; `/clear` and `/manager` would start over and lose the session's outlook. The handoff writes that outlook down deliberately, then a fresh window picks it up: when the owner runs `/clear`, the `session-handoff` hook loads the master prompt, the handoff, the steps to resume, and the git state, so the Manager carries on without rehydrating.

Focus for the next window, if the owner gave one: $ARGUMENTS

## 1. Check the moment

- **No dispatch running.** A cleared session does not get a running agent's report. Wait for it, fold in its result, then hand off.
- **No edit half-applied.** Finish the edit in progress, or revert it, so the files are in a state you can describe.
- **No question just asked.** If you are waiting on the owner's answer, the handoff records it (section 5 of the template); do not hand off in the middle of explaining it.

## 2. Write before you lose

Anything that outlives the session goes to its own home first, per `.atlas/standards/documenting.md` section 6. The handoff holds only what exists nowhere else.

- The plan in `.atlas/docs/`: phase status, decisions and their reasons, resolved open questions (`documenting.md` section 5).
- The roadmap: work discovered this session.
- Memory: a working convention the owner set that should hold in every future session, not only this task (`documenting.md` section 7).

## 3. Write the handoff

Copy `${CLAUDE_SKILL_DIR}/assets/template.md` to `.atlas/docs/handoff.md`, overwriting any older one, and fill it. Leave out a section that has nothing to say, never write "none" for its own sake.

- **Quote, do not paraphrase,** the owner's instructions and their exceptions. A paraphrase is the loss compaction makes.
- **Copy exact details exactly:** error messages, values, names. They are what a summary rounds off.
- **Give reasons:** a decision without its reason gets undone, a rejected approach without its reason gets retried.
- **Point, do not paste.** A fact already in a file is a path in section 8, not a copy.
- **Section 7 is yours:** what you are watching, what you would do next and why. It is the part no summary keeps.
- **Under 7,000 characters** (`wc -m`). The hook's output is capped at 10,000 with its header and the git state; past the cap the model sees only a file path. Past the budget, something belongs in the plan instead.

ASCII only, per `.atlas/standards/comments.md` section 2.

## 4. Hand over to the owner

Tell the owner, in under ten lines:

- the task and the next step, as section 1 states them;
- the instructions you carried in section 2, so they can correct a quote before it becomes the record;
- what to run: `/clear` for a clean window holding only the master prompt and the handoff (recommended), or `/compact` to keep a summary of the conversation beside it.

The owner runs the command; you cannot. The new window does not see this skill: the hook brings its own resume steps, and the resumed Manager retires the file to `.atlas/docs/handoff-last.md`. If the owner closes the app instead, `/manager` finds the handoff at the next start and offers to resume from it.
