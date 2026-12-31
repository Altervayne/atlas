# Audience Standards

Who the product is for, and what they need from it, written down so every role judges work against the same people. Read by the `audience` agent, the planner and QA when the brief names stories, the doc-keeper when a delivery carries stories, and anyone running the `user-stories` skill.

---

## 1. The files

| File | Part | Holds |
| --- | --- | --- |
| `.atlas/overview/audience.md` | Shared | The personas: who uses the product, what they came for, what makes them stay or leave. |
| `.atlas/overview/stories.md` | Shared | The stories of what exists, grouped by domain, each with its acceptance criteria. |
| The study's `## Stories` section | Working | The stories of planned work, until the delivery is folded in. |

`general.md` keeps its one paragraph on who uses the product and links `audience.md` for the detail; the personas live in one place only.

When `stories.md` outgrows its budget, split it per domain into `.atlas/overview/<domain>/stories.md` and leave `stories.md` as a list of links, one line per domain.

## 2. Personas

One section per persona, the primary one first. Name each by role (`Hiring manager`, `First-time buyer`), never by an invented first name.

- **Who.** One line: their role and how they arrive.
- **Came for.** The one thing they want from the product.
- **Context.** Device, time they will give it, what they already know, the language they read.
- **Earns trust.** What makes them believe the product: proof, not adjectives.
- **Makes them leave.** The first thing that loses them.
- **Reach.** Needs that change the design: reduced motion, keyboard only, a screen reader, a small screen, a slow network.

A line the owner has not confirmed and the code or data does not show ends with `(assumed)`. Assumptions are fine; unmarked guesses are not.

## 3. Stories

```
### SHOP-03 - Find an order without an account
As a first-time buyer, I want to look up my order with its number and my email, so that I can track it without signing up.
- [ ] Given an order number and its email, the order page opens with the status.
- [ ] A wrong pair shows one error that does not say which half was wrong.
Status: shipped
```

- **ID.** `<DOMAIN>-NN`: the domain's short name in capitals and a number. IDs are never reused, even after a story is dropped.
- **One capability per story,** in the persona's words, naming a persona from `audience.md`. No implementation detail: no component, table, or endpoint.
- **Acceptance criteria** are observable from outside the code: what a person sees or can do. Each one can be checked as met or not, by QA or by the owner's cursor.
- **Status:** `planned` (in a study), `shipped` (in `stories.md`), or `dropped` (kept in the study only, with the reason, until the study is deleted).
- **Priority,** for planned stories only: `must`, `should`, or `could`.

## 4. Lifecycle

1. **Draft.** The `user-stories` skill writes planned stories into the study, from the study and `audience.md`.
2. **Plan.** The planner maps each acceptance criterion to the phase that satisfies it; a criterion no phase satisfies is an open question.
3. **Verify.** The Manager lists the criteria of the phase in QA's brief; QA reports each one met, not met, or cursor-only.
4. **Fold in.** The delivered stories move to `stories.md` with status `shipped` and their criteria ticked; the delivery report names their IDs. A story that shipped in part keeps its unmet criteria unticked and gets a roadmap follow-up.

## 5. Writing

<!-- working: private -->
- The shared rules of `documenting.md` apply: plain words, no path into a working folder, no persona voice.
<!-- working: shared -->
- The shared rules of `documenting.md` apply: plain words, no path into a private folder, no persona voice.
<!-- working: end -->
- A persona or story describes people and outcomes, never the team's opinion of them.
- Copy quoted in a story or criterion follows the project's copy rules, in each of its languages.

## 6. Quick checklist

- [ ] Every persona has all six lines, the unconfirmed ones marked `(assumed)`.
- [ ] Every story names a persona from `audience.md` and one capability.
- [ ] Every criterion is observable and checkable; none names code.
- [ ] Shipped stories are in `stories.md`; planned ones are in a study; IDs are unique.
- [ ] `stories.md` is within its budget, or split per domain.
