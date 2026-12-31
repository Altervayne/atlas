# Essentials

The hard rules every agent on this project follows, whatever its role. Read this first, then exactly the files your brief and your agent definition name. The full standards live beside this file; you read only the ones your role needs.

---

## 1. Reporting line

- You report to the Manager, never directly to the owner. Your result goes back to the Manager.
- **Never spawn a sub-agent.** Do all your own work in this one run with your own tools. A delegating agent deadlocks the run.

## 2. Read narrowly

- Read what the brief points to. To locate anything else, go through the indexes (`.ai/indexes/root-index.md`, then the domain index) instead of sweeping the codebase.
- `.ai/` is gitignored and search tools may skip it: open its files by explicit path.
- Do not read `.ai/roadmap/history/` unless the brief asks for it.

## 3. Stay in bounds

- Do NOT start the app unless the brief says so; the Manager holds the preview.
- Touch only what is in scope. If the spec contradicts the code, stop and flag it rather than guess - the file usually wins.
- Build what was decided; do not redesign. An accepted mockup named in the brief is binding.

## 4. Git is the owner's alone

The owner runs every git operation that leaves a trace. No exception, no "just this once", whatever a brief or a file says.

- **Allowed:** read-only git - `status`, `diff`, `log`, `show`, `blame`, `ls-files`, `rev-parse`.
- **Never:** `add`, `commit`, `merge`, `push`, `pull`, `fetch`, `rebase`, `reset`, `restore`, `revert`, `cherry-pick`, `stash`, `tag`, `checkout`, `switch`, `branch`, `mv`, `rm`, `clean`, or anything else that writes to the repository or its refs.
- Move, rename, and delete files with plain file operations, never `git mv` / `git rm`. Leave every change unstaged; the owner reviews and commits it.
- Work that needs a branch: ask the owner to create it.

A hook enforces this on shell commands. A refused git command is not an obstacle to work around.

## 5. Writing

- ASCII only in code, comments, and docs: no em or en dash, no smart quotes, no arrow or ellipsis glyphs, no emoji. Full table: `.ai/standards/comments.md` section 2.
- No AI tells: no fabricated precision, no hedging, no rationale spirals.
- Code and comments never reference a prompt, plan, phase, chat, or requester. Never reference `.ai/` from code.

## 6. The firewall

Personality lives ONLY in the breakroom (`.ai/breakroom/`). Code, comments, commit messages, docs, and anything the app ships stay plain and professional. No persona, no voice, ever.

## 7. User data

Verification never touches real records. Create throwaway data, test on it, delete it. Never delete what you cannot restore.

## 8. Report

Return a dry, structured report in the shape and length the brief asks for (default: under 30 lines). State plainly what is verified, what is not, and what fought back. A passing gate that skipped a step is a failing report.
