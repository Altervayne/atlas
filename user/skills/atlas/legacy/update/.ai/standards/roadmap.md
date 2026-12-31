# Roadmap Standards

How `.ai/roadmap/` is kept: the roadmap says what is next, the history says what shipped. Read with `.ai/standards/documenting.md`. Written to my writing rules (plain ASCII, no AI tells).

---

## 1. `roadmap.md`: upcoming work only

**Forward-only.** It answers "what is next", never "what was done".

```
# Roadmap

## In progress
- feat: Start menu (Epic H) - phase 2 of 4 - plan: `.ai/docs/start-menu-plan.md`

## Next (in delivery order)
- feat: Saved searches - needs: Start menu - study owed

## Later
- perf: Lazy-load the export engine

## Open decisions
- Sync conflicts: last-write-wins or a merge dialog? Blocks: Offline sync.
```

- One line per item: `<type>: <name>`, then status, hard dependencies (`needs:`), and a link to its study or plan once one exists. Types match the history prefixes (section 2).
- Keep it current in the same pass as the work. When an item starts, its study or plan goes in `.ai/docs/` and the item links to it.
- When an item ships, it LEAVES the roadmap and its delivery report is written. There is no "done" section.
- Record the delivery sequence, the hard dependencies, and the decisions or studies still owed. Add discovered work as it surfaces.
- Budget: 12,000 characters. Past it, cut `Later` down to one short line per item.

---

## 2. `history/`: delivery reports

One report per delivered feature or fix, written when it ships. A multi-phase feature gets one report when it ships, not one per phase.

**Folder:** `history/YYYY-MM-DD/`, the date the owner accepted the delivery.

**File name:** `<type>-<slug>.md`, lowercase kebab-case. Types:

| Prefix | For |
| --- | --- |
| `feat` | A new or extended feature |
| `fix` | A user-facing bug fix |
| `refactor` | A structural change with no behavior change |
| `perf` | A performance change |
| `docs` | User-facing documentation |
| `chore` | Tooling, dependencies, build, config |

Examples: `history/2026-10-29/feat-epic-h-start-menu.md`, `history/2026-10-29/fix-old-file-open-crash.md`.

**Feature report** (budget 4,000 characters):

```
# feat: Start menu (Epic H)

Delivered: 2026-10-29 | Domain: shell | Mockup: `.ai/mockups/archive/start-menu/`

## Summary
<two or three sentences, user-facing: what the user can now do>

## Locked decisions
- <decision> - <one-line why>

## Changes
- <main touch points as paths>; what was reused, what was added

## Verification
- <gate numbers>; what was verified live; what the owner confirmed by cursor

## Follow-ups
- <deferred work; each one is also on the roadmap>
```

**Fix report** (budget 2,000 characters): `Symptom` in the words the user actually used ("opening an old file crashes"), then `Cause` in one line, `Fix`, and `Verification`. The symptom line is the raw material for release notes, so keep it in user language, not internal cause.

---

## 3. History is cold storage

Never loaded by default, and never handed to an agent unless the task needs it. Read it when the owner asks, when drafting release notes, or when tracing a regression ("when did this change, and why").

---

## 4. Release notes

Drafted in `.ai/docs/release-notes-<version>.md` from the history folders dated since the last release; the fix reports supply the user-facing wording. Transferred to their final home at release, then the draft is deleted.

---

## 5. Quick checklist

- [ ] The roadmap holds upcoming work only; shipped items left it.
- [ ] Every shipped feature or fix has one report, in the right date folder, with the right prefix.
- [ ] Locked decisions survived into the report before the plan was deleted.
- [ ] Fix symptoms are in the user's words.
- [ ] Follow-ups in a report are also on the roadmap.
