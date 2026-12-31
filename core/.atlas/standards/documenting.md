# Documenting Standards

How I keep a project's knowledge base in `.atlas/`. The goal: a new session, a new agent, or a new contributor, with zero memory of past work, orients in minutes, loads only the slice its task needs, and can trust every line it reads. These norms are non-negotiable.

This document is written to my writing rules (plain ASCII, no AI tells - see `.atlas/standards/comments.md`). Note one deliberate difference from code comments: docs ARE the project's process record, so referencing decisions, dates, and history is expected here (it is only forbidden in code comments). Keep the prose clean, factual, and ASCII-legal all the same.

The format of each area has its own standard: `indexes.md`, `overviews.md`, `roadmap.md`, and `mockups.md` in a project that makes mockups. This file holds what they share.

---

## 1. First principles

- **Docs are for the next reader with no memory.** Write so a person (or a fresh session) holding only the repository and these docs can act. Nothing important lives only in a chat or a head.
- **Single source of truth per fact.** Each fact has one home. The overview says what exists, the index says where it lives, the roadmap says what is next, the history says what shipped and why. Do not restate a fact in three files; link instead.
- **Always current, updated in the same pass as the work.** A doc is updated in the same change that makes it true, never "later". A stale doc is worse than none, because it is trusted.
- **Small files, loaded on demand.** The knowledge base is split so a reader opens exactly the slice it needs. Every file has a size budget (in its area's standard); a file past its budget is split, not tolerated. A bloated file taxes every agent that loads it, on every run.
- **Absolute dates.** Convert every relative date ("today", "next week") to an absolute one when writing it down, so it still reads correctly months later.

---

## 2. The shared part and the working folders

`.atlas/` has two parts, and `.atlas/README.md` says how this project sets them up.

- **The shared part:** `README.md`, `standards/`, `overview/`, `indexes/`, `roads/`, and `roadmap/history/`. It describes the project as it is, for anyone who works on it.
<!-- working: private -->
- **The working folders:** `docs/`, `mockups/`, `breakroom/`, and usually `roadmap/roadmap.md`. They hold work in progress: studies, plans, drafts, notes. They are never committed.
<!-- working: shared -->
- **The working folders:** `docs/`, `mockups/`, and `roadmap/roadmap.md`. They hold work in progress: studies, plans, drafts, mockups. In this project they are committed, so every contributor shares them.
- **The private paths:** `.atlas.local/` at the repository root, `breakroom/`, `docs/handoff*.md`, and the regenerated `mockups/*/renders/`. They are never committed.
<!-- working: end -->

The project runs in one of two modes, and git says which:

- **Solo:** all of `.atlas/` is ignored through `.git/info/exclude`, in this clone only. Nothing in it is committed.
<!-- working: private -->
- **Team:** the shared part is committed with the work it describes, and the committed `.gitignore` keeps the working folders out.
<!-- working: shared -->
- **Team:** the shared part is committed with the work it describes. This project also commits its working folders; the committed `.gitignore` keeps out the private paths.
<!-- working: end -->

The rules that hold in both modes:

- Anything the shipped code depends on lives in the code, not in `.atlas/`. Never reference `.atlas/` from code or comments.
<!-- working: private -->
- The shared part never points into a working folder: a link from an overview to a plan breaks for every reader who does not have that plan. A decision worth keeping goes into the shared part itself (an overview, a delivery report).
- Never commit a working folder, and never assume a teammate has one.
<!-- working: shared -->
- The shared part never points into a private path: a teammate does not have it. It may name a study or a mockup, but a study is deleted once its work ships, so a decision worth keeping goes into the shared part itself (an overview, a delivery report).
- Never commit a private path, and never assume a teammate has one. Something one contributor keeps to themselves goes in `.atlas.local/`.
<!-- working: end -->
- Search tools may skip ignored folders. Open `.atlas/` files by explicit path, and locate things through the root files rather than by sweeping.

---

## 3. Layout

```
.atlas/
  README.md                 what .atlas/ is, its two parts, and this project's mode
  standards/                house rules, one subject per file
  overview/
    root-overview.md        routing: the app in two sentences, then one line per domain
    general.md              product, architecture, cross-domain conventions and quirks
    tech-stack.md           stack, versions that matter, the real commands
    <domain>/overview.md    one per domain that has earned a folder
  indexes/
    root-index.md           routing: one line per domain, plus small areas
    shared.md               cross-cutting utilities, libraries, primitives
    <domain>/index.md       one per domain that has earned a folder
  roads/
    index.md                one line per road: the action, its file, the domains it crosses
    <action>.md             the path one action takes through the code, hop by hop (roads.md)
  roadmap/
    roadmap.md              upcoming work only
    history/YYYY-MM-DD/     delivery reports, one per shipped feature or fix
  docs/                     active studies, plans, release-note drafts
  mockups/                  local HTML mockups and their README, in a project that makes mockups
  breakroom/                agent notes channel; its README holds the rules, in a project that runs panels
```

Nothing else goes at the top of `.atlas/`. A new kind of document gets a home in this layout (and in this section) before it is written.

---

## 4. Domains and mirroring

- **A domain** is a feature, module, or area the app is organized around (`billing`, `editor`, `auth`). Use the codebase's own names, kebab-case.
- **A domain earns its own folder** when its section in a root file would pass 800 characters. Until then it is a short section in `root-index.md` and `root-overview.md`. A small app may never need a domain folder.
- **The two trees mirror each other.** `overview/<domain>/` and `indexes/<domain>/` use the same names and the same nesting. `roads/` does not mirror them: a road is keyed by action, and the useful ones cross domains (`roads.md` section 2). A domain with an index has an overview, and the reverse. Knowing a domain name is enough to derive both paths. The one exception is `indexes/shared.md`: shared code is described by its own doc comments, not by an overview.
- **Sub-domains nest the same way:** `indexes/editor/toolbar/index.md` and `overview/editor/toolbar/overview.md`. A parent file routes to its children.
- **Renaming, splitting, or merging a domain** moves both trees and updates both root files in the same pass. The `new-domain` skill does it.

---

## 5. Working docs and the feature lifecycle

`.atlas/docs/` holds active work only: study docs, plan docs, release-note drafts, and the session handoff. Names are kebab-case and say what the file is: `start-menu-study.md`, `start-menu-plan.md`, `release-notes-1.4.0.md`. The handoff is always `handoff.md`, written by the `handoff` skill; once loaded it becomes `handoff-last.md`, overwritten by the next one.

Every non-trivial feature moves through the same stages:

1. **Study** - explores the design space and the relevant lenses (data, systems, UX, UI).
2. **Locked decisions** - the study ends with the decisions confirmed, written down.
3. **Plan** - the locked decisions, the phases, and the exact touch points. Keep it current during the build (status per phase, resolved open questions), so a mid-build handoff loses nothing.
4. **Phased build** - the plan's phases, each verified and checkpointed.
5. **Fold in** - when it lands, in one pass: write the delivery report (`roadmap.md` section 2), update the domain overview and index, remove the item from the roadmap, retire its mockup (`mockups.md` section 7), and delete the study and plan. The report carries the locked decisions forward; the study and plan must not linger as a second, contradicting record. The `fold-in` skill runs this stage.

---

## 6. What to update, and when

| Change | Update in the same pass |
| --- | --- |
| Feature shipped | Delivery report, domain overview, domain index, roadmap (the item leaves), study and plan deleted |
| Bug fixed | `fix-` delivery report; the overview only if it described the broken behavior; the road its `Road:` line names, written or updated (`roads.md` section 4) |
| Feature crossing three or more domains shipped | The road the plan named for its main action |
| File moved, renamed, or split | Every index entry and every road hop that points to it |
| Function, handler, or command renamed | Every road hop that names it |
| Action removed | Its road and its line in `roads/index.md` |
| Shared utility added or changed | `indexes/shared.md` |
| Domain added, split, or renamed | Both trees and both root files (section 4) |
| Stack, version, or command changed | `overview/tech-stack.md` |
| Work discovered | `roadmap/roadmap.md` |
| Decision changed mid-build | The plan, and the mockup if one is the reference |

---

## 7. Cross-session memory

If the tooling keeps cross-session memory (persistent notes carried between working sessions), treat it as a complement to `.atlas/`, not a duplicate. `.atlas/` describes the project's state; memory holds the working conventions and the "why" behind decisions a future session needs. Memory reflects what was true when written - verify a file or flag it names still exists before relying on it. Keep each memory to one fact, indexed by a one-line hook.

---

## 8. Writing quality

- ASCII characters only, same as code (no em dash, no smart quotes, no emoji outside deliberate release notes). See `.atlas/standards/comments.md` for the character table.
- Factual and tight. State decisions and their reasons plainly; skip the hedging and the rationale spirals.
- Link between docs instead of copying. If two docs need the same fact, one owns it and the other points to it.
- Structure for scanning: short sections, clear headers, tables or lists where they carry the load.

---

## 9. Quick checklist

- [ ] Every doc touched by this change was updated in the same pass (section 6).
- [ ] Each fact has one home; no duplicated or contradicting copies.
- [ ] Every file is within its budget, or was split.
- [ ] `overview/` and `indexes/` still mirror each other; both root files route to every domain.
- [ ] Every road hop still names a file and a symbol that exist; `roads/index.md` lists every road.
- [ ] Shipped work has a delivery report; its study and plan are gone; the roadmap is forward-only.
- [ ] Dates are absolute; prose is clean ASCII with no AI tells.
<!-- working: private -->
- [ ] No working folder got committed, the shared part points into none of them, and no code references `.atlas/`.
<!-- working: shared -->
- [ ] No private path got committed, the shared part points into none of them, and no code references `.atlas/`.
<!-- working: end -->
