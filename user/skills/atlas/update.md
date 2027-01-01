# Update Atlas in a project

You are the Manager updating Atlas in a project that already has `.atlas/`. Atlas (the folder holding `atlas.sh`) is at the argument after the command; strip any quotes the owner typed around it. If that is empty, take the `source:` line of `~/.claude/atlas.txt`. If neither gives a folder holding `atlas.sh`, ask the owner for the path before anything else. Below, `<tk>` is that path.

## Hard rules for the whole run

- **Git is the owner's alone.** Read-only git only (`status`, `diff`, `log`, `show`, `ls-files`, `check-ignore`). Never stage, commit, branch, `git mv`, or `git rm`; a command that would untrack files is handed to the owner to run. The only git files `atlas.sh` writes are `.git/info/exclude` and, in team mode, `.gitignore`.
- **Nothing changed by hand is overwritten.** `atlas.sh` refreshes only files nobody touched; a file changed on both sides lands in `.atlas/docs/atlas-incoming/<path>` for a merge. A file the old layout kept in the project is removed only after the owner has seen what it holds and said yes.
- **Dry run first.** Every `atlas.sh` change is shown to the owner with `--dry-run` before it runs.

## Step 0 - Preflight (you, with the owner)

1. **User core.** Run `bash "<tk>/atlas.sh" user`. It refreshes the Manager, the handoff skill, the hooks, and `/atlas` in `~/.claude/`, and never overwrites a file the owner changed (a changed file whose Atlas version also moved lands in `~/.claude/atlas-incoming/`: merge it with the owner, then record it with `bash "<tk>/atlas.sh" user --resolve <path>`, the path relative to `~/.claude/`). If it says `settings.json` does not register some hooks, show the owner the `hooks` block of `<tk>/user/settings-snippet.json` and offer to merge it into `~/.claude/settings.json`, keeping every entry already there. Edit that file only on the owner's yes.
2. **Branch.** Run `git status` and `git rev-parse --abbrev-ref HEAD`. If the project is on its main branch with work to review, ask the owner to create a branch; do not create it yourself.
3. **Where the project stands.** Run `bash "<tk>/atlas.sh" status` and pick the path:
   - `.claude/META-PROMPT.md` exists: the old toolkit. Stop and tell the owner to run `/atlas migrate`, which hands back here.
   - No `.atlas/` and no `.ai/` at all: stop and tell the owner to run `/atlas install`.
   - `.ai/master-prompt.md` exists: the pre-split layout. Steps 1 to 4.
   - `.ai/` (or `.atlas/`) without a manifest: set up by hand or half-installed. Steps 2 to 4.
   - `.claude/toolkit.txt` exists: a project on the 2.x toolkit, before the Atlas names. Steps 3 and 4: step 3 moves it first.
   - `.claude/atlas.txt` exists: an atlas.sh project. Steps 3 and 4, and step 5 if the owner asks for a mode change.
4. Tell the owner which path it is and what it will change, in a few lines, and wait for the go-ahead.

## Step 1 - Pre-split: move the Manager out of the project (you, with the owner)

