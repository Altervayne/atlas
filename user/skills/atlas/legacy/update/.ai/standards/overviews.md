# Overview Standards

How `.ai/overview/` is written. An overview describes the app as it is today: what it does, how it is shaped, and what bites. It does not locate files (the indexes do) and it does not plan (the roadmap does).

Read with `.ai/standards/documenting.md` (layout, domains, mirroring). Written to my writing rules (plain ASCII, no AI tells).

---

## 1. The files

- **`root-overview.md`** - the entry point. The app in two sentences, then one line per domain routing to its overview, plus the small areas that have not earned a folder. Points to `general.md` and `tech-stack.md`.
- **`general.md`** - what the app is and who uses it, the core concepts and vocabulary, the architecture at a glance (layers, data flow, persistence), conventions that span domains, and cross-domain known quirks.
- **`tech-stack.md`** - languages, frameworks, and key libraries (versions only where they matter), the real commands (install, run, typecheck, test, lint, build), platform targets, and hard constraints such as size caps.
- **`<domain>/overview.md`** - one domain:
  - Purpose, in one or two sentences.
  - Features as they exist, in user-facing terms.
  - Key concepts and data model.
  - How it connects to other domains (link their overviews).
  - Invariants and rules that bite.
  - Known quirks.

---

## 2. Writing

- **Shipped reality only.** Describe what IS. Upcoming work lives in the roadmap; when a feature ships, its description lands here in the same pass.
- **Behavior, not files.** No file lists; the mirrored index has them. Naming a central concept is fine.
- **Link, do not repeat.** A fact owned by another domain's overview, or by `general.md`, is linked.
- **Lead with what a newcomer would get wrong.** Invariants and quirks earn their place; obvious behavior does not.

---

## 3. Root overview format

```
# Root Overview

<two sentences: what the app is, for whom>
More: `overview/general.md` (product, architecture), `overview/tech-stack.md` (stack, commands).

## Domains
| Domain | Overview | In one line |
| --- | --- | --- |
| billing | `overview/billing/overview.md` | Invoices, payments, and tax rules. |

## Small areas
### settings
<two or three sentences>
```

---

## 4. Budgets

| File | Max characters | Past it |
| --- | --- | --- |
| `root-overview.md` | 4,000 | Promote the biggest small area to a domain folder. |
| `general.md` | 12,000 | Move domain-specific material into the domain overviews. |
| `tech-stack.md` | 8,000 | Trim to what an agent needs to build and verify. |
| `<domain>/overview.md` | 12,000 | Split into sub-domain overviews, and mirror the split in `indexes/`. |

A budget is a split trigger, not a target. Characters, not lines: they track what a file costs in context (about four characters per token), whatever its formatting.

---

## 5. Quick checklist

- [ ] Describes the app as it is today, including this change; nothing planned.
- [ ] No file lists; links instead of repeated facts.
- [ ] Every file is within its budget.
- [ ] The root overview routes to every domain overview; `indexes/` mirrors the folder structure.
