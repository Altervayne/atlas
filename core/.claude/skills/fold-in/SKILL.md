---
name: fold-in
description: Folds an accepted delivery into .atlas/ - delivery report, overview, index, roadmap, mockup, study and plan. Use once the owner has accepted a feature or fix, before starting the next one.
argument-hint: "[feature or fix name]"
---

# Fold in a delivery

The owner accepted a delivery: `$ARGUMENTS` (if empty, it is the one just verified in this session). Fold it into `.atlas/` in one pass, per `.atlas/standards/documenting.md` sections 5 and 6. You gather the facts; a cheap agent writes; you review.

## 1. Gather (you)

- The plan or study in `.atlas/docs/` and the roadmap line for this item.
- The files the delivery changed: `git diff --name-only <base>` and `git status --short` (read-only).
- The gate numbers and what the owner confirmed by cursor, from this session.
- The accepted mockup, if any, from `.atlas/mockups/README.md`.
- The delivery date: today, unless the owner says otherwise.

## 2. Write (doc-keeper, haiku; sonnet if the delivery spans three or more domains or creates a domain)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** fold the delivery into `.atlas/`.
- **Read first:** the plan, the roadmap, the changed-file list, the overviews and indexes of the touched domains, and `.atlas/standards/indexes.md`, `.atlas/standards/overviews.md`, `.atlas/standards/roadmap.md`.
- **Do:**
  - Write `.atlas/roadmap/history/<date>/<type>-<slug>.md`. The locked decisions come from the plan. The mockup is named, not linked, and nothing in the report points into `.atlas/docs/` or `.atlas/mockups/` (`roadmap.md` section 2).
  - Update the touched domain overviews and indexes.
  - For a fix whose cause sat two or more hops from the symptom, or a feature whose plan names a road: write or update that road from the trace in this session (the scout's and implementer's hops), add its line to `.atlas/roads/index.md`, and name it in the report's `Road:` line, per `.atlas/standards/roads.md` (add it to the read list). Any road whose hop the delivery renamed or moved is updated too.
  - Remove the item from `roadmap.md` and add any follow-ups to it.
  - If there is a mockup: move it to `.atlas/mockups/archive/` and set its README status to "shipped".
  - If the study has a `## Stories` section: move the delivered stories to `.atlas/overview/stories.md` and name their IDs in the report, per `.atlas/standards/audience.md` section 4 (add it to the read list).
  - Do NOT delete the study or plan.
- **Report:** under 20 lines.

If a new domain is needed, run the `new-domain` skill first.

## 3. Review (you)

Read the delivery report against the plan: every locked decision and its reason must be in it. Read the doc-keeper's diff of the overviews and indexes. Then run:

```bash
bash .claude/scripts/verify-atlas.sh
```

Fix any failure before going on.

## 4. Close (you)

Once the report holds everything the plan decided, delete the study and plan from `.atlas/docs/`. Tell the owner in two or three sentences what was folded in and where the report is.

In a team project (`git check-ignore -q .atlas/standards` fails), the report, overviews, and indexes are shared: list their changed files so the owner commits them with the delivery. Nothing in them may point to the study, the plan, or the mockup, which stay in the owner's working folders (`documenting.md` section 2).
