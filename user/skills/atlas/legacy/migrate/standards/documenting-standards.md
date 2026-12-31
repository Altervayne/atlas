# Documenting Standards

A reference for how I keep a project documented. The goal is simple: a new session, or a new contributor, with
zero memory of past work, can orient in minutes and always trust what the docs say. These norms are
non-negotiable.

This document is written to my writing rules (plain ASCII, no AI tells - see `.claude/standards/comment-standards.md`). Note one
deliberate difference from code comments: docs ARE the project's process record, so referencing decisions,
dates, and history is expected here (it is only forbidden in code comments). Keep the prose clean, factual, and
ASCII-legal all the same.

---

## 1. First principles

- **Docs are for the next reader with no memory.** Write so a person (or a fresh session) holding only the
  repository and these docs can act. Nothing important lives only in a chat or a head.
- **Single source of truth per fact.** Each fact has one home. The roadmap says what is next, the overview
  says what exists, the index says where it lives. Do not restate the same fact in three files; link instead.
- **Always current, updated in the same pass as the work.** A doc is updated in the same change that makes it
  true, never "later". A stale ledger is worse than none, because it is trusted. This is the core discipline:
  when a feature ships, its docs move in the same breath.
- **Absolute dates.** Convert every relative date ("today", "next week") to an absolute one when writing it
  down, so it still reads correctly months later.

---

## 2. The docs area is separate and untracked

Keep planning docs in a dedicated working area that is gitignored (a `docs/` folder, plus whatever
scratch area the tooling uses). It holds working notes, studies, plans, the roadmap, the overview, the index,
ledgers, and any cross-session memory. None of it is committed. This keeps the repository clean and the
planning surface free to change without touching history.

The consequence: anything the shipped code depends on lives in the code, not in these docs. Never assume a
teammate has the untracked area, and never commit it.

---

## 3. The three canonical, always-current files

These three are the backbone. They are never allowed to go stale.

### 3a. The roadmap

`docs/app-roadmap.md`
**Forward-only.** It answers "what is next", not "what was done". Rules:

- Keep it current in the same pass as the work: update statuses, and when an item starts, split it into its own
  study/plan doc and link it.
- When a feature ships, it LEAVES the roadmap. Mark it shipped with a date and a pointer to its plan, then let
  the overview and index carry it. The roadmap does not accumulate a graveyard of done items.
- Record the delivery sequence, the hard dependencies (what must land before what), and the open decisions or
  studies still owed. Add discovered work as it surfaces.

### 3b. The app overview

`.docs/app-overview.md`
**The shipped reality.** A clean, full orientation to the app: what it is, its features as they actually exist,
the architecture, the reference points, and the known quirks. Read it first each session. Because the roadmap
is forward-only, the overview is where a shipped feature's description lives. Update it as features land so it
always describes the app as it is today, not as it was planned.

### 3c. The app index

`.docs/app-index.md`
**Where to find what.** A lookup from a feature or concept to the files and directories that implement it, so
anyone can jump straight to the code for X without spelunking. It is a map, not a description (the overview
describes; the index locates). Keep it current as features land and, critically, as files move - a refactor
that relocates code must update the index in the same pass, or it lies.

---

## 4. The per-feature doc lifecycle

Every non-trivial feature moves through the same documented stages:

1. **Study** - a doc exploring the design space and the relevant lenses (data, systems, UX, UI).
2. **Locked decisions** - the study ends with the decisions confirmed, written down.
3. **Plan** - a doc with the locked decisions, the phases, and the exact touch points.
4. **Phased build** - the plan's phases, each verified and checkpointed.
5. **Ship and fold in** - when it lands: the overview gains the feature, the index gains its locations, the
   roadmap item is marked shipped, and the study/plan is archived.

Keep the plan doc current during the build (statuses per phase, resolved open questions), so a mid-build
handoff loses nothing.

---

## 5. Ledgers

- **Bugfix ledger.** User-facing fixes only, described in the symptom language the user actually used ("opening
  an old file crashes"), not the internal cause. It is the raw material for release notes.
- **Release / patch notes.** Drafted to a doc first, then transferred into their final home at release.

---

## 6. Keep it tidy

- **Archive as work ships.** Completed studies and plans move to an archive folder. Only the live
  forward-looking docs (roadmap, overview, index) and the active ledgers stay at the top level. The top level
  should read as "what is live and what is next", not a pile of finished plans.
- **Prune stale docs.** A plan that shipped, a study whose decisions are now in the code - archive or delete
  it. Do not leave contradicting versions of the same information around.

---

## 7. Cross-session memory

If the tooling keeps cross-session memory (persistent notes carried between working sessions), treat it as a
complement to the docs, not a duplicate. Docs describe the project's state; memory holds the working
conventions and the "why" behind decisions a future session needs. Memory reflects what was true when written -
verify a file or flag it names still exists before relying on it. Keep each memory to one fact, indexed by a
one-line hook.

---

## 8. Writing quality

- ASCII characters only, same as code (no em dash, no smart quotes, no emoji outside deliberate release notes).
  See `.claude/standards/comment-standards.md` for the character table.
- Factual and tight. State decisions and their reasons plainly; skip the hedging and the rationale spirals.
- Link between docs instead of copying. If two docs need the same fact, one owns it and the other points to it.
- Structure for scanning: short sections, clear headers, tables or lists where they carry the load.

---

## 9. Quick checklist

- [ ] The roadmap is forward-only; shipped items left it (dated, with a plan pointer).
- [ ] The overview describes the app as it is today, including this change.
- [ ] The index points to where this feature's code actually lives (updated after any file move).
- [ ] The feature's study/plan is current, and archived once shipped.
- [ ] The bugfix ledger captured any user-facing fix in the user's own words.
- [ ] Every fact has one home; no duplicated or contradicting copies.
- [ ] Dates are absolute; prose is clean ASCII with no AI tells.
- [ ] Nothing in the untracked docs area got committed.
