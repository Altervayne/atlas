# Migration Reference

Read by the Manager before step 3, and handed to the agents whose briefs name a section.

---

## A. Old path to new path

| Old | New |
| --- | --- |
| `.claude/META-PROMPT.md` | The `/manager` skill at user level (its project rules into `.atlas/standards/`) |
| `.claude/standards/code-standards.md` | `.atlas/standards/code.md` |
| `.claude/standards/comment-standards.md` | `.atlas/standards/comments.md` |
| `.claude/standards/documenting-standards.md` | `.atlas/standards/documenting.md`, plus `indexes.md`, `overviews.md`, `roadmap.md` |
| `.claude/standards/dispatching-standards.md` | `.atlas/standards/essentials.md`, and the Manager's manual `dispatching.md` in the `manager` skill at user level |
| `.claude/standards/mockup-standards.md` | `.atlas/standards/mockups.md` |
| `.claude/standards/<other>-standards.md` | `.atlas/standards/<other>.md` |
| `.claude/breakroom/` | `.atlas/breakroom/` |
| `docs/app-overview.md` | `.atlas/overview/` (root-overview, general, tech-stack, domain overviews) |
| `docs/app-index.md` | `.atlas/indexes/` (root-index, shared, domain indexes) |
| `docs/app-roadmap.md` | `.atlas/roadmap/roadmap.md` (upcoming) and `.atlas/roadmap/history/` (shipped) |
| `docs/archive/` | `.atlas/roadmap/history/` (one report per delivery) |
| `docs/mockups/` | `.atlas/mockups/` |
| `docs/<active study or plan>` | `.atlas/docs/<slug>-study.md` / `<slug>-plan.md` |
| bugfix ledger in `docs/` | `.atlas/roadmap/history/` (`fix-` reports) |
| release-notes draft in `docs/` | `.atlas/docs/release-notes-<version>.md` |

When a reference names a section of an old standard, point it to the new file only, not to a section number: the numbering changed.

---

## B. Inventory conventions

- Status values: `pending`, `done -> <new path or paths>`, `dropped - <reason>`, `owner - <question>` (waiting on a decision in step 9).
- A step marks only its own rows, and marks them when the file is fully handled, not when work starts.
- An old file split into several new ones lists the main destination and "and N more".
- A tracked file (column `Tracked` = yes) outside Atlas's own files (for example public docs in `docs/`) is marked `owner - tracked, outside Atlas` and left alone.

---

## C. Delivery reports from old material

**One report per delivery.** A feature with a study, a plan, and a roadmap line makes one report. A plan that shipped in several releases makes one report per release only if each release was a distinct, user-visible delivery; otherwise one.

**The date** (`history/YYYY-MM-DD/`) is the first of these that exists:

1. A ship or delivery date written in the doc or in the old roadmap's shipped line.
2. The date of the last commit touching the feature's main files (`git log -1 --format=%as -- <paths>`).
3. The doc's last-modified date.

When the date came from 2 or 3, the report's `Delivered:` line says so: `Delivered: 2025-03-14 (from git log)`.

**The type prefix** follows `.atlas/standards/roadmap.md` section 2. Old studies for work that never shipped get no report: they go to the owner in step 9.

**Content.** Condense, do not copy. The locked decisions and their reasons are the part that must survive. The phase-by-phase narrative of the plan does not. Fix reports keep the symptom in the words the user used.

---

## D. Classifying the remaining docs

| Looks like | Goes to |
| --- | --- |
| A study or plan for work in progress or next on the roadmap | `.atlas/docs/`, renamed `<slug>-study.md` / `<slug>-plan.md` |
| A study or plan for shipped work | Folded into that delivery's report (section C) |
| A bugfix ledger | `fix-` reports (section C) |
| A release-notes draft | `.atlas/docs/release-notes-<version>.md` |
| Anything else | `owner - <one-line description>` in the inventory |
