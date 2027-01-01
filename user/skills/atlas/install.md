# Install Atlas in an existing project

You are the Manager installing Atlas in a project. Atlas (the folder holding `atlas.sh`) is at the argument after the command; strip any quotes the owner typed around it. If that is empty, take the `source:` line of `~/.claude/atlas.txt`. If neither gives a folder holding `atlas.sh`, ask the owner for the path before anything else. Below, `<tk>` is that path.

Unlike a fresh project, this one already holds knowledge: a README and docs, instruction files written for agents (`CLAUDE.md`, `AGENTS.md`, Cursor or Copilot rules), planning notes, and the cross-session memory past sessions kept. The install fills `.atlas/` from the code and from all of that, so nothing an agent once knew is lost. How each kind of source is handled, the inventory conventions, and the rules for dating history: [install-reference.md](install-reference.md). Read it before step 2.

## Hard rules for the whole run

- **Git is the owner's alone.** Read-only git only (`status`, `diff`, `log`, `show`, `ls-files`, `check-ignore`). Never stage, commit, branch, `git mv`, or `git rm`. Every change stays unstaged for the owner to review. The only git files `atlas.sh` writes are `.git/info/exclude` and, in team mode, `.gitignore`.
- **Tracked files stay where they are.** A tracked doc remains the home of its facts: `.atlas/` points to it rather than copying it. Editing a tracked instruction file is the owner's call, in step 8.
- **Nothing is deleted.** Untracked sources stay in place until step 8; then, with the owner's approval, those fully carried into `.atlas/` move to `.atlas/_migration-backup/`, which git ignores in both modes.
- **Memory is read, not edited, until step 8.** No agent writes to the memory directory or to the owner's files in `~/.claude/`.
- **Every source is accounted for.** `.atlas/docs/migration/inventory.md` lists them all. Each step marks its rows; nothing may stay `pending` before the cleanup.
- **Code beats docs.** Where a doc or a memory entry contradicts the code, the code wins, and the contradiction is reported, never copied.
- **Dispatch on the model each step names, explicitly.** The agents the install adds may not be loaded until the next session: dispatch `general-purpose` agents with an explicit `model`, and open every brief with "Read `.atlas/standards/essentials.md` first."
- **Hydrate lean.** Each brief names exact paths, taken from its step's inventory rows. Never hand an agent a whole docs folder.
- **In team mode, the shared part is public to the team.** Everything written to `.atlas/README.md`, `standards/`, `overview/`, `indexes/`, and `roadmap/history/` will be committed. It describes the project in the project's own words: no Atlas vocabulary (Manager, Overseer, breakroom, dispatching, toolkit), no personal paths, no link into a working folder.

## Step 0 - Preflight (you, with the owner)

1. **User core.** Run `bash "<tk>/atlas.sh" user`. It installs or refreshes the Manager, the handoff skill, the hooks, and the install skills in `~/.claude/`, and never overwrites a file the owner changed (a changed file whose Atlas version also moved lands in `~/.claude/atlas-incoming/`: merge it with the owner, then record it with `bash "<tk>/atlas.sh" user --resolve <path>`, the path relative to `~/.claude/`). If it says `settings.json` does not register some hooks, show the owner the `hooks` block of `<tk>/user/settings-snippet.json` and offer to merge it into `~/.claude/settings.json`, keeping every entry already there. Edit that file only on the owner's yes; the hooks guard the whole install, so recommend it.
2. **Layout.** Run `git status` and `git rev-parse --abbrev-ref HEAD`. If the project is on its main branch, ask the owner to create a branch; do not create it yourself. Then:
   - `.claude/META-PROMPT.md`, `.claude/standards/`, or `docs/app-*.md` exists: the old toolkit. Stop and tell the owner to run `/atlas migrate`.
   - `.ai/master-prompt.md` or `.claude/atlas.txt` exists: already on Atlas. Stop and tell the owner to run `/atlas update`.
   - `git ls-files .atlas/overview` lists files: a team project whose `.atlas/` came with the clone. Take the join path below, not steps 1 to 9.
   - `.atlas/` exists otherwise: set up by hand or half-installed. Stop and tell the owner to run `/atlas update`, which adopts it.
