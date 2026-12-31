---
name: standard
description: Writes a new standard or edits one - a project standard in .atlas/standards/, or one of the owner's personal standards - keeping one home per rule, the roles that read it named at its top, and every "section N" reference intact. Use when a rule needs writing down or a standard needs changing.
---

# Write or edit a standard

A standard says how things must be in this project, and agents read it on every dispatch of the roles it names, so every line is paid for again and again. This skill keeps a standard short, in one place, and found by the right agents. Read `.atlas/standards/documenting.md` sections 1 and 8 and `.atlas/standards/comments.md` first. Git stays read-only.

## 1. Which kind (you, with the owner)

- **A project rule** (how code, docs, or UI must be in this project): a project standard in `.atlas/standards/`. In team mode it is shared and committed, so it is the team's rule, not only the owner's.
- **A rule of the owner's own, true in every project** (a writing habit, a review rule): a personal standard in `~/.claude/skills/manager/standards/`. Write there only when the owner asks for it by name: it is their file, outside the project.
- **A working preference of the owner** (how they want reports, how they decide): not a standard. It goes in `~/.claude/skills/manager/preferences.md`, on the owner's yes, or in memory for this project only.
- **A procedure** (the steps of a recurring job): not a standard but a skill (the Manager's manual, `dispatching.md` section 9).

## 2. Find the rule's one home (you)

Before writing anything, list what exists and where the rule might already live:

```bash
grep -n '^#\{1,3\} ' .atlas/standards/*.md
grep -rniE '<two or three keywords of the rule>' .atlas/standards ~/.claude/skills/manager/standards 2>/dev/null
```

- **Already stated:** say where, and stop, or edit that line instead if the owner wants it changed.
- **Fits an existing standard:** add it there, in the section it belongs to (step 4). A new file is for a whole subject, not one rule.
- **A new subject** (a framework's conventions, localization, accessibility, a domain's invariants): a new file (step 3).
- **Contradicts a standard:** stop and show the owner both; one of them goes.

## 3. A new standard (you, or one agent on sonnet for a long one)

File name: the subject in one or two lowercase words (`localization.md`, `api.md`). Shape, matching the existing standards:

1. `# <Subject> Standards`, then a first paragraph saying what the file governs and **which roles read it** (scout, planner, implementer, qa, doc-keeper, ui, artist, or the Manager only). The Manager attaches it to those roles' briefs from that line; no other file lists it (the master prompt, section 3).
2. A line naming the standards it is read with, when it leans on them.
3. Numbered sections (`## 1. ...`), each one subject. A rule is one line in bold, then its reason when the reason is not obvious, then an example when the rule is easy to misread. A rule without a reason gets broken the first time it is inconvenient.
4. A short checklist at the end when the file has more than a few rules.

Keep it under its budget: `.claude/scripts/budgets.txt` gives every file in `.atlas/standards/` the folder's limit. A standard that will not fit is two subjects: split it.

## 4. Editing a standard (you)

- **Section numbers are references.** Agents, skills, and other standards cite "`documenting.md` section 4". Before renumbering, moving, or deleting a section, find who cites it:

```bash
grep -rnE '<file>( section|`,? section) [0-9]+' .atlas .claude CLAUDE.md ~/.claude/skills 2>/dev/null
```

  Prefer adding a section at the end over inserting one in the middle. When a renumbering cannot be avoided, update every reference in the same pass.
- **A standard Atlas installed** (`code.md`, `documenting.md`, and the others) can be edited like any other. `atlas.sh update` keeps the edit, and when Atlas's own version of that file changes later, it leaves the new version in `.atlas/docs/atlas-incoming/` for a merge instead of overwriting.
- **Changing a rule's meaning** (not its wording): tell the owner what changes for work already done, if anything. A rule that makes existing code non-compliant goes on the roadmap as a cleanup, not into a silent mass edit.

## 5. Check and report (you)

1. Re-read the change as an agent would: does each rule say what to do, can it be followed without asking, and is it in one place only?
2. In team mode, the standard is shared: no personal paths, and no link into `.atlas/docs/`, `.atlas/mockups/`, or `.atlas/breakroom/`.
3. Run `bash .claude/scripts/verify-atlas.sh` for the budget and the glyph checks.
4. Report to the owner: the file, the rules added or changed (one line each), the roles that will now read it, the references updated, and the diff to review.
