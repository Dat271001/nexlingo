# Home Continuation Selection Fix

## Approved Scope

The user approved correcting Home continuation selection after sharing a Today
Plan with TODO assignments/pronunciation, a completed review and an IN_PROGRESS
IPA_PRONUNCIATION roadmap module. No API or completion rules change.

## Screen Contract

Home continuation selects a supported unfinished activity: first IN_PROGRESS,
then nextRecommendationId, then the first TODO in server order. Completed,
removed, unknown and isCompleted activities are not selected. A completed plan
does not resume stale activities. TODO uses Start; IN_PROGRESS uses Continue.
Existing destination resolution and return-refresh behavior stay in place.

IPA_PRONUNCIATION maps to the existing pronunciation entry like PRONUNCIATION.
The supplied module has no phoneme ID, so no specific phoneme is guessed.

If no playable activity exists, positive due count still opens SRS review.
Zero due count only shows review-empty when the plan has loaded and has no
remaining TODO/IN_PROGRESS activity. Unsupported remaining activities or an
unknown plan use the neutral Today Plan entry, never an all-done implication.
Existing first-load skeleton, retained-data refresh and failure feedback remain.

## Implementation / Verification

1. Update Home selection and CTA labels, preserving layout and cache ownership.
2. Extend the shared roadmap navigation mapping.
3. Add targeted priority, stale-status, unsupported, zero-review and IPA routing
   regression coverage; format and inspect the scoped diff.

Per user instructions, do not run tests, analyzer or builds. No rendered UI or
CI pass is claimed. No new assets, endpoints, learning rules or persistence.