3. **Mode.** Ask the owner as `${CLAUDE_SKILL_DIR}/mode-and-packs.md` section 1 says: a question with solo, team, and team with the working folders shared, the recommendation first, judged from `git log` and the remote. Whichever they pick, Atlas's own files in `.claude/` stay out of git, one path each in `.git/info/exclude`, and the project's own agents and skills are untouched.
4. **Packs.** Ask as `mode-and-packs.md` section 2 says: the recommended set judged from the code, the core alone, or pack by pack. The default when the owner has no view is the recommended set. Then ask how agents may use git, as section 3 says: read-only, branch, or free.
5. **The plan.** Tell the owner, in a few lines: what the install does, what it reads (docs, instruction files, memory), that tracked files never move and nothing is deleted before their approval in step 8, what will show in `git status` (in team mode: `.gitignore` and the shared part of `.atlas/`; in solo mode: nothing from `.atlas/`), and the three moments you will pause for them (now, the domain map, the cleanup).
6. Wait for the go-ahead.

## Join path - a team project cloned with its .atlas/

The shared part is already filled and committed by the team: nothing is inventoried or refilled.

1. Ask for the packs and the git choice (step 0.4; the mode is already team). Both are per contributor: Atlas's `.claude/` files are never committed.
2. Run `bash "<tk>/atlas.sh" install --git <choice> --packs "<packs>"`. It sees the tracked `.atlas/` and joins in team mode, with the working folders shared when the team commits them: it adds Atlas's `.claude/` files, the working-folder templates (`roadmap/roadmap.md`, and the `README.md` of `mockups/` and `breakroom/` when their pack is chosen), and the exclusion lines. It adds the `.gitignore` lines only if the team's `.gitignore` has none of them.
3. A file it reports under `merge` collides with one of the project's own: merge it as in step 6, then run `bash "<tk>/atlas.sh" resolve <path>`.
4. Run `bash .claude/scripts/verify-atlas.sh`. Failures in the shared part belong to the team: list them for the owner, do not fix them unasked.
5. Tell the owner: `git status` should show nothing new, or only `.gitignore` if the team had not ignored the working folders yet. Then fill `roadmap/roadmap.md` with them, or leave it for the first `/manager` session.

