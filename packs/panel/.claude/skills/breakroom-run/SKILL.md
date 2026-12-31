---
name: breakroom-run
description: Runs a specialist panel discussion in .atlas/breakroom/ - independent takes, a reaction round, then locked decisions - or, with --audit, a read-only audit of what exists, ranked by consensus. Use when a big feature needs shaping, a proposal needs critique from several lenses before the plan is locked, or a screen or area needs a multi-lens review.
argument-hint: "<topic> [--audit]"
---

# Breakroom run

Topic: `$ARGUMENTS`. The participants follow `.atlas/breakroom/README.md`; this is your side of the run. With `--audit`, run section 5 instead of sections 2 to 4.

## 1. Seed (you)

- Pick the lenses the topic needs (data, systems, UI, UX, audience, or the project's own). Two to four; every extra voice costs a full agent run.
- Create `.atlas/breakroom/NN-<topic-slug>.md`, NN being the next free number:

```
# NN - <Topic>

Date: YYYY-MM-DD | Study: `.atlas/docs/<slug>-study.md`

## The question
<what must be decided, and the options on the table>

## Notes
```

## 2. Takes (panel, in parallel, in ONE message)

One dispatch per lens. Model: sonnet; opus for a lens whose call is high-stakes (stored user data, a cross-domain architecture choice). Brief, in the packet form of `dispatching.md` section 4:

- **Read first:** `.atlas/breakroom/README.md`, the breakroom file, the study, and the domain overview.
- **Do:** give your lens's take on the question and append your 1-3 sentence note to the file.
- **Report:** to you, under 20 lines: recommendation, risks, what you would need to know.

## 3. Reaction round (panel again)

Where the tooling lets you message a finished agent, continue each one rather than hydrating a new one. Brief: read the others' notes, respond by name, push back or build on, append 1-3 sentences. A run with no disagreement in round one can skip this step; say so.

## 4. Lock (planner, opus; then you)

Weighing several lenses against each other is the run's real judgment call, so it goes to the planner on Opus. If this session already runs on Opus, do it yourself and skip the dispatch.

Brief, in the packet form of `dispatching.md` section 4:

- **Read first:** the breakroom file, the study, and the panel's reports to you.
- **Do:** propose the locked decisions, each with its reason and the lens it came from. List the genuine forks separately, each with the options, a recommendation, and what it costs to get wrong. Write nothing; report to you.
- **Report:** under 40 lines.

Then review the proposal against the takes yourself: a decision that drops a lens's risk without a reason goes back. Genuine forks go to the owner with the recommendation. Write the locked decisions into the study, append a closing line to the breakroom file (`**Manager:** locked - see the study`), and tell the owner what was decided and what still needs them.

## 5. Audit mode (`--audit`)

A review of something that already exists, a screen or an area, where nothing gets decided and no code changes. Seed the file as in section 1, with "The question" naming what is audited and from where it is reached.

1. **Evidence pack (you).** Before any lens runs, gather what every lens judges from, so they judge the same thing: screenshots of each state and theme and the narrowest width, the measurements that matter (load size, timings, contrast pairs), and the files that draw it. List them in the breakroom file under `## Evidence`.
2. **Takes (panel, in parallel, in ONE message).** As section 2, but the brief says: read-only, judge only from the evidence and the files it names, give at most five findings ranked by how much they cost the product, each tied to a file, state or screenshot. Append the 1-3 sentence note.
3. **Verify (you).** Check every finding against the code or the evidence before it counts. One that does not hold is dropped, and you say why.
4. **Rank (you).** A finding raised by two or more lenses is a consensus point and goes first; then the rest by cost. Write the ranked list into the breakroom file under `## Findings`, append `**Manager:** audit closed`, and give the owner the list. Each finding they want fixed becomes a roadmap item or a study.
