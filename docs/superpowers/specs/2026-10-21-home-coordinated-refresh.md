# Coordinated Home Refresh

User requests simultaneous Home data reveal, smooth login/restored-session entry
and repeat visits, without running build/tests/analyzer. Existing Home issues
parallel vocabulary/progress reads but independently renders them and Today Plan.

## Contract

Keep authentication, token validity and account-setup gates unchanged. Home is
mounted only after the existing authorized route; start its three reads together.
Home owns one presentation snapshot for Today Plan, rhythm and review focus.
Do not show a section's newly returned values before the batch settles. On a cold
entry a complete usable set of existing snapshots may be published together,
then replaced together after revalidation; otherwise keep existing skeletons.
On warm visits retain the previous snapshot, including failure-retained data,
while all reads run. Publish successes and failed-section fallbacks together so
one failed endpoint does not hide all available data. No new persistent cache,
offline entitlement, local metric calculation or backend transaction is invented.

Return/resume/pull/retry share one in-flight refresh. Plan reads join the existing
account-scoped TodayPlanCubit; no duplicate child-initiated load on Home. Preserve
personalization's no-refresh return, scroll state, navigation and account teardown.
Decorative seasonal artwork and notification/session controls remain independent.

## Implementation Plan

1. Add a Home-only snapshot coordinator around existing read owners, including
   parallel start, finite SWR completion, first usable snapshot and disposal guards.
2. Pass committed state into Home cards; retain standalone/live card behavior.
3. Update focused tests for out-of-order completion, retained warm data, failed
   sections, shared requests, cache-first readiness and late results after close.
4. Format and inspect diff only; no build/analyzer/test or measured-speed claim.

## Implemented

Added HomeOverviewCubit and snapshot inputs for existing cards. Home starts the
shared plan read alongside both summary reads in initState, not on a later card
build. Source cubits keep repository cache behavior; Home only commits their
collected view state. Existing token/auth routing and account-keyed teardown were
inspected and left intact. Source exceptions settle as section failures, and
late account/disposal results cannot publish into a closed Home coordinator.

Focused tests added for cold/warm out-of-order results, cached-first revalidation,
single-flight requests, failures/retry, and disposal without closing shared plan.
Home widget assertions now verify simultaneous cold/warm values; retry assertions
reflect a coordinated refresh. Formatting and diff inspection only; no executed
tests, analyzer/build, rendered verification or measured latency comparison.