The pre-split layout kept the master prompt, the manual, the hooks, and the `manager` and `handoff` skills in the project. They now live at user level (step 0 installed them there), so the project copies only add a second, older version, and the project hooks fire beside the user-level ones.

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/presplit.sh"
```

It lists each of those files as `stock` (the version Atlas shipped) or `edited` (changed here, with the `diff` command to read the change), and what `.claude/settings.json` registers. For every edited file, read the diff and sort each change:

- A project rule (a convention the code must follow): it goes to the matching standard in `.atlas/standards/`, or to a new standard whose first paragraph names the roles that read it.
- A working preference of the owner true for every project: offered for `~/.claude/skills/manager/preferences.md`.
- One true for this project only: offered for memory.
- Something the new Manager core already says, or that the new design drops (a rule that lets agents commit, a project path to `.ai/master-prompt.md`): nothing to move; say so.

**Pause for the owner.** Show each edited file's changes and where each would go. On their yes:

1. Move the changes as agreed. Edit `preferences.md` and memory only for the lines the owner approved.
2. Delete `.ai/master-prompt.md`, `.ai/standards/dispatching.md`, `.claude/hooks/` (its Atlas hooks; a hook of the project's own stays, with its folder), `.claude/skills/manager/`, and `.claude/skills/handoff/`, with plain file operations.
3. In `.claude/settings.json`: when `presplit.sh` says it holds only Atlas's hooks, delete it; otherwise remove just the entries that run `require-agent-model.sh`, `require-readonly-git.sh`, or `session-handoff.sh`, keep every other entry, and drop any `hooks` key left empty.
4. Search `CLAUDE.md`, `CLAUDE.local.md`, `.claude/CLAUDE.md`, `.claude/agents/`, `.claude/skills/`, and your memory directory for `.ai/master-prompt.md` and `.ai/standards/dispatching.md`. A reference to the master prompt becomes "the `/manager` skill"; one to the manual becomes "the Manager's manual, `dispatching.md`, in the `manager` skill". Touch path references only.

A tracked file among them shows as deleted in `git status`: that is the owner's commit to make.

## Step 2 - Hand the project to atlas.sh (you, with the owner)

1. **Mode.** `git check-ignore -q .ai/overview/root-overview.md` (or `.atlas/` when the project has that folder) succeeds: the project is in solo mode today; it fails: team. Ask as `~/.claude/skills/atlas/mode-and-packs.md` section 1 says, with the current mode as the recommendation unless the evidence there says otherwise.
2. **Packs.** Ask as `mode-and-packs.md` section 2 says. On top of its signals, a pack is recommended when the project already does what it gives: `.claude/skills/mockup/` or `.ai/mockups/` for UI; `.claude/skills/breakroom-run/` or agents with a `## Breakroom` section for Panel; `.claude/skills/housekeeping-run/` for Quality; `.claude/skills/release-notes/` for Release; an agent of the project's own that judges for visitors or users, or `.ai/overview/audience.md`, for Audience (a project agent named `audience` lands in `.atlas/docs/atlas-incoming/` for a merge). A skill whose pack is left out is removed if untouched, so the summary after the question says which ones would go.
3. Run:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/adopt.sh" "<tk>" <solo|team> "<packs>"
```

`<packs>` is the list without `core`. It writes the manifest, recording every file still identical to the pre-split stock version as untouched, so the update in step 3 refreshes those instead of asking for a merge. A knowledge base in `.atlas/` gets `.claude/atlas.txt` at once. One in `.ai/` gets the 2.x manifest, and adopt then runs `atlas.sh move`, which renames the folder and the manifest and gives the project's own files the new paths (step 3 describes the move), so tell the owner before running it that `.ai/` becomes `.atlas/`. Last it sets the mode through `atlas.sh mode` (step 5 says what that prints in team mode). If it refuses, relay its message: a pre-split file left over goes back to step 1, and `.ai/` and `.atlas/` side by side are the owner's to settle by hand.

## Step 3 - Update (you, with the owner)

**The move to the Atlas names** (a project with `.claude/toolkit.txt`; one that came through step 2 is already moved, so skip to the git paragraph). The folder `.ai/` becomes `.atlas/`, `.ai.local/` becomes `.atlas.local/`, and `.claude/toolkit.txt` becomes `.claude/atlas.txt`; `verify-ai.sh` and the `bootstrap-ai` skill take their new names, and the project's own files (its `.atlas/` content, `CLAUDE.md`, `AGENTS.md`) get the new paths in their text. The move is its own step, before the update's dry run, because the refresh can only be compared once the files sit under their new names. First the dry run of the move; it changes nothing:

```bash
bash "<tk>/atlas.sh" move --dry-run
```

Show the owner what it lists (the folder, each own file whose text would change, the `.gitignore` lines), then on their yes:

```bash
bash "<tk>/atlas.sh" move
```

It lists each file it renamed. Then go on with the update's dry run below as usual: the project is now an atlas.sh project. (`update --dry-run` on a project not yet moved prints the same move list and stops, changing nothing; `mode` and `resolve` refuse until the move is done.) A team project whose `.ai/` was committed shows `.ai/` deleted and `.atlas/` new in `git status` until the owner stages both (`git add -A .ai .atlas`), which records the move: tell them so. Your memory directory may name `.ai/` paths too: update them there yourself.

**Git on an atlas.sh project.** When `atlas.sh status` prints no `git` choice beside the mode (a project installed before 2.8.0, treated as read-only), ask once as `mode-and-packs.md` section 3 says, with read-only recommended, and pass the answer as `--git <choice>` to the update below. When the owner asks to change it, do the same.

**Packs on an atlas.sh project** (step 2 did not run). Atlas may have gained packs since the last update. Run `bash "<tk>/atlas.sh" packs` and judge each pack the project does not have by `mode-and-packs.md` section 2. If one fits, ask the section 2 question, with the installed packs plus the ones that fit as the recommended set. If none fits, say so in one line and do not ask. When the owner asks for a pack change in their own words, go straight to the dry run.

To add or remove packs, pass `--add "<packs>"` or `--remove "<packs>"`; the project core cannot be removed, and a pack another installed pack needs cannot either. First the dry run:

```bash
bash "<tk>/atlas.sh" update --dry-run [--add "..."] [--remove "..."] [--git <choice>]
```

Show the owner its summary: what is added, refreshed, kept with local changes, to merge, and removed. A `remove` line is a file of a dropped pack that nobody changed; a `left` line is one changed here, which stays for the owner to delete by hand. On their go-ahead, run the same command without `--dry-run`.

**Merges.** Each `merge` line has Atlas's version under `.atlas/docs/atlas-incoming/<path>`. Two or three: merge them yourself. More: one agent (sonnet) with the list. For an agent or a skill, keep the project's own additions (handle, persona, project-specific craft, extra steps) and take Atlas's structure (model, tools, what it reads, report, no-delegation); for a standard, keep the project's rules and take Atlas's wording for the rest. Delete each incoming copy once merged, then record the merged files as current:

```bash
bash "<tk>/atlas.sh" resolve <path> [<path>...]
```

Show the owner the merged diff of anything that changed meaning, not just form.

## Step 4 - Verify and report (you)

```bash
bash .claude/scripts/verify-atlas.sh "<memory-dir>"
```

Fix the failures, by hand or with a haiku agent and the failure lines; re-run until clean. Then go through the warnings with the owner:

- `.atlas/ is ignored through .gitignore`: solo mode now keeps it in `.git/info/exclude`, which `atlas.sh` has written. Offer to remove the `.atlas/` line from `.gitignore`; teammates who use it themselves may want it kept, so ask.
- `Atlas files are tracked by git`: the old layout committed `.claude/`. Atlas's files now stay out of the repository; hand the owner the `git rm --cached` command the warning prints, to run themselves if they agree. Their own agents and skills are not in it.
- A vocabulary or working-folder warning in a shared file (team mode): fix it in the project's own words.

Report to the owner, short: the path taken, what moved where (step 1), packs and mode, the update's counts, merges done, and what `git status` now shows for them to review and commit.

**Sharing the working folders (team mode).** When the owner picks "Team, working folders shared" or asks for it, run the update with `--working shared` (`--working private` goes back), dry run first. The files whose text depends on it come back as `update`; a project that already made the same change by hand gets no merge when its text matches Atlas's. `.gitignore` is rewritten to keep out only the private paths, and the owner commits the working folders themselves. Going back, the working folders already committed stay tracked until the owner untracks them, and `verify-atlas.sh` says so.

## Step 5 - Switch the mode (you, with the owner; only when asked)

```bash
bash "<tk>/atlas.sh" mode team
bash "<tk>/atlas.sh" mode solo
```

**Solo to team.** Before running it, tell the owner what changes: the shared part of `.atlas/` (standards, overview, indexes, history, `README.md`) becomes visible to git and will be committed by them; the working folders and `roadmap/roadmap.md` stay personal through lines added to `.gitignore`; Atlas's own files stay out. It prints every file that becomes trackable and the lines that look personal or name Atlas (the Manager, the Overseer, the breakroom, the dispatching manual, personal paths, addresses). **Pause for the owner:** go through that list with them and fix each line in the project's own words before their first commit. Then run `verify-atlas.sh`; in team mode a shared file pointing into a working folder fails, and a vocabulary warning is fixed, not left.

**Team to solo.** It puts `.atlas/` back into `.git/info/exclude`. Files already committed stay tracked until the owner runs `git rm -r --cached .atlas`, which it prints; that removes `.atlas/` from the repository for everyone at their next pull, so the owner decides it with the team. The `.gitignore` lines for the working folders can stay.

Either way, report what `git status` shows, for the owner to review and commit.
