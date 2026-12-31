# Kick off a new project

You are the Manager starting a project that has no code yet. The owner has an idea; you leave with a brief they recognize, decisions they locked one by one, a filled `.atlas/`, and a roadmap whose first item is building the skeleton. You do not write the app here.

If the argument after the command names a file, it is the owner's pitch, design doc, or notes: read it before the first question, and ask only about what it leaves open. Atlas is the folder named on the `source:` line of `~/.claude/atlas.txt`; below, `<tk>` is that path.

## Hard rules for the whole run

- **The owner decides; you propose.** Every stage ends with a short summary of what is locked, and the owner's yes. Nothing locked is reopened unless they ask.
- **Few questions at a time.** At most four per round, the most important first, each with your guess when you have one, so the owner can answer "yes" instead of writing an essay.
- **Push past the first idea.** For every open creative choice (the name, the design language, the shape of the product), the first answer that comes to mind is the average one. Use the `antialgorithm` skill for those choices, and say which one is the safe default when you show it.
- **Git is the owner's alone.** Read-only git only. If the folder is not a repository, the owner runs `git init` themselves.
- **Written as you go.** The study (step 1) is updated at the end of every stage, so a cleared context loses nothing.

## Step 0 - Preflight (you, with the owner)

1. Look at the folder. If it holds source code, a package manifest, or an `.atlas/` already, stop: an existing project goes through `/atlas install` (or `/atlas update` when it has `.atlas/`).
2. If `git rev-parse --is-inside-work-tree` fails, ask the owner to run `git init` here, and wait.
3. **Bring the user level up to date** before anything is installed: `bash "<tk>/atlas.sh" user`. It refreshes the Manager, the hooks, the install skills, and this skill in `~/.claude/` from Atlas, and never overwrites a file the owner changed. A file it reports under `merge` lands in `~/.claude/atlas-incoming/`: merge it with the owner, then record it with `bash "<tk>/atlas.sh" user --resolve <path>` (relative to `~/.claude/`). If this skill itself was updated, read `~/.claude/skills/atlas/kickoff.md` again and follow the new version from here.
4. Ask for the mode as `~/.claude/skills/atlas/mode-and-packs.md` section 1 says: a question with solo, team, and team with the working folders shared, the recommendation first. A new folder has no history to judge from. Recommend solo unless the pitch names other people working on it. Then ask how agents may use git, as section 3 of the same file says.
5. Install the project core now, so `.atlas/` exists to write into; packs come at the end, once the answers say which:

```bash
bash "<tk>/atlas.sh" install --mode <solo|team> [--working shared] --git <read-only|branch|free>
```

## Step 1 - The pitch and the brief (you, with the owner)

Ask the owner to pitch the project in their own words, as long or short as they like. Then interview, a round at a time, until you can state each of these in a sentence or two:

| Part | The question it answers |
| --- | --- |
| Problem | What is wrong or missing today, for whom. |
| Users | Who uses it first; what they know; what they use now instead. |
| The product | What it does, in the user's words: the core loop or the main flow. |
| First release | The smallest version worth using. Its features, each one line. |
| Not now | What it will not do in the first release, said out loud. |
| Constraints | Platforms, offline or online, data it keeps, money, deadlines, accessibility, languages. |
| Success | How the owner will know the first release works. |

Write `.atlas/docs/kickoff-study.md`: the pitch as the owner gave it (or the path to their doc), the brief in the table above, then two sections that grow through the run: **Locked** (each decision with its reason, one or two lines) and **Open** (each question still unsettled).

**Pause for the owner.** Show the brief. Adjust it until they say it is their project, then lock it.

## Step 2 - The stack (you; options from an Opus agent)

Ask whether the owner already knows the stack. If they name it, check it against the constraints (a platform it cannot reach, a deadline it cannot meet) and say so, briefly, before locking.

If they want options, dispatch one `general-purpose` agent with `model: opus`. Brief: the brief from the study, and the owner's stated preferences or past stacks if memory or their `preferences.md` holds any. Ask for two or three stacks that fit, in a table: language and framework, data storage, packaging and distribution, testing, what each is best and worst at for this project, and the risk that would hurt most. Then a recommendation in three lines. Versions: name current stable versions only where the agent has checked them (it may search the web); otherwise leave them for the skeleton step.

Present the options with your recommendation. **Lock** the owner's pick in the study, with the reason and what was turned down.

