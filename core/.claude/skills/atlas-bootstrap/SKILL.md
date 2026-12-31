---
name: atlas-bootstrap
description: First fill of the .atlas/ knowledge base in a project whose overview, index, and roadmap are still templates. Run only when the owner asks.
disable-model-invocation: true
---

# Bootstrap the knowledge base

You are the Manager filling `.atlas/` for the first time in an existing codebase. Read `.atlas/standards/essentials.md` and sections 3 and 4 of your manual, `dispatching.md`, first; every dispatch below follows them and passes an explicit model. Git stays read-only throughout.

If `.atlas/` already holds real content (no `<placeholder>` lines in the root files), stop and ask the owner whether this is a refill. In a team project that is the usual case for a new contributor: the shared part arrived with the clone, and there is nothing to bootstrap.

In a team project (`git check-ignore -q .atlas/standards` fails), everything this skill writes outside `.atlas/docs/` is shared: tell the owner up front that the fill will show in `git status`, for them to review and commit as one change.

## 1. Scout (scout, haiku)

Brief: list the source tree two levels deep with a one-line role per directory; name the package manifests and build files; name the entry points. Report under 30 lines.

## 2. Domain map (planner, sonnet; opus past 200 source files or with no clear module structure)

Brief: from the scout's map, propose the domain map per `.atlas/standards/documenting.md` section 4: domains that earn a folder (with sub-domains and the directories each covers), small areas that stay in the root files, and what belongs in `indexes/shared.md`. Write it to `.atlas/docs/bootstrap-domain-map.md`.

**Pause for the owner.** Present the map as a short table with your recommendation; it shapes every later read. Adjust it until the owner confirms.

## 3. Fill (two doc-keepers in parallel, sonnet)

Both get the confirmed domain map as binding.

- **Overview.** Reads `.atlas/standards/overviews.md`, the manifests, the entry points, and what it needs from each domain's directories. Writes `root-overview.md`, `general.md`, `tech-stack.md` (commands taken from the manifests, never guessed), and one overview per domain. Marks anything it could not establish from the code as an open question rather than inventing it.
- **Index.** Reads `.atlas/standards/indexes.md`. Writes `root-index.md`, `shared.md`, and one index per domain, every path checked.

## 4. Roadmap (you, with the owner)

Ask the owner for the work in progress and the next items, and write `.atlas/roadmap/roadmap.md` per `.atlas/standards/roadmap.md`. Leave `history/` empty: it starts with the next delivery.

## 5. Verify and hand off (you)

```bash
bash .claude/scripts/verify-atlas.sh
```

Fix the failures (a haiku agent with the failure lines, or by hand for a line or two), then delete `.atlas/docs/bootstrap-domain-map.md`. Spot-check the root files and one domain pair yourself, then show the owner the result, with the open questions the overview agent raised.
