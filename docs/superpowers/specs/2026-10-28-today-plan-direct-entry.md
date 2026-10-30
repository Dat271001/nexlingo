# Today Plan Direct Assignment Entry

User reports a vocabulary loading page before other destinations. Confirmed
AssignmentEntryPage defaults its cold AppBar to VOCABULARY while resolving the
assignment identity. Today Plan currently knows course/assignment IDs only.

## Journey and States

Today Plan -> tap Start/Continue -> resolve current assignment through the
existing course assignments API on the originating page -> push its verified
practice route. Keep course/assignment/createdAt and submission context exactly
as the existing assignment Start action. Vocabulary retains its word-list route;
unknown/missing-ref and already-submitted RLG retain the existing assignment
screen, passed the resolved snapshot. Never bypass their existing guards.

- In-flight: fixed-size spinner on tapped CTA, all opens locked.
- Failure/missing assignment: stay on plan, shared error feedback, release lock;
  subsequent tap retries. Paginate verified course records, match both IDs.
- Disposal/account exit: mounted check drops late navigation.
- Back returns directly to Plan and refreshes shared recommendations once.
- Non-assignment plan targets keep their existing direct routes.
- Unknown cold assignment entries use Assignments title, never Vocabulary.

Extract the existing assignment practice-location mapping for both callers;
inject repository at the router boundary. No extra capability, contract,
completion, persistence or submission rule. Add delayed-response, duplicate,
Back, error and module/query regression tests; format/analyze, run affected
widget/router tests and inspect a pending/open capture where practical.
Repository design guidance applies; no applicable specialist skill or material
business unknown blocks this fix.

## Verification

- Formatter and scoped analyzer pass; diff whitespace is clean.
- 132 adaptive mapper/Today Plan/word-round page tests plus 6 relevant actual
  router tests pass. Module targets, assignment identity, createdAt, retained
  Back/refresh, delayed metadata, duplicate taps, failure and missing data covered.
- Paginated course lookup and the fixed-size in-button spinner pass targeted
  follow-up checks. Reviewed pending-button capture under
  `artifacts/ui-review/today-plan-direct-entry-2026-10-28`.
- No physical-device or remote CI/release build run was performed.
