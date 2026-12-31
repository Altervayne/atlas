# Code Standards

A reference for how I write code and keep a codebase maintainable. These norms are non-negotiable and stack on
top of each other. Carry every one of them into every implementation prompt and every change. When two rules
pull in different directions, readability and maintainability win.

This document is written to my writing rules (plain ASCII, no meta, no AI tells - see `.claude/standards/comment-standards.md`),
so it doubles as a worked example of the target style.

---

## 1. First principle: the codebase reads like one author wrote it

Every file should look like it belongs next to the ones around it: same structure, same naming, same idioms,
same comment density. A contributor holding only the repository should never be able to tell where one session
ended and the next began. Match the surrounding code before inventing a new pattern.

Readability and maintainability come first. A clever line that the next reader has to decode loses to a plain
one they can skim.

---

## 2. No monoliths

The single most important structural rule.

- **One primary thing per file.** A component file exports one component (plus its small private helpers). A
  file never accumulates many unrelated components or a grab-bag of exports.
- **Never grow a god-component.** When a component gains responsibilities, decompose it: pull sub-components
  into their own well-named files, and extract logic into hooks and handler modules. Do this as it grows, not
  after it has sprawled.
- **Split by responsibility, not by line count alone.** Line count is a smell, not the rule. A file doing one
  clear job is fine at length; a short file doing three jobs is not.
- **Guard the result.** When a large file is decomposed, add a scoped lint guard (for example a `max-lines`
  rule) covering exactly the new files, so they cannot silently regrow. A file that legitimately exceeds the
  cap (a wiring hub, one irreducible concern) is explicitly exempted with a one-line reason, not left to drift.
- **Pay down existing monoliths incrementally,** one at a time, with zero behavior change per split.

If a file is hard to name because it does several things, that is the signal to split it.

---

## 3. Separation of concerns

Logic and presentation live apart, and each layer owns one job.

- **A non-UI logic layer** holds state, data access, domain models, engines, types, and utilities. It must not
  import UI components. This is where the app's behavior lives and where most tests point.
- **A UI layer** does rendering and interaction only. Non-trivial logic is lifted into a hook or a logic
  module, not inlined in the view.
- **Pure engines stay framework-free.** Anything that is really an algorithm (a calculation, a transform, a
  solver, a random pick) lives in the logic layer as a pure function with injected dependencies (for example a
  random source or a clock), so it is deterministic and unit-testable without a UI.
- **State owners, wiring, and rendering are distinct.** A component reads from state through a narrow selector
  and renders; it does not orchestrate persistence or cross-cutting side effects itself.
- **One choke point per concern.** When a value flows to several consumers, compute it once in one place and
  let both read it, rather than duplicating the computation.

---

## 4. Atomic design and domain separation of components

Components are organized on two axes at once: their level of composition, and their domain.

**By composition level** (atomic design):

- Primitives / atoms - low-level, app-agnostic building blocks (often vendored).
- Molecules - small reusable compositions of primitives.
- Organisms - feature-level assemblies.
- Cross-cutting layers - context providers, and any platform split (for example a separate set for mobile
  surfaces) kept apart from the main assemblies.

**By domain:** within a level, group by feature area, and nest as a feature grows. A rich feature that is
itself decomposed gets its own folder holding the parent plus its parts. A file's path should tell you both
what kind of thing it is and what feature it belongs to.

**Naming:** a file is named for the thing it is, not for when or why it was added.

---

## 5. Comments

See `.claude/standards/comment-standards.md`. It is the single source of truth and is non-negotiable: my voice, terse,
present-tense, ASCII only, no AI tells, no fourth-wall or process references, and never a restatement of the
code. Every implementation prompt carries it.

---

## 6. Design tokens for theming

Chrome colors use the app's theme tokens (design-token variables surfaced to the styling layer), so they stay
adaptive across themes and light/dark. Never hardcode a color in chrome. If a subsystem deliberately owns its
own palette, that is an intentional, documented exception, not a license to hardcode elsewhere.

---

