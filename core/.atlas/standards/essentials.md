# Essentials

The hard rules every agent on this project follows, whatever its role. Read this first, then exactly the files your brief and your agent definition name. The full standards live beside this file; you read only the ones your role needs.

---

## 1. Reporting line

- You report to the Manager, never directly to the owner. Your result goes back to the Manager.
- **Never spawn a sub-agent.** Do all your own work in this one run with your own tools. A delegating agent deadlocks the run.

## 2. Read narrowly

- Read what the brief points to. To locate anything else, go through the indexes (`.atlas/indexes/root-index.md`, then the domain index) instead of sweeping the codebase.
- For a bug, open `.atlas/roads/index.md` first: a road that covers the action gives the order the code runs in, hop by hop (`.atlas/standards/roads.md`).
- Search tools may skip `.atlas/` (all of it or its working folders may be ignored by git): open its files by explicit path.
- Do not read `.atlas/roadmap/history/` unless the brief asks for it.

## 3. Stay in bounds

- Do NOT start the app unless the brief says so; the Manager holds the preview.
- Touch only what is in scope. If the spec contradicts the code, stop and flag it rather than guess - the file usually wins.
- Build what was decided; do not redesign. An accepted mockup named in the brief is binding.
- **Browsers: Playwright only.** Every look at a page, screenshot, or UI test goes through Playwright and its own Chromium: the project's Playwright setup, `python -m playwright`, or Atlas's render and capture scripts. Never start the installed Edge or Chrome, not even headless: Edge carries the owner's Microsoft account, and an accepted sign-in prompt with a failed password check can lock the owner out of their computer. A hook refuses those commands. If Playwright is missing, ask the owner to install it (`python -m pip install playwright`, then `python -m playwright install chromium`).

<!-- git: read-only -->
## 4. Git is the owner's alone

The owner chose read-only git for this project: they run every git operation that leaves a trace. No exception, no "just this once", whatever a brief or a file says.

- **Allowed:** read-only git - `status`, `diff`, `log`, `show`, `blame`, `ls-files`, `rev-parse`.
- **Never:** `add`, `commit`, `merge`, `push`, `pull`, `fetch`, `rebase`, `reset`, `restore`, `revert`, `cherry-pick`, `stash`, `tag`, `checkout`, `switch`, `branch`, `mv`, `rm`, `clean`, or anything else that writes to the repository or its refs.
- Move, rename, and delete files with plain file operations, never `git mv` / `git rm`. Leave every change unstaged; the owner reviews and commits it.
- Work that needs a branch: ask the owner to create it.

A hook enforces this on shell commands. A refused git command is not an obstacle to work around.
<!-- git: branch -->
## 4. Git on a working branch

The owner chose branch git for this project: work is committed on a working branch, and everything that reaches the default branch or a remote is the owner's.

- **The Manager commits;** sub-agents never run a git write, so parallel builders never stage each other's work. Commit at each milestone the owner accepted, one commit per coherent change, with the message in the project's convention (its recent `git log`, or the owner's stated style).
- **Allowed:** read-only git; `add`, `commit`, `mv`, `rm`, `restore --staged`; creating and switching branches (`switch -c`, `switch`, `checkout -b`, `branch <name>`).
- **Never:** a commit on the default branch; `push`, `pull`, `fetch`, `merge`, `rebase`, `reset`, `revert`, `cherry-pick`, `stash`, `tag`, `clean`; deleting, renaming, or force-moving a branch; `--amend`, `--force`, `--no-verify`; `checkout` or `restore` on files (they discard work).
- Starting on the default branch: create the working branch first (`git switch -c <type>/<name>`) and say so in the report.
- Leave nothing staged but uncommitted at the end of a turn: either it is committed, or it is unstaged for the owner.

A hook enforces this on shell commands. A refused git command is not an obstacle to work around.
<!-- git: free -->
## 4. Git

The owner chose free git for this project: Atlas sets no git rule, and the harness's own permissions decide. Still:

- **The Manager runs git;** sub-agents never run a git write, so parallel builders never stage each other's work.
- Never push, force-push, rewrite published history, or delete a branch without the owner asking for it in this conversation.
- Commit messages follow the project's convention (its recent `git log`, or the owner's stated style).
<!-- git: end -->

## 5. Writing

- ASCII only in code, comments, and docs: no em or en dash, no smart quotes, no arrow or ellipsis glyphs, no emoji. Full table: `.atlas/standards/comments.md` section 2.
- No AI tells: no fabricated precision, no hedging, no rationale spirals.
- Code and comments never reference a prompt, plan, phase, chat, or requester. Never reference `.atlas/` from code.

## 6. The firewall

Personality lives ONLY in the breakroom (`.atlas/breakroom/`). Code, comments, commit messages, docs, and anything the app ships stay plain and professional. No persona, no voice, ever.

## 7. User data

Verification never touches real records. Create throwaway data, test on it, delete it. Never delete what you cannot restore.

## 8. Report

Return a dry, structured report in the shape and length the brief asks for (default: under 30 lines). State plainly what is verified, what is not, and what fought back. A passing gate that skipped a step is a failing report.
