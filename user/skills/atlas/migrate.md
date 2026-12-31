# Migrate to the .atlas/ layout

You are the Manager running a migration from the old toolkit layout to the `.atlas/` layout. Atlas (the folder holding `atlas.sh`) is at the argument after the command; strip any quotes the owner typed around it. If that is empty, take the `source:` line of `~/.claude/atlas.txt`. If neither gives a folder holding `atlas.sh`, ask the owner for the path before anything else. Below, `<tk>` is that path.

Mapping of old to new, conventions for the inventory, and the rules for dating history: [migrate-reference.md](migrate-reference.md). Read it before step 3.

## Hard rules for the whole run

- **Git is the owner's alone.** Read-only git only (`status`, `diff`, `log`, `show`, `ls-files`, `check-ignore`). Never stage, commit, branch, `git mv`, or `git rm`. Every change stays unstaged for the owner to review. The only git files `atlas.sh` writes are `.git/info/exclude` and, in team mode, `.gitignore`.
- **Nothing old is deleted.** Old files stay in place until step 9; then, with the owner's approval, they move to `.atlas/_migration-backup/`, which git ignores in both modes.
- **Every old file is accounted for.** `.atlas/docs/migration/inventory.md` lists them all. Each step marks its rows done; nothing may stay `pending` before the cleanup.
- **Dispatch on the model each step names, explicitly.** The agents the scaffold installs may not be loaded until the next session: dispatch `general-purpose` agents with an explicit `model`, and open every brief with "Read `.atlas/standards/essentials.md` first."
- **Hydrate lean.** Each brief names exact paths. Never hand an agent the whole old `docs/` folder.
- **In team mode, the shared part is public to the team.** Everything written to `.atlas/README.md`, `standards/`, `overview/`, `indexes/`, and `roadmap/history/` will be committed. It describes the project in the project's own words: no Atlas vocabulary (Manager, Overseer, breakroom, dispatching, toolkit), no personal paths, no link into a working folder.

## Step 0 - Preflight (you, with the owner)

1. **User core.** Run `bash "<tk>/atlas.sh" user` and handle what it reports as in `/atlas install` step 0.1: merges under `~/.claude/atlas-incoming/`, and the hooks to register in `~/.claude/settings.json`, merged only on the owner's yes.
2. Run `git status` and `git rev-parse --abbrev-ref HEAD`. If the project is on its main branch, ask the owner to create a branch; do not create it yourself.
3. **Mode and packs.** Ask for the mode and the packs as in `/atlas install` steps 0.3 and 0.4 (solo by default; `bash "<tk>/atlas.sh" packs` for the list). Recommend UI when `docs/mockups/` exists and Panel when `.claude/breakroom/` does: the old layout had both built in.
4. Tell the owner, in a few lines: what the migration does, that nothing is deleted before their approval in step 9, what will show in `git status`, and the three moments you will pause for them (now, the domain map, the cleanup).
5. Wait for the go-ahead.