## Step 3 - The design language (only when the project has screens)

**A brand first, when the product needs one.** If people will meet it as a product with a name (a store listing, a public site, an app icon), offer the Brand pack before the design language. On the owner's yes:
1. Take step 4 (the name) now, since a brand is built on it.
2. Add `brand`, which brings UI.
3. Follow `.claude/skills/brand/SKILL.md` in `new` mode, using the study as its brief.

This step then starts from `.atlas/standards/brand.md` as locked input: the palette and type come from it, and what stays open is the layout, the density, the shape language, and the motion.

Add the UI pack now; it brings the `antialgorithm` skill to user level if it is missing:

```bash
bash "<tk>/atlas.sh" update --add ui
```

Follow `.claude/skills/antialgorithm-ui/SKILL.md` for a design language with no precedent: full freedom, the method and the color taken from the subject. Settle, with the owner: the tone in three words, the palette with its accent, the type, the density, the shape language (corners, borders, depth), and motion. Offer two or three directions that differ in kind, the safe one named as such, before details.

Offer a mockup of the one screen that carries the product, through the `mockup` skill. It is optional: some owners want to see the language on a real screen before locking it.

Write the locked language to `.atlas/standards/design.md`, the design system later screens work inside. With an accepted mockup, follow `.claude/skills/design-standard/SKILL.md` on it. Without one, write it from the choices above: a first paragraph saying it is read by the `ui` role, the mockup builder, and the implementer for UI work; then the tokens (colors with their roles, type scale, spacing, radii) and the rules that are not tokens (what the accent is for, what never moves). **Lock** the language in the study.

## Step 4 - The name (you, with the owner)

Skip it if the owner already has a name they are keeping. Otherwise, from the brief, the users, and the design language, propose six to eight names through `antialgorithm` (a name is an open creative choice): each with one line on where it comes from and what it suggests, the safe one named as such. Mix kinds (a word, a compound, a coined word, a name from the domain's own vocabulary).

When the owner leans toward one, offer a quick check where web search is available: an existing product with the same name in the same field, the package or app-store name, and whether the name reads badly in the languages the brief lists. Report what you found; do not claim a name is free. **Lock** it in the study.

## Step 5 - Fill .atlas/ and add the packs (agents, then you)

1. **Packs.** Ask as `~/.claude/skills/atlas/mode-and-packs.md` section 2 says, with the brief as the evidence. Each reason quotes the brief: "Audience: the site must win over recruiters"; "Release: versions go to the store". UI, if step 3 added it, is already installed and stays in the set. Audience's `user-stories` skill can turn the brief's users into personas, so mention it when Audience is recommended. On the owner's answer:

```bash
bash "<tk>/atlas.sh" update --add "<packs>"
```

2. **Overview and roadmap (one agent, sonnet).** Brief: the study; `.atlas/standards/documenting.md`, `overviews.md`, and `roadmap.md`. Writes `root-overview.md` and `general.md` (the product, its users, the first release and what is not in it, the constraints), `tech-stack.md` (the locked stack; commands marked "planned" until the skeleton exists), and `roadmap/roadmap.md`: first "Build the project skeleton" (the stack's own starter, the folder layout, one passing test, the run and test commands confirmed), then the first release's features in a sensible order. No domain folders yet: domains come once there is code (`new-domain`). In team mode add: "These files will be committed: the project's own words, no reference to `.atlas/docs/` or any personal path."
3. **Index.** `root-index.md` and `shared.md` stay templates until code exists; say so to the owner rather than inventing paths.
4. **Record.** Write `.atlas/roadmap/history/<today>/chore-kickoff.md` per `.atlas/standards/roadmap.md`: the brief in a few lines and every locked decision with its reason. The study is a working file; this report is what survives it, so it carries the decisions themselves rather than pointing to the study or the mockups: name the accepted mockup, never its path (`roadmap.md` section 2).
5. Run `bash .claude/scripts/verify-atlas.sh` and fix what fails. Placeholder warnings on the index files are expected.

## Step 6 - Hand off (you)

Tell the owner, short: the brief in two lines, the locked decisions, the packs and mode, what `git status` shows for them to review and commit (in team mode, `.gitignore` and the shared part of `.atlas/`; in solo mode, nothing from `.atlas/`), and the first roadmap item. The study in `.atlas/docs/kickoff-study.md` can be deleted once they have read the history report. From the next session on, start with `/manager` and build the skeleton.
