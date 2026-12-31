---
name: user-stories
description: Writes the project's personas (.atlas/overview/audience.md) and user stories with acceptance criteria - for a planned feature into its study, or for what already exists into .atlas/overview/stories.md. Use when a feature is being studied, when the audience is undefined, or when the owner asks for stories.
argument-hint: "audience | <feature-slug> | <domain> --existing"
---

# User stories

Target: `$ARGUMENTS`. The format and the lifecycle are in `.atlas/standards/audience.md`; this is the procedure. Git stays read-only.

## 1. Pick the mode (you)

- **`audience`,** or no `.atlas/overview/audience.md` yet: write the personas first (step 2). Stories without personas have no one to be for.
- **`<feature-slug>`:** stories for planned work, into the study `.atlas/docs/<feature-slug>-study.md` (step 3). No study yet: stop and say so; stories come out of a study, not instead of one.
- **`<domain> --existing`:** stories for what the domain already does, into `.atlas/overview/stories.md` (step 4).

## 2. Personas (you, with the owner)

1. Gather what is known: `general.md`, `root-overview.md`, a kickoff study if one is in `.atlas/docs/`, the product's own copy (landing page, onboarding, store text), and analytics or support notes the owner points to.
2. Draft one to four personas in the shape of `audience.md` section 2, marking every unconfirmed line `(assumed)`.
3. **Pause for the owner.** Show the draft and ask, one question at a time, for what only they know: who actually shows up, what they came for, what has lost people before. Turn each answer into a confirmed line.
4. Write `.atlas/overview/audience.md`, and make `general.md` link it in its paragraph on who uses the product.

## 3. Stories for planned work (audience agent, sonnet; then you)

Brief, in the packet form of `dispatching.md` section 4:

- **Read first:** `.atlas/standards/essentials.md`, `.atlas/standards/audience.md`, `.atlas/overview/audience.md`, the study, and the domain overview.
- **Do:** propose the stories the feature needs, per `audience.md` section 3, with a priority each. Flag any capability in the study that no persona needs, and any persona need the study misses. Write nothing.
- **Report:** the stories in their final format, then the flags, under 50 lines.

Review them yourself: one capability each, criteria observable, IDs free in both the study and `stories.md`. **Pause for the owner** on the priorities and on every flag. Then write the stories into a `## Stories` section of the study, status `planned`.

From here the lifecycle runs through the usual work (`audience.md` section 4): name the study's stories in the planner's brief, and the phase's criteria in QA's brief.

## 4. Stories for what exists (audience agent, sonnet; then you)

Brief, in the packet form of `dispatching.md` section 4:

- **Read first:** `.atlas/standards/essentials.md`, `.atlas/standards/audience.md`, `.atlas/overview/audience.md`, the domain overview and index, and the screens or entry points the index names.
- **Do:** write the stories the domain already satisfies, status `shipped`, each criterion as the product behaves today. List separately what a persona would expect and the domain does not do. Write nothing.
- **Report:** the stories, then the gaps, under 50 lines.

Check each criterion against the code or the running app before trusting it; a criterion that does not hold is a gap, not a shipped story. **Pause for the owner** on the gaps: each becomes a roadmap item, or is dropped. Then write the stories into `.atlas/overview/stories.md` under the domain's heading, splitting per domain if it outgrows its budget (`audience.md` section 1).

## 5. Close (you)

```bash
bash .claude/scripts/verify-atlas.sh
```

Fix any failure. Tell the owner, short: the personas or stories written and where, the flags or gaps and what became of them. In a team project, `audience.md` and `stories.md` are shared: name them so the owner commits them.
