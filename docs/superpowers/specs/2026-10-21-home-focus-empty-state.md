# Persistent Home Continuation Card

## Approved Request

Keep the continuation section visible when no in-progress activity or due review
is available. Replace disappearance with an illustrated, truthful state.
Reuse the current card layout and existing flashcards/mastery artwork.

## State Contract

- Supported in-progress activity: existing resume title and destination.
- Positive due count: existing review count and review destination.
- Missing first-load dependencies: existing skeleton, no completed claim.
- Confirmed zero due count plus completed plan: completed-plan message and
  mastery illustration, Discover new words opens the existing word catalog.
- Zero due count without a completed plan: No words due for review, flashcards
  illustration, Discover new words opens the catalog. Do not claim all learning
  is done or that the user already studied.
- Unknown count or initial error: neutral plan discovery card; View plan opens
  the existing Today Plan route. Keep banner/retry behavior.

No API, cache, learning-rule or navigation changes. Existing coordinated Home
snapshots remain authoritative. The section title and quick links always remain.

## Verification

Update return-from-review, zero/unknown, completed and failed-load assertions;
retain cold-loading, in-progress and positive-due coverage. Generate localized
strings, format and check whitespace. Tests, analyzer, builds and rendered UI
execution remain unrun under the user's standing instruction.