## 7. State management

- **Subscribe narrowly.** A component reads the smallest slice of state it needs. Avoid selectors that build a
  fresh object or array every render (they defeat change detection and can destabilize renders) - return the
  minimal value, and pin fragile cases with a render-count test.
- **Draft flows for editors.** An edit surface follows a begin / patch / save / discard shape against a
  dedicated draft, and the draft is excluded from persistence.
- **Backfill on load.** When a persisted structure gains a field, normalize stored records on hydration (fill
  the missing field from a default). This is not optional the moment any real stored data exists (see
  section 8).
- **One undoable command per edit session.** Buffer input locally and commit once (on blur, on a structural
  change, on leaving edit), so undo is not flooded. Transient writes go through a non-undoable path, not the
  undo stack.

---

## 8. User-data safety is non-negotiable

- Any migration or destructive cleanup must verify faithfulness first, retain the old data, and gate removal
  behind an explicit, backed-up confirmation. Never delete what you cannot restore.
- Route imported and opened data through a single normalization boundary, so every entry point is validated
  and harmonized the same way. Never bypass it.
- **Brand-new field or type = model it required, no back-compat scaffolding** (there is no old data for a
  genuinely new record). **Mutating a structure that already has stored records = you MUST backfill on load**
  (normalize on read). These two rules are opposite sides of the same coin; get the distinction right.
- Verification never mutates real local records. Create throwaway data, test on it, and delete it.

---

## 9. Reuse over reinvention

Before building a system, look for the one that already exists. Extract shared cores and reuse them rather than
standing up a parallel system beside a proven one. A thin adapter over a shared core beats a second
implementation of the same idea.

---

## 10. Drag-and-drop on dynamic surfaces

On any surface whose drop targets can appear, move, or remount mid-drag, resolve targets against live geometry
rather than a cached collision snapshot. A snapshot taken at drag start goes stale the moment the target set
changes. Do not regress a working live-geometry resolver back to snapshot-based collision.

---

## 11. Testing

- Pure modules get unit tests that assert the invariant, not the implementation. Inject dependencies (a random
  source, a clock) so outcomes are deterministic.
- Test the seams that carry user data (import, normalization, persistence backfill) and the ones that have
  bitten before.
- Gesture and feel layers (drags, hover, pointer magnetism) often cannot be driven synthetically; unit-test
  the underlying math and confirm the feel live. Never claim a cursor-only layer is verified from a synthetic
  test.

---

## 12. Dependencies

New dependencies must be license-compatible with the project's own license; check per package before adding.
Prefer a small vendored solution to a heavy dependency when the surface is small. Every dependency is a
maintenance and supply-chain cost - add deliberately.

---

## 13. Bundle discipline

Keep the shipped bundle lean. Where a size constraint exists (for example an offline app that precaches its
assets under a per-file cap), the fix for growth is always code-splitting so chunks stay small, never a
monolith. Keep whatever size check the project has green.

---

## 14. Definition of done

A change is not done until:

- The typecheck passes (know your project's real typecheck command - it may differ from the obvious one).
- The tests pass.
- The linter stays clean (no new problems over the known baseline).
- If the change is observable in the running app, it is verified in the running app, not from the diff alone.

Commit and push only when asked. Work on a branch, never directly on the main branch.

---

## 15. Quick checklist

- [ ] Reads like the surrounding code; no new pattern where an existing one fits.
- [ ] One primary thing per file; nothing growing into a god-component; new splits guarded.
- [ ] Logic in the logic layer or a hook, rendering in the component; pure engines are framework-free and
      tested.
- [ ] Component placed by both composition level and domain, named for what it is.
- [ ] Chrome colors are theme tokens; no hardcoded chrome.
- [ ] Narrow state selectors; draft flows excluded from persistence; stored structures backfilled on load.
- [ ] User data is safe: normalization boundary intact, old data retained, verification on throwaway records.
- [ ] Reused an existing core instead of forking one.
- [ ] Typecheck, tests, and lint all green; observable changes verified live.
