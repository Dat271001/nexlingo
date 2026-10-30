# Screen Contracts

Screen contracts are task-local reasoning tools. For meaningful feature/UI work, derive the affected screen contracts inside the Superpowers design/spec before implementation. Create permanent feature documentation only when complexity or long-term product value justifies it.

## When A Contract Is Required

Register email-OTP and Forgot Password OTP/reset contracts:
[Email OTP auth](../superpowers/specs/2026-10-28-auth-email-otp.md).
Requesting a code does not create an account or change a password. Registration
verify shows a success screen and requires explicit Login before authentication;
recovery verify only grants access to reset the password. Current refinement:
[Registration success and OTP cells](../superpowers/specs/2026-10-28-registration-success-otp-cells.md).

The adaptive Progress tab contract and state matrix are recorded in
[Learning Progress](../superpowers/specs/2026-10-19-learning-progress.md).
It preserves existing detail routes while replacing vocabulary-only overview
statistics with backend profile, history, skill changes and milestones.

Current Contextual Vocabulary contracts and applicable state matrix:
[Module 3 design](../superpowers/specs/2026-09-11-contextual-vocabulary-design.md).
The approved learning/review assessment update is recorded in the
[October 4 SRS audit](../superpowers/specs/2026-10-04-vocabulary-srs-audit.md).
Server-owned mini-game rounds and student vocabulary assignments supersede the
old local mini-game flow in the [October 17 contract](../superpowers/specs/2026-10-17-minigame-word-rounds.md).
The Practice hub is its production entry; results stay inside their
learning/game route. No new auth, placement, or pronunciation screen contract is
introduced by Module 3.

Create or derive a contract before implementing a new screen, substantially changing an existing screen, changing navigation, or adding a new user-facing state.

For very small UI changes, the contract may be short, but the user goal, entry/exit path, primary action, and applicable states must still be understood.

The Roadmap tab and consolidated Practice hub contract is recorded in
[Roadmap tab design](../superpowers/specs/2026-10-03-roadmap-tab-practice-hub.md).
It includes backend-only progression, safe unknown statuses and retained-data refresh.

## Contract Template

Operation/API failures follow the shared
[transient error banner contract](../superpowers/specs/2026-10-03-transient-error-banners.md).
Do not insert error panels into page content; preserve validation, domain status
and existing recovery actions.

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
