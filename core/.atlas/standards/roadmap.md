# Roadmap Standards

How `.atlas/roadmap/` is kept: the roadmap says what is next, the history says what shipped. Read with `.atlas/standards/documenting.md`. Written to my writing rules (plain ASCII, no AI tells).

---

## 1. `roadmap.md`: upcoming work only

**Forward-only.** It answers "what is next", never "what was done".

```
# Roadmap

## In progress
- feat: Start menu (Epic H) - phase 2 of 4 - plan: `.atlas/docs/start-menu-plan.md`

## Next (in delivery order)
- feat: Saved searches - needs: Start menu - study owed

## Later
- perf: Lazy-load the export engine

## Open decisions
- Sync conflicts: last-write-wins or a merge dialog? Blocks: Offline sync.
```

- One line per item: `<type>: <name>`, then status, hard dependencies (`needs:`), and a link to its study or plan once one exists. Types match the history prefixes (section 2).
- Keep it current in the same pass as the work. When an item starts, its study or plan goes in `.atlas/docs/` and the item links to it.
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

Delivered: 2026-10-29 | Domain: shell | Mockup: start-menu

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

<!-- working: private -->
`Mockup:` names the mockup as `.atlas/mockups/README.md` lists it, never by path, and no line of the report points into `.atlas/docs/`, `.atlas/mockups/`, or `.atlas/breakroom/`. A report belongs to the shared part, those folders are working folders, and in a team project a reader without them would meet a dead link (`documenting.md` section 2).
<!-- working: shared -->
`Mockup:` names the mockup as `.atlas/mockups/README.md` lists it, never by path, and no line of the report points into `.atlas/docs/`, `.atlas/mockups/`, or a private path. A report outlives the study it came from and the mockup that moves to `archive/`, so a path would go dead (`documenting.md` section 2).
<!-- working: end -->

**Fix report** (budget 2,000 characters): `Symptom` in the words the user actually used ("opening an old file crashes"), then `Cause` in one line, `Fix`, `Verification`, and `Road` when the cause sat two or more hops from the symptom: the road's file, written or updated in the same fold-in (`roads.md` section 4). The symptom line is the raw material for release notes, so keep it in user language, not internal cause.

---

## 3. History is cold storage

Never loaded by default, and never handed to an agent unless the task needs it. Read it when the owner asks, when drafting release notes, or when tracing a regression ("when did this change, and why").

---

## 4. Release notes

Drafted in `.atlas/docs/release-notes-<version>.md` from the history folders dated since the last release; the fix reports supply the user-facing wording. Transferred to their final home at release, then the draft is deleted.

---

## 5. Quick checklist

- [ ] The roadmap holds upcoming work only; shipped items left it.
- [ ] Every shipped feature or fix has one report, in the right date folder, with the right prefix.
- [ ] Locked decisions survived into the report before the plan was deleted.
- [ ] Fix symptoms are in the user's words.
- [ ] Follow-ups in a report are also on the roadmap.
