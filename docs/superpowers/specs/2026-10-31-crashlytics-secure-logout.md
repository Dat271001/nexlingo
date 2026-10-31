# Crash Reporting And Secure Logout

Approved scope: the user's 2026-10-31 implementation prompt. No new UI, consent
flow, routes, backend operations or learning behavior. No commit or deployment.

## Journey And States

- Logout still captures the ending session, invalidates local access and purges
  owned recovery/cache data even when revocation fails. Only transport changes:
  POST JSON refreshToken, no credential query or fallback, captured bearer.
- Startup shell mounts before fallible work; retry retains one global error
  handler set. Reporting failure cannot replace the fallback or block startup.
- Firebase remains owned by the existing Android push initialization. Reporting
  attaches asynchronously after that succeeds; unsupported platforms are no-op.
- Early diagnostics are sanitized and bounded in memory, never persisted by the
  app. Disabled policy drops them. No Firebase init solely for telemetry.
- Expected transport/auth/validation/cancellation failures are excluded. Unknown
  internal, storage and parsing failures are nonfatal; uncaught handlers mark
  unexpected failures fatal. Repeated diagnostics are bounded and deduplicated.

## Privacy Contract

The original default-off/manual-flag policy is superseded by the user's subsequent
environment configuration prompt. See
[environment configuration](2026-10-31-crashlytics-environments.md): development
OFF, staging automatic, production after reviewed release-source approval.
No applicable diagnostic consent preference was found; these are release gates,
not a substitute for approval or a user consent mechanism.

Native Android collection resets OFF before Firebase providers run, including
persisted overrides. Runtime may enable only after policy evaluation; reports
from a previously disabled session are deleted before enabling. iOS stays OFF
and unsupported pending real native setup/macOS verification.

Only fixed categories, enum origins/environment/platform and fixed reporting
boundary frames reach the sink. Original throw-site stacks are deliberately
discarded, limiting diagnosis. No raw exception messages, request/response bodies,
identities, content, personal paths, custom breadcrumbs or user identifiers.
Automatic native SDK diagnostics need separate device/privacy review.

## Implementation And Verification

1. Change Retrofit logout source/caller and regenerate; assert POST/body/URI and
   existing signout failure/account-isolation behavior.
2. Add compatible official SDK without upgrading existing dependencies; preserve
   flavor IDs/configs and Messaging. Add native default-off safeguards.
3. Add small sanitized reporter/sink and idempotent global handler owner. Connect
   existing startup, BLoC, error mapping and storage failure boundaries.
4. Fake-sink tests for filtering/privacy/policy/failure/retry/duplicate handling;
   formatter, analyzer, focused and full tests, native checks where available.
5. Update audit evidence. Firebase dashboard/device/privacy approval and iOS
   remain manual gates; do not label local integration end-to-end verified.
