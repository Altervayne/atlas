# .atlas

This folder is the project's knowledge base for coding agents and for people: what the app does, where its code lives, the house rules, and what shipped and why. It is written to be read by a reader with no memory of past work. Code never depends on it and never references it.

## Two parts

| Part | Folders | Holds |
| --- | --- | --- |
| Shared | `README.md`, `standards/`, `overview/`, `indexes/`, `roads/`, `roadmap/history/` | The project as it is: the rules, what exists, where it lives, the paths its actions take, what shipped. |
<!-- working: private -->
| Working | `docs/`, `mockups/`, `breakroom/`, `roadmap/roadmap.md` | Work in progress: studies, plans, drafts, mockups, notes. Never committed. |
<!-- working: shared -->
| Working | `docs/`, `mockups/`, `roadmap/roadmap.md` | Work in progress: studies, plans, the roadmap, mockups. Committed in this project, so every contributor works on them. |
| Private | `../.atlas.local/`, `breakroom/`, `docs/handoff*.md`, `mockups/*/renders/` | What one contributor keeps to themselves, and the regenerated renders. Never committed. |
<!-- working: end -->

<!-- working: private -->
The shared part never points into a working folder. Layout and upkeep rules: `standards/documenting.md`.
<!-- working: shared -->
The shared part never points into a private path. Layout and upkeep rules: `standards/documenting.md`.
<!-- working: end -->

## Two modes

The mode is not written anywhere: git says which one a clone is in.

- **Solo.** All of `.atlas/` is ignored through `.git/info/exclude`, so it never reaches the repository and is invisible to anyone else. `git check-ignore .atlas/standards` succeeds.
<!-- working: private -->
- **Team.** The shared part is committed with the work it describes. The committed `.gitignore` lists the working folders, so each contributor keeps their own. `git check-ignore .atlas/standards` fails and `git check-ignore .atlas/docs` succeeds.
<!-- working: shared -->
- **Team.** The shared part is committed with the work it describes. `git check-ignore .atlas/standards` fails.
<!-- working: end -->

<!-- working: private -->
`roadmap/roadmap.md` is personal by default in team mode. A team that plans together removes it from `.gitignore` and commits it.
<!-- working: shared -->
This project is a team project whose working folders are shared too: studies, plans, mockups, and the roadmap are committed, so every contributor can read and change them. The committed `.gitignore` keeps out only the private paths above. Anything a contributor keeps to themselves goes in `.atlas.local/` at the repository root.
<!-- working: end -->

## Joining a team project

<!-- working: private -->
The shared part arrives with the clone. Create the working folders you need (`docs/`, `mockups/`, `breakroom/`); git ignores them already. `mockups/` and `breakroom/` each start with a `README.md` that holds their rules, so they are set up, not just created. Read `overview/root-overview.md` and `indexes/root-index.md` first, then `standards/essentials.md`.
<!-- working: shared -->
Everything but the private paths arrives with the clone: the studies, the mockups (open each `index.html` by double-click; the mockup render script makes its PNGs), and the roadmap. Create `.atlas.local/` for your own notes; git ignores it already. Read `overview/root-overview.md` and `indexes/root-index.md` first, then `standards/essentials.md`.
<!-- working: end -->
