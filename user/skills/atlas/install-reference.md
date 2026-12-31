# Install Reference

Read by the Manager before step 2, and handed to the agents whose briefs name a section.

---

## A. Sources and where they go

The scaffold sweeps the project (skipping dependencies, build output, and test fixtures) and sorts what it finds into kinds. Each kind has an owning step and a destination.

| Kind | What the sweep matches | Step | Goes to | Original |
| --- | --- | --- | --- | --- |
| `rules` | `CLAUDE.md`, `CLAUDE.local.md`, `.claude/CLAUDE.md`, `.claude/rules/`, `AGENTS.md`, `GEMINI.md`, `CONVENTIONS.md`, `.cursorrules`, `.cursor/rules/`, `.windsurfrules`, `.windsurf/rules/`, `.clinerules`, `.roo/rules*/`, `.github/copilot-instructions.md`, `.github/instructions/`, `.junie/guidelines.md`, at any depth for the named files | 2 | Rules into `.atlas/standards/`; facts into the overview (step 4); the owner's working preferences to `preferences.md` or memory (step 8) | Stays; slimming is the owner's call in step 8 |
| `memory` | Every entry in the memory directory except `MEMORY.md` | 2 (`feedback`, `user`, or no type) or 4 (`project`, `reference`) | Section D | Stays; redundant entries removed in step 8 on approval |
| `docs` | READMEs, architecture and design docs, ADRs, changelogs, `docs/`, `doc/`, `wiki/`, and any other Markdown, reStructuredText, AsciiDoc, or Org file | 4 | Tracked: linked from the overview, never copied. Untracked: folded into the overview | Tracked stays; untracked moves to the backup in step 8 |
| `planning` | `TODO*`, `ROADMAP*`, `BACKLOG*`, `NOTES*`, `ideas*`, `*-plan.*`, `*-study.*`, `*-spec.*`, and anything under `plans/`, `notes/`, `specs/`, `todo/`, `scratch/`, `drafts/`, `rfcs/` | 5 | `roadmap.md`, `.atlas/docs/`, or a delivery report (section C) | Tracked stays; untracked moves to the backup in step 8 |
| `claude` | `.claude/settings.json`, `.claude/agents/`, `.claude/commands/`, `.claude/skills/*/SKILL.md` | 6 | Merged in place with Atlas's pieces | Stays, edited in place |

Tracked docs in a folder holding more than five of them collapse into one row for the folder, pre-marked `kept`. A row added by hand follows the same table.

---

## B. Inventory conventions

- **Status values:**
  - `pending`
  - `done -> <destination>`: the content an agent needs is carried into `.atlas/`.
  - `kept - <reason>`: the file stays the home of its content (a tracked doc, a working preference in memory).
  - `dropped - <reason>`: nothing in it is worth carrying (noise, stale, duplicated elsewhere).
  - `owner - <question>`: waits on a decision in step 8.
- A step marks only its own rows, and marks them when the source is fully handled, not when work starts.
- A source split across several destinations lists the main one and "and N more".
- **Memory rows** end with "; memory entry now redundant" when everything in the entry now lives in `.atlas/`, so step 8 can offer to remove it.
- **Tracked docs a step relied on** stay `kept`, with "; linked from <file>" appended.
- **A row in the wrong step:** the agent reports it instead of handling it, and the Manager reassigns it.

---

## C. Delivery reports from old material

An existing project's past is recorded in its git history, its changelog, and its tracked docs. Those stay the record. A report is written only for shipped work whose decisions and reasons live nowhere else but an untracked doc that would otherwise be lost. History otherwise starts with the next delivery.

**One report per delivery.** A feature with a study, a plan, and a to-do line makes one report.

**The date** (`history/YYYY-MM-DD/`) is the first of these that exists:

1. A ship or release date written in the doc, the changelog, or a release tag.
2. The date of the last commit touching the feature's main files (`git log -1 --format=%as -- <paths>`).
3. The doc's last-modified date.

When the date came from 2 or 3, the report's `Delivered:` line says so: `Delivered: 2025-03-14 (from git log)`.

**The type prefix** follows `.atlas/standards/roadmap.md` section 2. **Content:** condense, do not copy. The locked decisions and their reasons must survive; the narrative does not.

---

## D. Memory entries

Memory holds the working conventions and the "why" a future session needs; `.atlas/` holds the project's state (`.atlas/standards/documenting.md` section 7). Each entry is sorted by what it says, whatever its type:

| The entry is | Goes to | Row |
| --- | --- | --- |
| A project rule (a convention the code must follow) | The matching standard (step 2) | `done -> <file>; memory entry now redundant` |
| A working preference of the owner, or how they want to collaborate | Stays in memory; one true for every project is offered for the Manager's `preferences.md` in step 8 | `kept - working convention, stays in memory` |
| A fact about the project (architecture, a quirk, a decision and its reason) | The overview, or the domain overview (step 4) | `done -> <file>; memory entry now redundant` |
| A pointer to an external resource (a dashboard, a ticket tracker) | `overview/general.md` (step 4) | `done -> <file>; memory entry now redundant` |
| Upcoming or in-progress work | `roadmap.md`, through the Manager (step 4 lists it) | `done -> roadmap; memory entry now redundant` |
| Mixed | Each part to its home; the preference part keeps the entry alive | `done -> <file>; kept for the preference part` |
| Contradicted by the code, or naming files that no longer exist | Nowhere; reported | `dropped - stale: <one line>` |

Memory reflects what was true when it was written: a file, flag, or command it names is checked against the code before it is carried.
