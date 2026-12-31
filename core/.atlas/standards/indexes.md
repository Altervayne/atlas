# Index Standards

How `.atlas/indexes/` is written. An index locates; it does not describe (the overviews describe). Its reader wants a path, in as few tokens as possible.

Read with `.atlas/standards/documenting.md` (layout, domains, mirroring). Written to my writing rules (plain ASCII, no AI tells).

---

## 1. The files

- **`root-index.md`** - the entry point. Routes to every domain index, points to `shared.md`, and holds the entries for small areas that have not earned a domain folder yet.
- **`shared.md`** - cross-cutting code any domain may reuse: utilities, hooks, primitives, services, wrappers around libraries, config. Anyone about to write something general-purpose checks it first.
- **`<domain>/index.md`** - the file lookup for one domain. Routes to its sub-domain indexes when it has them.

---

## 2. Entry format

One line per concept:

```
- <concept> - `<path>` - <role, only when the name does not say it>
```

- Group entries under short headers by layer or sub-area (`State`, `UI`, `Services`, `Tests`), in the order a reader would explore them. The domain's entry point (the file to open first) comes first.
- Paths are repo-relative. A directory ends with `/`. Point to a directory when every file in it belongs to the concept; list files only where a reader needs to tell them apart.
- No prose, no behavior descriptions, no code excerpts, no line numbers (they rot on the next edit).

---

## 3. Root index format

```
# Root Index

<one line: what the app is; full picture in .atlas/overview/root-overview.md>

## Domains
| Domain | Index | Covers |
| --- | --- | --- |
| billing | `indexes/billing/index.md` | invoices, payments, tax rules |

## Roads
`roads/index.md` - the paths actions take through the code.

## Shared
`indexes/shared.md` - utilities, primitives, library wrappers.

## Small areas
### settings
- settings store - `src/state/settings.ts`
```

---

## 4. Budgets

| File | Max characters | Past it |
| --- | --- | --- |
| `root-index.md` | 4,000 | Promote the biggest small area to a domain folder. |
| `shared.md` | 12,000 | Split into `shared/<area>.md`, routed from `shared.md`. |
| `<domain>/index.md` | 12,000 | Split into sub-domain indexes, and mirror the split in `overview/`. |

A budget is a split trigger, not a target. Characters, not lines: they track what a file costs in context (about four characters per token), whatever its formatting.

---

## 5. Keeping it true

- Update the index in the same pass as any file move, rename, split, or deletion. An index that points to a missing file lies.
- When you touch an index, confirm every path you added or changed exists.
- A new domain folder here means a new one in `overview/` too, and a line in both root files.

---

## 6. Quick checklist

- [ ] One line per concept; paths, not descriptions; entry point first.
- [ ] Every path changed in this pass exists.
- [ ] Every file is within its budget.
- [ ] The root index routes to every domain index; `overview/` mirrors the folder structure.
