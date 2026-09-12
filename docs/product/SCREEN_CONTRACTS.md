# Screen Contracts

Screen contracts are task-local reasoning tools. For meaningful feature/UI work, derive the affected screen contracts inside the Superpowers design/spec before implementation. Create permanent feature documentation only when complexity or long-term product value justifies it.

## When A Contract Is Required

Current Contextual Vocabulary contracts and applicable state matrix:
[Module 3 design](../superpowers/specs/2026-09-11-contextual-vocabulary-design.md).
The Learning shell slot is its production entry; results stay inside their
learning/game route. No new auth, placement, or pronunciation screen contract is
introduced by Module 3.

Create or derive a contract before implementing a new screen, substantially changing an existing screen, changing navigation, or adding a new user-facing state.

For very small UI changes, the contract may be short, but the user goal, entry/exit path, primary action, and applicable states must still be understood.

## Contract Template

```text
Screen:
Feature:
Evidence:
Purpose:
Entry points:
User goal:
Primary action:
Secondary actions:
Required data:
Optional data:
Navigation:
States considered:
Validation:
User feedback:
Accessibility:
Reusable components:
Unknown business decisions:
```

`Evidence` may include: `Known / Verified`, `Inferred From Current Implementation`, or `Unknown / Unresolved`.

## Applicable State Matrix

Use this as analysis, not a command to implement every state.

```text
State | Applies? | Existing support | UX decision
Loading
Success
Empty
Error
Retry
Offline
Disabled
Long text
Small screen
Large text scale
Keyboard visible
Slow network
Submission in progress
Submission success
Submission failure
Permission denied
```

Implement only states that make sense for the feature, current architecture, and data source. Do not invent caching, offline persistence, backend behavior, or business states to satisfy the matrix.

## Unknown Decision Rule

Unknown decisions block implementation only when they materially affect business behavior, navigation, permissions, required data/backend contracts, persistence semantics, irreversible actions, or the user's final outcome.

Minor UX decisions that do not change product semantics may be resolved proactively using `docs/product/UX_PRINCIPLES.md` and `DESIGN.md`.