## Step 1 - Scaffold and inventory (you, script)

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/install-scaffold.sh" --git <read-only|branch|free> "<tk>" <solo|team|team-shared> "<packs>" "<memory dir>"
```

`<packs>` is the owner's list without `core` (an empty string for the core alone). `<memory dir>` is your cross-session memory directory for this project, as your system prompt gives it, in forward slashes. Leave it out if you have none; the script then looks in Claude Code's default place.

The script first lists every source of project knowledge it finds, then runs `atlas.sh install`: the `.atlas/` templates, the project core and the packs in `.claude/`, `.claude/atlas.txt`, the `.git/info/exclude` block, and in team mode the `.gitignore` lines. A Atlas file whose path is already taken by a different project file is not copied: it goes to `.atlas/docs/atlas-incoming/<path>` for a merge in step 6, and the script lists it under `merge`. Last, it writes `.atlas/docs/migration/inventory.md`: every source with its kind, size, tracked state, owning step, and status. If it refuses, relay its message to the owner and stop.

Then read `.atlas/standards/essentials.md` and sections 3 and 4 of your manual, `dispatching.md` (beside your master prompt). Every dispatch below follows them. Read the inventory (not the files it lists) against what you know of the project:

- A source the sweep missed (an unusual folder name, a format it skips): add a row by hand, in the right step (install-reference.md, section A).
- A row that is clearly noise (a vendored package's README, a test fixture): mark it `dropped - <reason>`.

## Step 2 - Rules (one agent, sonnet)

Brief: read the step 2 rows (instruction files and the memory entries routed here), install-reference.md sections A and D, and the standards they touch. For each rule or entry:

- A rule a standard already states: note it, nothing to port.
- A project rule (a naming scheme, a framework convention, a forbidden pattern, a localization rule, a domain invariant): port it into the matching standard in `.atlas/standards/`, in that standard's style.
- A whole subject the standards lack: a new file in `.atlas/standards/`, whose first paragraph names the roles that read it (implementer, qa, planner, and so on). The Manager attaches it to those roles' briefs; no other file lists it.
- A fact about the project rather than a rule (a command, the architecture, where something lives): do not port it; list it for step 4, with its source.
- A working preference of the owner (how they want reports, their role, how they like to collaborate): do not port it; list it, saying whether it reads as true for every project or for this one only.
- A rule that contradicts Atlas's design (agents committing, skipping verification, every rule pasted into every prompt): do NOT port it; list it as a conflict.

Mark the step 2 rows per install-reference.md section B. Report under 30 lines: ported (file and one line each), new standards, already covered, facts for step 4, preferences, conflicts.

Review the diff of `.atlas/standards/` yourself. In team mode it will be committed: check it reads as the project's own rules. Keep the facts list for step 4; preferences and conflicts go to the owner in step 8.

## Step 3 - Domain map (one agent, sonnet; opus past 200 source files or with no clear module structure)

Brief: read the root README and the architecture or design docs you pick from the inventory (by path, at most five), list the top two levels of the source tree, and name the package manifests, build files, and entry points. Propose the domain map per `.atlas/standards/documenting.md` section 4 and write it to `.atlas/docs/migration/domain-map.md`:

- Domains that earn a folder, each with sub-domains if any, a one-line scope, and the source directories it covers.
- Small areas that stay as sections in the root files.
- What belongs in `indexes/shared.md`.

Where a doc describes a structure the code no longer has, the map follows the code and notes the gap.

**Pause for the owner.** Present the map in a short table with your recommendation. The domain structure shapes every later read, so the owner confirms or adjusts it before step 4.

## Step 4 - Overview and index (two agents in parallel, sonnet)

Both get `.atlas/docs/migration/domain-map.md` as binding.

- **Overview agent.** Reads `.atlas/standards/documenting.md`, `.atlas/standards/overviews.md`, the package manifests and CI config, the step 4 rows you pick (the docs that describe the product, architecture, setup, or conventions, never the whole list), the memory entries routed to step 4, and the facts list from step 2. Writes `root-overview.md`, `general.md`, `tech-stack.md`, and one `overview/<domain>/overview.md` per domain in the map. The commands in `tech-stack.md` come from the manifests and CI config; a command found only in a doc or a memory entry is checked against them first. A tracked doc that covers a topic in depth is linked by path, not copied: the overview carries the two lines an agent needs and the pointer. An untracked doc is never linked from the overview: what it holds is folded in, since it moves to the backup in step 8. What it cannot confirm from the code becomes an open question.
- **Index agent.** Reads `.atlas/standards/documenting.md` and `.atlas/standards/indexes.md`. Writes `root-index.md`, `shared.md`, and one `indexes/<domain>/index.md` per domain. The project's own docs folders get one entry each, not one per file. Checks that every path it writes exists and is tracked or part of `.atlas/`.

In team mode, add to both briefs: "These files will be committed and read by the whole team: the project's own words, no reference to `.atlas/docs/`, `.atlas/mockups/`, `.atlas/breakroom/`, or any personal path."

Each marks its rows and reports under 20 lines: files written, open questions, contradictions between docs and code, memory entries about upcoming work (for you to add to the roadmap), and any row it thinks belongs to another step. Then run `bash .claude/scripts/verify-atlas.sh` and fix the mirroring, routing, budget, and index-path failures before moving on (a haiku agent with the failure lines, or by hand when it is a line or two). Its other failures belong to later steps.

## Step 5 - Roadmap and working docs (in parallel with step 4; disjoint files)

Brief (sonnet): read the step 5 rows (to-do lists, roadmaps, backlogs, plans, specs, notes), `.atlas/standards/roadmap.md`, and install-reference.md section C. Then:

- **Roadmap.** Write the forward-only `roadmap/roadmap.md`: open items, work in progress first. Done items are not carried over.
- **Active work.** A study or plan for work in progress or next on the roadmap goes to `.atlas/docs/<slug>-study.md` or `<slug>-plan.md`.
- **Shipped work.** One delivery report in `roadmap/history/YYYY-MM-DD/` only when the decisions and their reasons are written nowhere else but an untracked doc. Work recorded in a tracked doc or the changelog gets no report: the tracked file is its record. In team mode the report is committed: the project's own words, and no link to the untracked doc it came from.
- **Anything else:** `owner - <one-line description>`.

Copy, never move: the originals stay until step 8. More than 15 step 5 rows: split them across agents by folder, one of them owning `roadmap.md`. Report under 20 lines: items carried, docs left for the owner.

When steps 4 and 5 are both back, add the memory entries about upcoming work the overview agent listed to `roadmap.md` yourself.

## Step 6 - Claude config (one agent, sonnet)

Brief: the step 6 rows, plus every file under `.atlas/docs/atlas-incoming/` if present.

- **Atlas files that collided.** For each file under `.atlas/docs/atlas-incoming/`, the project already had a different file at the same path. For an agent or a skill, merge the Atlas version into the project's: keep the project's handle, persona, and project-specific craft, and take Atlas's structure (model, tools, what it reads, report, no-delegation). For anything else, merge what each side adds. Then delete the incoming copy. The report lists every merged path.
- **Other project agents.** Add a `model` (you give the tier per agent, by its role, per `dispatching.md` section 3) and a "What you read" section; replace restated house rules with a pointer to the standards, after porting any project-only rule into the right standard.
- **Project hooks.** Hooks in `.claude/settings.json` that do what the user-level hooks already do (a guard on agent models, on git writes): list them for the owner, who may drop them to avoid running twice. Edit nothing there.
- **Project skills and commands.** One that duplicates an Atlas skill is listed for the owner, not removed. The others need nothing: the Manager finds skills in `.claude/skills/`.

Marks its rows; report under 20 lines. Then record each merged path as current, so later updates know it:

```bash
bash "<tk>/atlas.sh" resolve <path> [<path>...]
```

## Step 7 - Verify (you)

```bash
bash .claude/scripts/verify-atlas.sh
```

Fix every failure by dispatching a targeted haiku agent with the failure lines, or by hand for a line or two. Re-run until clean. Warnings go to the owner; in team mode, treat a vocabulary warning in a shared file as a failure. Then spot-check yourself: the two root files, one domain's overview and index side by side, and three rows marked `done` against what they became.

## Step 8 - Present and clean up (you, with the owner)

**Pause for the owner.** Present, short:

- What each kind of source became, in counts ("12 rules ported into 4 standards, 9 memory entries carried, 3 plans moved to `.atlas/docs/`, 22 tracked docs linked"), plus anything unusual.
- Conflicts not ported (step 2), open questions and doc-code contradictions (step 4), `owner` rows (step 5), duplicated hooks and commands (step 6), verify warnings.
- What `git status` shows: in solo mode, only files the install edited outside `.atlas/` (none, unless the owner approved one); in team mode, `.gitignore` and the shared part of `.atlas/`, which the owner reads before committing.

Then put four decisions to the owner, one at a time:

1. **Backup.** Move the untracked sources fully carried into `.atlas/` out of the tree. On approval run `bash "${CLAUDE_SKILL_DIR}/scripts/backup-sources.sh"`; on refusal, `bash "${CLAUDE_SKILL_DIR}/scripts/backup-sources.sh" --workfiles-only`. Relay what it prints.
2. **Preferences.** The working preferences step 2 listed. Those true for every project: offer to add them to `~/.claude/skills/manager/preferences.md`, the Manager's own file. Those for this project only: offer to keep them in memory. Edit `preferences.md` only with the owner's yes, and show them the lines first.
3. **Memory.** List the entries marked "memory entry now redundant": their facts now live in `.atlas/`, and a second copy will drift. On approval, delete those files and their lines in `MEMORY.md` yourself. Entries marked `kept` stay.
4. **Instruction files.** `CLAUDE.md` and its kin load into every agent's context on every run, so a rule written there and in a standard is paid for twice. Offer to slim each one to what `.atlas/` does not cover:
   - Solo mode: `.atlas/` is invisible to teammates and to other tools, so recommend keeping a file whole when anyone else relies on it.
   - Team mode: `.atlas/` is committed, so `CLAUDE.md` can shrink to the few lines every session needs plus a pointer to `.atlas/README.md` and `.atlas/standards/essentials.md`. Recommend that, in the project's own words.
   - Edit only the files the owner names.

## Step 9 - Record and hand off (haiku, then you)

Dispatch a haiku agent to write `.atlas/roadmap/history/<today>/chore-set-up-ai-knowledge-base.md` from your step 8 summary, per `.atlas/standards/roadmap.md`. It describes what `.atlas/` now covers and where the project's knowledge came from; in team mode it is committed, so the project's own words apply.

Then tell the owner what to review and commit: in team mode `.gitignore`, the shared part of `.atlas/`, and any instruction file they had slimmed; in solo mode only the instruction files they had slimmed. Say that Atlas's `.claude/` files stay out of git by design, and that `.atlas/_migration-backup/` can go once the new layout has proven itself. From the next session on, start with `/manager`.
