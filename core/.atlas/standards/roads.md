# Road Standards

How `.atlas/roads/` is written. A road is the path one action takes through the code, in order: what triggers it, each hop it makes, where its state lives, and where it is known to break. Its reader is debugging, and wants the order of the code in as few tokens as possible.

Read with `.atlas/standards/documenting.md` (layout, upkeep). Written to my writing rules (plain ASCII, no AI tells).

---

## 1. What a road is for

The three branches of the knowledge base answer three different questions, and a road never repeats the other two:

| Branch | Answers |
| --- | --- |
| `overview/` | what a domain is, and why it works that way |
| `indexes/` | where a concept lives |
| `roads/` | in what order the code runs for one action |

A road does not describe behavior (the overview does) and does not list files for their own sake (the index does). It is worth writing only when the order is not obvious from the code: an action that crosses domains, a process boundary, a queue, an event bus, or a framework that calls back.

---

## 2. The files

- **`roads/index.md`** - one line per road: the action, its file, and the domains it crosses. The entry point for any bug.
- **`roads/<action>.md`** - one road, named after the action in kebab-case as a user or caller would say it: `save-document.md`, `open-recent-file.md`, `sync-on-reconnect.md`.

Roads are keyed by action, not by domain, because the useful ones cross domains: the folder does not mirror `overview/` and `indexes/`. Past its budget, `index.md` groups its lines under the domain where each road starts, and those roads move to `roads/<domain>/`.

---

## 3. Road format

```
# Road: save a document

Trigger: Ctrl+S in the editor, or File > Save. Autosave joins at hop 2.
Walked: 2026-12-31, fix-old-file-open-crash

1. editor - `src/editor/Toolbar.tsx` : `onSave` - takes the active tab
2. state - `src/state/documents.ts` : `saveDocument` - clears dirty after the write returns
3. ipc - `src/lib/ipc.ts` : `invoke`
4. backend - `src-tauri/src/commands/save.rs` : `save_file` - writes a temp file, then renames
5. state - `src/state/recent.ts` : `touchRecent`

State: the documents store (front), the file on disk, the recent list.
Breaks: hop 4 on a read-only folder, whose error must reach hop 2; hop 5 running before hop 4 returns (fixed 2026-12-31).
```

- **`Trigger`** - what starts the action, in the user's or the caller's terms, and where other entry points join the road.
- **`Walked`** - the date the road was last checked against the code, and the delivery report that walked it, named, not linked.
- **One numbered line per hop:** the domain, then `` `path` : `symbol` ``, then a role only when the name does not say it. The symbol is the function, method, handler, or command the hop runs, spelled exactly as in the code. A branch of the road is a hop of its own with its condition as the role ("4b. only for a new file").
- **`State`** - where the action's data lives on the way: stores, files, tables, caches.
- **`Breaks`** - the places this road has failed or can fail, each with what it taught. It is what no other branch holds; keep every entry debugging found.
- No line numbers, no code excerpts, no prose paragraphs. A hop that needs a paragraph belongs in its domain's overview.

---

## 4. When a road is written

Roads are paved when walked, never in advance:

- **After a fix whose cause sat two or more hops from the symptom.** The fix report's `Road:` line names the road (`roadmap.md` section 2), and the fold-in writes or updates it from the trace the fix already paid for. This is the main source.
- **After a feature that crosses three or more domains:** the plan names the road for its main action, and the fold-in writes it once the build has landed.
- **When the owner asks** for one.

The bootstrap writes none. When an install folds in an existing doc with a flow or sequence section, that section becomes a road.

---

## 5. Reading roads

- **For a bug,** open `roads/index.md` before the indexes: a road that covers the action turns an exploration into a read of a few lines.
- The Manager names the road in a fix brief when one exists; the scout, the implementer, and QA read the road their brief names.
- A road that turns out wrong is fixed in the same pass as the bug that showed it, and its `Walked` line moves.

---

## 6. Keeping them true

- **Every hop is checked:** `verify-atlas.sh` fails when a hop's path is missing, or its symbol no longer appears in that file. A stale road sends a debug the wrong way, so it is fixed, not tolerated.
- **A hop's file or symbol renamed or moved:** update the road in the same pass (`documenting.md` section 6).
- **An action removed:** delete its road and its line in `index.md`.

---

## 7. Budgets

| File | Max characters | Past it |
| --- | --- | --- |
| `roads/index.md` | 4,000 | Group by starting domain and move those roads to `roads/<domain>/`. |
| `roads/<action>.md` | 2,000 | The road is two actions: split it where the second one starts. |
