<a id="top"></a>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/atlas-lockup-dark.svg">
    <img src="branding/atlas-lockup.svg" alt="Atlas" width="360">
  </picture>
</p>

<p align="center"><b>A map, house rules, and a team for your coding agents.</b></p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-ff5a14?style=flat-square"></a>
  <a href="VERSION"><img alt="Version 3.0.2" src="https://img.shields.io/badge/version-3.0.2-14161b?style=flat-square"></a>
  <a href="https://claude.com/claude-code"><img alt="Works with Claude Code" src="https://img.shields.io/badge/works%20with-Claude%20Code-d97757?style=flat-square"></a>
  <img alt="Codex, OpenCode, Antigravity: planned for 3.1" src="https://img.shields.io/badge/Codex%20%C2%B7%20OpenCode%20%C2%B7%20Antigravity-planned%20for%203.1-6e7681?style=flat-square">
</p>
<p align="center">
  <img alt="bash 4+" src="https://img.shields.io/badge/bash-4%2B-4eaa25?style=flat-square&logo=gnubash&logoColor=white">
  <img alt="Python 3" src="https://img.shields.io/badge/python-3-3776ab?style=flat-square&logo=python&logoColor=white">
  <img alt="Playwright Chromium" src="https://img.shields.io/badge/browser%20checks-Playwright%20Chromium-2ead33?style=flat-square">
  <img alt="Platforms: Windows, Linux" src="https://img.shields.io/badge/platforms-Windows%20%7C%20Linux-14161b?style=flat-square">
  <img alt="No build step" src="https://img.shields.io/badge/build-none%20needed-14161b?style=flat-square">
</p>
<p align="center">
  <a href="https://github.com/Altervayne/atlas/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/Altervayne/atlas?style=flat-square&color=14161b"></a>
  <a href="https://github.com/Altervayne/atlas/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/Altervayne/atlas?style=flat-square&color=ff5a14"></a>
  <a href="https://github.com/Altervayne/atlas/issues"><img alt="Open issues" src="https://img.shields.io/github/issues/Altervayne/atlas?style=flat-square&color=14161b"></a>
</p>

<p align="center">
  <a href="#what-you-need">Requirements</a> &middot;
  <a href="#set-up-a-machine">Set up</a> &middot;
  <a href="#put-a-project-on-atlas">Use it</a> &middot;
  <a href="#how-it-works">How it works</a> &middot;
  <a href="#packs">Packs</a> &middot;
  <a href="#questions">Questions</a> &middot;
  <a href="#license">License</a>
</p>

---

Atlas gives coding agents a map of the project they work in, the house rules, and a team to work with. It installs a knowledge base, `.atlas/`, split so each agent loads only what it needs: overviews of what each part is, indexes of where things live, and roads that trace an action through the code. A Manager hands each job to a small team of agents with pinned models: a scout, a planner, an implementer, QA, a doc-keeper, and the roles the packs add. Skills cover the recurring jobs: mockups, a brand and a logo, art, release notes, a marketing film, folding a finished feature back into the map.

