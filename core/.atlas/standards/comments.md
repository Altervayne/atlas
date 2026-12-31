# Comment Standards

A reference for writing code comments in this project. These rules are non-negotiable and stack on top of each other. Every comment written follows them, in code and in mockups alike. When in doubt, write less.

The document below is itself written to these rules (plain ASCII, no meta, no AI tells), so it doubles as a worked example of the target style.

---

## 1. Voice and intent

- **Write in the project's voice, as if its owners wrote the comment themselves.** Never refer to the author in the third person.
- **Terse, present-tense, factual.** State what is true, not a story about it.
- **Explain only the non-obvious intent** - the "why" the code itself cannot show. If the code already says it plainly, say nothing.
- **A comment must stand on its own to an external contributor who has ONLY the code** - no chat, no study, no plan, no memory of how it was built.
- **Delete any comment that just restates the code.**

---

## 2. Character set: ASCII / AZERTY only

Only characters on a standard AZERTY keyboard are allowed, anywhere in code or comments.

**Forbidden characters (with the replacement to use):**

| Forbidden | Use instead |
| --- | --- |
| em dash, en dash | a hyphen `-`, a colon, or restructure the sentence |
| arrow glyph | `->` |
| ellipsis glyph | `...` |
| greater/less-or-equal glyphs | `>=` / `<=` |
| multiplication glyph | `x` |
| middle dot, bullet glyph | `-` or restructure |
| curly / smart quotes | straight `'` and `"` |
| any other non-AZERTY symbol | an ASCII equivalent |

- **Emojis are forbidden** in all code and comments. The ONLY place an emoji is allowed is in my own release notes, which is a deliberate choice - never anywhere else, and never added on my behalf.

**Allowed:** AZERTY-legal accented letters and symbols (for example `e-acute`, `a-grave`, `c-cedilla`, the degree sign `°`, the squared sign `²`) and standard ASCII punctuation.

---

## 3. Forbidden content

### 3a. No AI tells

- No fabricated precision (`~250ms`, `about 3x faster`) unless it is a genuinely known or measured value.
- No hedging: drop "this should probably", "likely", "I think", "for some reason".
- No rationale spirals: do not narrate the reasoning behind a decision at length.
- No stacked parentheticals: do not nest asides inside asides.
- No em-dash-heavy, essay-like phrasing. Keep sentences short and plain.

### 3b. No fourth-wall, process, or meta references

A comment describes the code, never the process that produced it. Never reference:

- **A requester or author:** no "the owner asked", "as requested", "per your request", "owner decision".
- **A prompt, chat, or AI author.**
- **A plan or spec:** no "spec section 4", "per the study", "per paragraph 3 of the study".
- **A phase or step label:** no "phase 2", "polish-15", "N3", "slice 1", "C-4".
- **A moment in the build's history:** no "for now", "temporary until we...", unless it is a real code-level TODO carrying concrete, verifiable content.

If a future reader with only the repository cannot verify it or does not need it, it is noise. Cut it.

---

## 4. Comment types and format

### 4a. Import section comments (a kind of separation comment)

Group imports under a labeled divider in the `// -- Label --` form, one blank line between groups:

```ts
// -- Framework Imports --
import { useState } from 'react';

// -- State Imports --
import { useStore } from '@/state/store';

// -- Type Imports --
import type { User } from '@/types/user';
```

Common labels: `Framework Imports`, `Library Imports` (or `Other Library Imports`), `Component Imports`, `Icon Imports`, `Hook Imports` (or `Custom Hooks`), `State Imports`, `Utils Imports`, `Type Imports`, plus domain-specific ones when they clarify.

### 4b. File header comment

A block comment at the top of a file that states what the file IS and the one or two non-obvious design decisions behind it. No history, no process.

```ts
/*
 * The auth session guard: wraps the app tree, reads the token once on mount, and redirects to sign-in when
 * it is missing or expired. Refresh is handled here so no downstream component has to think about it.
 */
```

### 4c. Function / type doc comment

A `/** ... */` above a function, hook, component, or interface. One line when it fits; a short block when a parameter or invariant needs calling out. Describe behavior and the non-obvious contract, not the signature.

```ts
/** Persists the current record onto its row. Best-effort; a missing row is a no-op. */
export function save(record: Record): void { /* ... */ }
```

### 4d. Inline intent comment

A `//` on its own line above the code it explains, or at end of line when short. Explains why, not what.

```ts
// Clamp to zero: the header row reports -1, and the math below assumes a real index.
const row = Math.max(0, rawRow);
```

### 4e. Section separation comments

Inside a longer file, the same `// -- Label --` divider can separate logical sections (for example `// ---- Buffer sync ----`). Use sparingly, and only where the split genuinely aids reading.

---

## 5. Good vs bad

**Bad:**

```ts
// Per phase 2 of the study, the owner asked us to add a 250ms debounce here -- this should
// probably help with performance.
```

**Good:**

```ts
// Debounce the save so a burst of keystrokes writes once.
```

**Bad:**

```ts
// -> returns the value (as requested)
```

**Good:**

```ts
// Returns null when the record is gone (a deleted row).
```

---

## 6. Quick checklist

- [ ] Reads in the project's voice, as if its owners wrote it (no third-person author, no requester).
- [ ] Terse, present-tense; explains non-obvious intent only.
- [ ] ASCII / AZERTY characters only. No em dash, no emoji, no non-AZERTY glyph.
- [ ] No prompt / spec / study / phase / process references.
- [ ] No fabricated precision, hedging, rationale spirals, or stacked parentheticals.
- [ ] Makes sense to someone holding only the code.
- [ ] Not merely restating the code.
