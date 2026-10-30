# Backend Compatibility Update

## Approved Scope

The user's October 25 request approves the reviewed compatibility fixes against
`mobile_changes_2026-10-23.md` and `api-docs (5).json`. Backend responses are
authoritative. Preserve the existing branch, local work, UI and dependencies.

## Journeys And State Contracts

| Journey | Change | Recovery |
| --- | --- | --- |
| Change password -> stay signed in | Persist both rotated tokens, preserve identity | Reject stale account responses; do not replay password POST |
| Catalog / assignments / history | Zero-based response pages | Empty first page valid; pagination tested |
| Silent speaking input -> record again | SKIPPED is terminal, not a failed AI reply | Exclude skipped turns from the student turn limit; CANCELLED exits without report |
| Speaking retry | 8119 stops retries; 6001 is quota | Explain server rejection; retain exit/new-session flow |
| Assigned RLG -> submit -> link | Prefer earliest submitted attempt after assignment creation for the same exercise | Server validates content epoch and reuse; retain exact result and server message on rejection |
| Speaking / IPA assignment result | Submit only confirmed result; preserve backend rejection | Do not silently resume a pre-assignment speaking session |
| Notification -> destination | Parse typed target in inbox and push | Allowlisted existing assignment/course-filter destinations; unknown target opens inbox |

No unsupported password-reset UI, upload UI, class screen, new scoring or local
eligibility rule is introduced. `updatedAt` is not assumed to mean a content edit.
Assignment submission remains the final authority for first-attempt eligibility.
The `/current` endpoint may resolve an archived practice exercise, never silently
replace the assigned exercise/version.

## Verification

Update old one-based fixtures and add regression coverage for token rotation,
silent/cancelled speaking, retry exhaustion, assignment selection/errors, and
notification targets. Run codegen, formatter, analyzer and relevant/full tests.
Review rendered changed UI where practical. No commit/push/deployment.
