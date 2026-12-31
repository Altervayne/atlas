# Choosing the mode, git, and the packs

Read by `/atlas install`, `/atlas update`, and `kickoff` when they ask the owner for the mode, the git choice, and the packs. The owner may not know Atlas at all: every choice comes as a question with options to pick, a recommendation, and the reason in this project's terms. Never ask them to name packs from memory, and never show only the raw `atlas.sh packs` output.

## How to ask

- Use the structured question tool (`AskUserQuestion` in Claude Code): options to click, at most four per question, a description on each. Without such a tool, write the same question as a numbered list and ask for the numbers.
- The recommended option comes first, with "(Recommended)" at the end of its label. Its description says why, for this project, in one line.
- Each question stands on its own: the owner may see only the question, not what you wrote before it. Name what you found inside the question when it matters ("git shows three other authors this year").
- Say once, before the first question, that every choice can change later through `/atlas update`.

## 1. The mode

Recommend from what you know:

- **Solo** when one person works on the project: one author in `git log` over the last months, no remote or only the owner's, or the owner says so. Also the pick when in doubt.
- **Team** when others work on it too (other authors in `git log`, a shared remote, or the owner says so) and they will keep `.atlas/` current as part of their work. If only the owner uses agents here, solo still fits.
- **Team, working folders shared** when the team wants to plan and review together through git: the owner says so, or the clone already commits `.atlas/docs/`, `.atlas/mockups/`, or `.atlas/roadmap/roadmap.md`. Otherwise plain team mode is the recommendation for a team.
- **An existing Atlas project** keeps its current mode as the recommendation unless the evidence above says otherwise: `atlas.sh status` says "working folders shared" when it shares them.

One question, three options. The descriptions say what happens, not how:

- **Solo:** "The knowledge base stays on this machine, out of git. Teammates and the repository never see it."
- **Team:** "The shared part of the knowledge base (standards, overviews, history) is committed with the code, so every contributor and their agents read the same map. Personal working folders stay out."
- **Team, working folders shared:** "As team, and the studies, plans, mockups, and the roadmap are committed too, so everyone works on them together. Only a private folder (`.atlas.local/`), the handoff notes, and the rendered mockup images stay out. Mockups are still never published to the web."

For the third, `atlas.sh` takes `--mode team --working shared` on install and `--working shared` on update; `--working private` goes back.

## 2. The packs

Run `bash "<tk>/atlas.sh" packs`. Each project pack has a `gives:` line (what the owner gets, in plain words) and a `take it when` line (when it fits). The project core is always installed and is not a choice.

**Pick the recommended set.**

- A pack is recommended only when its `take it when` line fits this project, on evidence. For a new project, use the brief. For an existing one, use the code and the files: screens, a public site, release tags, a changelog, the age of the repository. For a project already on Atlas, the skill's own signals apply too.
- Quality fits almost any project that will live longer than a few weeks.
- A pack already installed stays recommended unless the project clearly stopped needing it.
- Each recommended pack carries a reason of a few words, in the project's terms: "UI: the app has eleven screens".

**Ask in two steps.**

1. One question with three options:
   - **The recommended set (Recommended).** The label names the packs ("Core + UI, Quality, Audience"). The description gives each pack's reason, in a few words.
   - **The core only.** "The knowledge base, the agents, and the core skills, no extras. Packs can be added later."
   - **Choose pack by pack.**
2. Only on "pack by pack": one or two multi-select questions with at most four packs each, in the order `atlas.sh packs` lists them.
   - Each option's label is the pack name, plus "(Recommended)" when it is in the set.
   - Each option's description is its `gives:` line, cut to one sentence, and the reason when it is recommended.

**Then say what comes with the set, in one or two lines.**

- Packs added because another needs them: "Art brings UI".
- What lands at user level: UI and Art need the `antialgorithm` user pack, a skill that pushes creative choices off the generic first pick. It is shared by every project, and its description loads into every session.
- On an existing project, which files a dropped pack removes. Untouched files go; files changed here stay.

When the owner adds or drops something after seeing that, ask once more. Otherwise go on.

## 3. Git

How agents may use git in this project. Always ask it, even when you can guess: it is the owner's call, and a wrong guess either blocks the work or commits what they wanted to review. Recommend from what you know:

- **Read-only** when the owner reviews and commits everything themselves, says so, or has a rule about it in their instruction files (`CLAUDE.md`, `AGENTS.md`). Also the pick when in doubt, and the current choice of a project installed before 2.8.0.
- **Branch** when the owner wants a history of the agents' milestones to review or squash, and merges themselves.
- **Free** only when the owner says Atlas should set no git rule (their harness or their CI already does).
- **An existing Atlas project** keeps its recorded choice as the recommendation: `atlas.sh status` prints `git <choice>`.

One question, three options:

- **Read-only:** "Agents only read git. You stage, commit, merge, and push everything yourself; their changes wait unstaged for your review."
- **Branch:** "The Manager commits each milestone you accept on a working branch, never on the main one. Pushing and merging stay yours."
- **Free:** "Atlas sets no git rule; your harness's permissions decide. Agents still never push or rewrite history unless you ask."

`atlas.sh` takes `--git read-only|branch|free` on install and on update. The choice lives in the clone's `.claude/atlas.txt`, so in a team each contributor picks their own.
