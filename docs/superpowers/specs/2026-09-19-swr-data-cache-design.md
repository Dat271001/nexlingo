# SWR Data Cache

## Approved Scope

The user's FAST PRODUCTION MODE brief authorizes account-scoped read caching,
persistence and stale display, on a clean branch from updated main. No new
business rules, auth bypass, notification product or Subscription integration.
No applicable installed Superpowers specialist; repository conventions apply.

## Design And Screen Contract

Keep existing repositories/Cubits, Result failures, Dio and navigation. Add a
bounded DI-owned core cache with centralized keys/policies, finite read streams
(cached snapshot followed by revalidation), single-flight GETs and generations.
A Vocabulary repository decorator retains the existing mapping/mutation layer.
Domain read-stream adapters fall back to existing one-shot repositories in tests.

Home/Progress/Learn retain data during refresh/failure; empty initial reads keep
existing loading/error UI. Pull refresh forces GET. Return/resume checks TTL.
Catalog query changes clear mismatched results, but refreshing the same query
retains rows until success; pagination keeps its footer and existing items.
Profile starts with verified SessionBloc identity and refreshes display fields;
cached display never authenticates a session or changes account setup authority.

Stats/summary/progress/history TTL 60s; profile 5m; vocabulary content 20m.
Stale snapshots have a bounded lifetime (1 day metrics/profile, 7 days content).
SharedPreferences stores only approved serialized snapshots, not tokens/media/
session state/results/entitlement. All vocabulary content is account-scoped
because topic and word responses include mastery/progress. L2 snapshots are
activated only after backend-authenticated account identity is established.
Logout/account change invalidates memory immediately and serializes storage
cleanup; old requests cannot emit or repopulate the new account's cache.

L2 is limited to stats, summary, topic detail and topic pages. Profile display,
word content, progress rows and game history are L1 only. Restart still uses the
existing authenticated restoration flow; persisted snapshots do not bypass it.
Home selects stats separately from its hero/mascot and navigation content.

Successful SRS/game writes invalidate stats, summary, progress, topic counters
and affected word detail/list entries; only games invalidate game history.
No optimistic XP, background mutations, timer polling or retry loop.

## Verification

Small regressions for stale/fresh/error, dedupe, generation/account changes,
persistence and mutation invalidation; existing focused feature/auth/router tests,
formatter/analyzer/diff-check. No full suite, APK, device or screenshot matrix.
User performs the requested final manual checklist. No long QA report or commit.