## Step 1 - Scaffold (you, script)

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/migrate-scaffold.sh" "<tk>" <solo|team> "<packs>"
```

`<packs>` is the owner's list without `core`. It runs `atlas.sh install` (the `.atlas/` templates, the project core and the packs in `.claude/`, `.claude/atlas.txt`, the `.git/info/exclude` block, and in team mode the `.gitignore` lines); copies the old mockups and breakroom notes into `.atlas/`; and writes `inventory.md` and `customizations.md` in `.atlas/docs/migration/`. A Atlas file whose path is taken by an old file (an old agent with the same name) is not copied: it goes to `.atlas/docs/atlas-incoming/<path>` for step 7, and the script lists it under `merge`. If it refuses, relay its message to the owner and stop.

Then read `.atlas/standards/essentials.md` and sections 3 and 4 of your manual, `dispatching.md` (beside your master prompt). Every dispatch below follows them. Skim the inventory (not the files it lists) to size the steps ahead.

Step 2 is the copying the scaffold already did; its rows are marked done.

## Step 3 - Standards (one agent, sonnet)

Brief: read `.atlas/docs/migration/customizations.md` and the new standards it maps to (migrate-reference.md, table A). Port every project customization into the matching new file:

- A rule the new standard already states: drop it, note it.
- A project-specific rule (a localization rule, a theming exception, a domain invariant): port it into the matching new standard, in that standard's style.
- A whole subject the new standards lack: a new file in `.atlas/standards/`, whose first paragraph names the roles that read it. The Manager attaches it to those roles' briefs; no other file lists it.
- Customizations of the old meta prompt or the old dispatching standard: the Manager's prompt and manual now live at user level and serve every project, so nothing is ported into them. A project rule goes to the matching standard; a working preference of the owner is listed, saying whether it reads as true for every project or for this one only.
- A customization that contradicts the new design (for example "paste every standard into every prompt", or anything letting an agent commit): do NOT port it; list it as a conflict.

Mark the step 3 rows in the inventory. Report under 30 lines: ported (file and one line each), new standards, dropped as redundant, preferences, conflicts.

Review the diff of `.atlas/standards/` yourself; in team mode it will be committed, so check it reads as the project's own rules. Preferences and conflicts go to the owner in step 9.

## Step 4 - Domain map (one agent, sonnet; opus if the old index and overview pass 50,000 characters together)

Brief: read `docs/app-index.md` and `docs/app-overview.md`, and list the top two levels of the source tree. Propose the domain map per `.atlas/standards/documenting.md` section 4 and write it to `.atlas/docs/migration/domain-map.md`:

- Domains that earn a folder, each with sub-domains if any, a one-line scope, and the source directories it covers.
- Small areas that stay as sections in the root files.
- What belongs in `indexes/shared.md`.

**Pause for the owner.** Present the map in a short table with your recommendation. The domain structure shapes every later read, so the owner confirms or adjusts it before step 5.

## Step 5 - Overview and index split (two agents in parallel, sonnet)

Both get `.atlas/docs/migration/domain-map.md` as binding.

- **Overview agent.** Reads `docs/app-overview.md`, `.atlas/standards/documenting.md`, `.atlas/standards/overviews.md`, and the project's package manifest or build files. Writes `root-overview.md`, `general.md`, `tech-stack.md`, and one `overview/<domain>/overview.md` per domain in the map. The commands in `tech-stack.md` come from the manifest, not memory.
- **Index agent.** Reads `docs/app-index.md`, `.atlas/standards/documenting.md`, `.atlas/standards/indexes.md`. Writes `root-index.md`, `shared.md`, and one `indexes/<domain>/index.md` per domain. Checks every path it writes exists; an old entry whose file moved is fixed when the new location is obvious, and listed when it is not.

In team mode, add to both briefs: "These files will be committed and read by the whole team: the project's own words, no reference to `.atlas/docs/`, `.atlas/mockups/`, `.atlas/breakroom/`, or any personal path."

Each marks its inventory row and reports under 20 lines: files written, anything that did not fit the map, stale entries found. Then run `bash .claude/scripts/verify-atlas.sh` and fix the mirroring, routing, budget, and index-path failures before moving on (a haiku agent with the failure lines, or by hand when it is a line or two). Its other failures belong to later steps.

## Step 6 - Roadmap, history, and working docs (in parallel with step 5; disjoint files)

Split the step 6 rows of the inventory into these briefs. For a large `docs/archive/`, give each history agent at most 15 archived docs, by folder or by date.

- **Roadmap and history (sonnet).** Reads `docs/app-roadmap.md`, the archived docs it is given, `.atlas/standards/roadmap.md`, and migrate-reference.md section C. Writes the forward-only `roadmap/roadmap.md`, and one delivery report per shipped feature or refactor into `roadmap/history/YYYY-MM-DD/`. Several docs about one feature make one report. Docs about work that never shipped are not reported: listed for the owner.
- **Ledger (haiku).** If a bugfix ledger exists, turns each entry into a `fix-` report, keeping the user's symptom wording.
- **Working docs (haiku).** Every remaining step 6 row: an active study or plan moves to `.atlas/docs/` under the naming rule; a release-notes draft to `.atlas/docs/release-notes-<version>.md`; anything else is listed for the owner with a one-line description.

Each marks its rows. Copy, never move: the originals stay until step 9. In team mode the history reports are committed: the project's own words, and no link to the old doc they came from.

## Step 7 - Agents, settings, and references (two agents in parallel)

- **Agents and settings (sonnet).** For each file under `.atlas/docs/atlas-incoming/`: merge the Atlas version into the project's file at the same path, keeping the project's handle, persona, and project-specific craft, and taking the new structure (model, tools, what it reads, report, no-delegation); then delete the incoming copy. For every other project agent: add a `model` (you give the tier per agent, by its role, per `dispatching.md` section 3) and a "What you read" section; replace restated house rules with a pointer to the standards, after porting any project-only rule into the right standard. Hooks in `.claude/settings.json` that do what the user-level hooks now do (a guard on agent models, on git writes): list them for the owner, who may drop them to avoid running twice. The report lists every merged path.
- **References (haiku).** Rewrites old paths to new ones (migrate-reference.md, table A) in `CLAUDE.md`, `CLAUDE.local.md`, `.claude/CLAUDE.md`, `.claude/skills/`, and the cross-session memory files (give it your memory directory's path). Touches path references only, nothing else.

Both mark their rows. Then record the merged files as current, so later updates know them:

```bash
bash "<tk>/atlas.sh" resolve <path> [<path>...]
```

## Step 8 - Verify (you)

```bash
bash .claude/scripts/verify-atlas.sh "<memory-dir>"
```

Fix every failure by dispatching a targeted haiku agent with the failure lines, or by hand for a line or two. Re-run until clean. Warnings go to the owner; in team mode, treat a vocabulary warning in a shared file as a failure. Then spot-check yourself: the two root files, one domain's overview and index side by side, and one history report.

## Step 9 - Present and clean up (you, with the owner)

**Pause for the owner.** Present, short:

- The mapping: what each old file became (counts, plus anything unusual).
- Customization conflicts not ported (step 3), stale index entries (step 5), unshipped archived work and unclassified docs (step 6), duplicated hooks (step 7), verify warnings.
- What `git status` shows: typically `CLAUDE.md` and the files whose references changed; in team mode also `.gitignore` and the shared part of `.atlas/`.

Then put the decisions to the owner, one at a time:

1. **Preferences.** The working preferences step 3 listed. Those true for every project: offer to add them to `~/.claude/skills/manager/preferences.md`; those for this project only: offer to keep them in memory. Edit either only with the owner's yes, and show them the lines first.
2. **Tracked Atlas files.** If `verify-atlas.sh` warned that Atlas files are tracked by git (the old layout committed `.claude/`), hand the owner the `git rm --cached` command it printed, to run themselves if they agree.
3. **Cleanup.** On approval:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/backup-legacy.sh"
```

It moves the old untracked files and the migration work files to `.atlas/_migration-backup/<date>/`. Relay what it prints, especially tracked files it left in place.

## Step 10 - Record and hand off (haiku, then you)

Dispatch a haiku agent to write `.atlas/roadmap/history/<today>/chore-migrate-to-ai-layout.md` from your step 9 summary, per `.atlas/standards/roadmap.md`; in team mode it is committed, so the project's own words apply. Then tell the owner what to review and commit, that Atlas's `.claude/` files stay out of git by design, and that `.atlas/_migration-backup/` can go once the new layout has proven itself. From the next session on, start with `/manager`; later Atlas updates go through `/atlas update`.