Atlas runs on [Claude Code](https://claude.com/claude-code) today. Codex, OpenCode, and Antigravity are planned for 3.1. It is plain Markdown, bash, and Python: nothing to build, and no service to run.

<p align="center"><img src="branding/readme/demo.svg" alt="A terminal replaying a first install: atlas.sh user, then install with the ui and release packs, status, the .atlas folder, and verify passing" width="880"></p>

## What you need

- **bash 4 or later and GNU coreutils** on the PATH: Git Bash on Windows, the system shell on Linux. macOS ships bash 3.2 and BSD tools: install bash and coreutils with Homebrew first (macOS is untested).
- **Python 3**, for the picture, logo, and art tools.
- **Playwright with its own Chromium**, for every render and browser check: `python -m pip install playwright`, then `python -m playwright install chromium`.
- **git**, for team mode and the git rule.

> [!NOTE]
> Atlas never starts your installed Edge or Chrome, and a hook refuses any command that would. Playwright's own Chromium has no account signed in, so no sign-in prompt can ever reach yours.

## Set up a machine

Clone or copy this folder anywhere. The folder is all of Atlas: moved to another machine, it installs from there.

1. `bash atlas.sh user` copies the user core into `~/.claude/` and records it in `~/.claude/atlas.txt`, with where this folder lives. The user core is `/atlas`, the Manager, the handoff skill, and the hooks.
2. Merge the `hooks` block of `user/settings-snippet.json` into `~/.claude/settings.json`. Atlas never edits that file; it only says which hooks are not registered yet. The hooks:
   - refuse an agent dispatch without a model;
   - hold git to each project's choice;
   - refuse a command that starts the installed Edge or Chrome;
   - load a handoff after `/clear`.
3. Fill in `~/.claude/skills/manager/preferences.md` with how you like to work. Later runs never overwrite it.

Run `bash atlas.sh user` again after pulling a new version, or after moving the folder. A file you changed in `~/.claude/` is kept. When Atlas's version moved too, the new one waits in `~/.claude/atlas-incoming/` for you to merge, then `atlas.sh user --resolve <path>` records it.

## Put a project on Atlas

In the project, on a branch of its own, start a session and run the command that fits. Each pauses at the decisions and leaves every change unstaged for you to review and commit.

> [!IMPORTANT]
> Each also asks how agents may use git in this project from then on, and a hook holds them to it:
> - **read-only** (the default): you run every git write;
> - **branch:** agents may commit on a working branch, never on the default one, and never push or merge;
> - **free:** no rule from Atlas.

- **An existing project: `/atlas install`.** It asks for the mode and the packs, installs them, and inventories every source of project knowledge: the README and docs, `CLAUDE.md`, `AGENTS.md`, Cursor or Copilot rules, and agent memory. Rules go to the standards, facts to the overview, and open work to the roadmap. Tracked docs stay where they are and are linked.
- **A clone of a team project whose `.atlas/` is committed: `/atlas install`.** It joins it, adding only your packs and your private folders.
- **A new project with no code yet: `/atlas kickoff`.** Pitch the idea. It interviews you to a brief, then settles the stack, the design language, and the name with you, one locked decision at a time. Then it installs Atlas with the packs the answers call for, and leaves a roadmap that starts at the project skeleton.
- **A project with little to carry over:** `bash <atlas>/atlas.sh install --mode solo --packs "ui release"`, then `/atlas-bootstrap` to fill `.atlas/` from the code.

> [!TIP]
> From then on, start each session with `/manager`. When a session grows heavy, `/handoff` writes down what only it knows, and the next window picks up from there after `/clear`.

## How it works

Atlas lives in one folder. `atlas.sh` copies the user core into your agent folder once per machine, and the project core and your packs into each project. Every file is recorded with two checksums, so an update refreshes what nobody touched and never overwrites what you changed.

```mermaid
flowchart LR
  A["Atlas folder<br/>atlas.sh, core, packs, user"] -->|"atlas.sh user"| U["~/.claude/<br/>/atlas, Manager, hooks"]
  A -->|"/atlas install<br/>atlas.sh update"| P["Your project"]
  P --- K[".atlas/<br/>the map: overviews, indexes, roads,<br/>standards, roadmap"]
  P --- C[".claude/<br/>agents, skills, atlas.txt"]
```

In a session, you talk to the Manager. It reads only the part of the map a job needs, writes a packet for each agent with a pinned model, checks what comes back, and folds every accepted change into the map.

```mermaid
flowchart LR
  O(["You"]) <--> M["Manager<br/>/manager"]
  M -->|"where is it?"| S["scout"]
  M -->|"how to build it?"| PL["planner"]
  M -->|"build the phase"| I["implementer"]
  M -->|"prove it"| Q["qa"]
  M -->|"fold it in"| D["doc-keeper"]
  S & PL & I & Q & D -.->|"read"| K[(".atlas/")]
  D -->|"write"| K
```

## Where things live

| Home | Holds | Shared with |
| --- | --- | --- |
| `~/.claude/` | `/atlas`, the Manager (`/manager`, its master prompt, its manual `dispatching.md`, your `preferences.md`), `handoff`, the hooks, the user packs | Nobody: it serves every project on the machine |
| The project's `.claude/` | The project core and the packs you picked: agents, skills, `verify-atlas.sh`, and `atlas.txt`, the record of what was installed | Nobody: each path is excluded in `.git/info/exclude`, so the project's own agents and skills stay visible to git |
| The project's `.atlas/` | The knowledge base: a shared part (`README.md`, `standards/`, `overview/`, `indexes/`, `roads/`, `roadmap/history/`) and working folders (`docs/`, `mockups/`, `breakroom/`, `roadmap/roadmap.md`) | Depends on the mode |

### Modes

- **Solo** (the default). All of `.atlas/` is excluded in `.git/info/exclude`. Nothing reaches the repository.
- **Team.** The shared part of `.atlas/` is committed with the code, so every contributor and every agent reads the same map. The working folders stay personal through lines in the committed `.gitignore`.
- **Team, working folders shared** (`--working shared`). The studies, plans, mockups, and roadmap are committed too. Only the private paths stay out: `.atlas.local/`, `breakroom/`, the handoff files, and regenerated renders.

The mode is not stored anywhere: git says which one a clone is in. In team mode, `verify-atlas.sh` keeps the shared part reading as plain project docs: it fails on a link into a working folder, and warns on Atlas's own vocabulary outside the standards.

## Packs

The project core goes into every project. You pick the rest per project, and `bash atlas.sh packs` lists them with what each needs.

<table>
  <tr>
    <td align="center" width="33%"><img src="core/icon.svg" width="72" alt=""><br><b>core</b><br><sub>the map, the standards, the five agents</sub></td>
    <td align="center" width="33%"><img src="packs/ui/icon.svg" width="72" alt=""><br><b>ui</b><br><sub>mockups, a canvas of ideas, picture tools</sub></td>
    <td align="center" width="33%"><img src="packs/art/icon.svg" width="72" alt=""><br><b>art</b><br><sub>icons, illustrations, scenes, game assets</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="packs/brand/icon.svg" width="72" alt=""><br><b>brand</b><br><sub>identity, voice, and a logo with its kit</sub></td>
    <td align="center"><img src="packs/audience/icon.svg" width="72" alt=""><br><b>audience</b><br><sub>personas, user stories, a visitor's eye</sub></td>
    <td align="center"><img src="packs/panel/icon.svg" width="72" alt=""><br><b>panel</b><br><sub>the agents debate a question in character</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="packs/quality/icon.svg" width="72" alt=""><br><b>quality</b><br><sub>housekeeping runs</sub></td>
    <td align="center"><img src="packs/marketing/icon.svg" width="72" alt=""><br><b>marketing</b><br><sub>captures, animated frames, launch films</sub></td>
    <td align="center"><img src="packs/release/icon.svg" width="72" alt=""><br><b>release</b><br><sub>versions, gates, and release notes</sub></td>
  </tr>
</table>

<details>
<summary><b>What each pack gives</b></summary>

| Pack | Gives |
| --- | --- |
| `ui` | Mockups with a scene, state, and theme switcher; a canvas of rough ideas to star and regroup; the design standard; the `ui` reviewer; shared picture tools (SVG audit, size ladder, comparisons, exact exports, palette check) |
| `art` | `/art` for icon sets, illustrations, backdrops and shader scenes, and game assets, in rendered rounds; recipes, the art standard and register, frame-time, sprite atlas, and pixel tools; the `artist` agent |
| `brand` | `/brand`, which settles the identity, the voice, and `brand.md`; the `logo` skill, which studies the category in a 1,432-mark library, tests marks at every size, checks them for lookalikes, and exports the kit |
| `audience` | The `audience` agent, personas, and user stories |
| `panel` | Breakroom panels: the agents argue a question in character, and an audit mode |
| `quality` | Housekeeping runs |
| `marketing` | Store and site captures, shot lists, code-drawn animated frames, and Cinetic Studio for launch films |
| `release` | `/release`, release notes, and the versioning standard |

</details>

User packs go into `~/.claude/` once per machine, and a project install adds the ones its packs need:
- `antialgorithm` moves creative choices off the safe pick, for `ui` and `art`;
- `logo-library` holds the reference marks, for `brand`.

> [!WARNING]
> The 1,432 logos in `logo-library` are trademarks of their owners. They are there for study, and so the `logo` skill can check that a new mark doesn't look like one of them. Never copy, trace, or reuse them: see `user-packs/logo-library/logo-library/TRADEMARKS.md`.

## Keep a project current

- **`/atlas update`** refreshes the project core and packs, adds or removes packs, and changes the mode or the git choice. A file nobody changed is refreshed. A file you changed is kept while Atlas's version stands still. When both moved, Atlas's version lands in `.atlas/docs/atlas-incoming/` for a merge, and `atlas.sh resolve <path>` records it.
- **From an older layout.** A project on Atlas 2.x (`.ai/`, `.claude/toolkit.txt`) moves with `/atlas update` or `bash <atlas>/atlas.sh move`. Its folders and manifest are renamed, and its own files get the new paths. One on the first layout (`.claude/META-PROMPT.md`) moves with `/atlas migrate`.
- **`bash <atlas>/atlas.sh status`** shows the version, mode, packs, and what an update would do.
- **`bash .claude/scripts/verify-atlas.sh`** checks a project's `.atlas/` at any time: links, budgets, roads, the git choice, and stale paths.

Every command takes `--tsv` for tab-separated records with stable codes, so another tool can read data rather than prose. One such tool is Agent Atlas, Atlas's desktop companion. `bash atlas.sh` with no command prints the full help, records and codes included.

## In this folder

```
atlas.sh       the engine: user, packs, install, update, resolve, mode, move, status
VERSION        the Atlas version, recorded in every install
icon.svg       Atlas's icon
user/          copied to ~/.claude/: /atlas, the manager and handoff skills, the hooks, settings-snippet.json
core/          every project: the .atlas/ skeleton and core standards, the core agents and skills, verify-atlas.sh
packs/         picked per project, each described by its pack.txt
user-packs/    picked per machine, copied to ~/.claude/
branding/      Atlas's marks, lockups, and icon kit; readme/ holds this page's demo and the social card
```

## Questions

<details>
<summary><b>Does Atlas send anything anywhere?</b></summary>

No. It's Markdown, bash, and Python on your machine. It runs no service and phones no one home. The only network use is whatever your agents already do, plus Playwright's browser when a skill opens a page you asked for.
</details>

<details>
<summary><b>I edited a file Atlas installed. Will an update overwrite it?</b></summary>

Never. Every file is recorded with two checksums: as installed, and Atlas's. An update refreshes a file nobody touched, keeps yours while Atlas's version stands still, and when both moved, leaves Atlas's version in an incoming folder for you to merge.
</details>

<details>
<summary><b>Can my team share the map?</b></summary>

Yes: team mode commits the shared part of `.atlas/` with the code, so every contributor and every agent reads the same map. Each person's working folders stay out of the repository unless the team chooses to share them too.
</details>

<details>
<summary><b>Will agents commit or push behind my back?</b></summary>

Only if you let them. Each project picks read-only, branch, or free, and the `git-policy` hook enforces the choice on every shell command. Under read-only, no agent stages, commits, or pushes. Under branch, agents commit on a working branch, never on the default one, and never push or merge.
</details>

<details>
<summary><b>Does it work with Codex, OpenCode, or Antigravity?</b></summary>

Not yet: 3.1 adds them. The knowledge base, the standards, and the procedures are already plain text. What changes per harness is how agents, hooks, skills, and models are declared.
</details>

<details>
<summary><b>Do I need every pack?</b></summary>

No. The core is enough to start. `bash atlas.sh packs` says what each pack gives and when to take it, and `/atlas update` adds or removes packs at any time.
</details>

## License

MIT, see `LICENSE`. Atlas includes two MIT-licensed skills by others, antialgorithm and Cinetic Studio, and a library of real-world logos for the `logo` skill to study. The library's classifications are MIT-licensed by logo-design-skill, which gathered it. The logos themselves are trademarks of their owners, covered by no license here, and kept for study only. `NOTICE.md` has the details.

## Star history

<a href="https://star-history.com/#Altervayne/atlas&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=Altervayne/atlas&type=Date&theme=dark">
    <img alt="Star history of Altervayne/atlas" src="https://api.star-history.com/svg?repos=Altervayne/atlas&type=Date">
  </picture>
</a>

<p align="right"><a href="#top">Back to top</a></p>
