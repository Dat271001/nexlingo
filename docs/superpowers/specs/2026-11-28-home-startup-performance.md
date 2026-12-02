# Startup, Home and shared presentation

The change is incremental: keep the existing router, account-scoped BLoCs,
learning contracts, and Android signing configuration. No server or database
migration is needed.

| Journey | Presentation and data contract |
| --- | --- |
| Native launch to session resolution | Keep the native launch frame while local configuration, dependency registration and preferences initialize. Release on success, failure or disposal. Do not hold the native splash for authentication or onboarding network requests. |
| Startup failure | Show the existing retry screen. Invalid configuration is not retryable. Do not expose error details or discard credentials on a transport failure. |
| First Home visit | Updated by the 2026-12-02 user request: mount Home directly without a bootstrap overlay or deadline. Home dispatches Today Plan first, starts the independent summaries, and publishes each section separately. Defer the optional unread-count read until the initial overview settles; leaving Home for another authenticated destination releases that read. Session restoration and authorization remain required; the restoration surface uses only the existing static launch logo, not a second branded loading screen. No additional API or persistent cache. |
| Background refresh | Preserve old values per section; publish a successful or failed section independently. Late responses must not update a disposed Home. |
| Learning activity to Home | Use the shared authoritative plan if replaced while away; refresh the summaries. If it was not replaced, request the plan. Manual refresh and visible resume retain their existing freshness rules. |
| Curriculum | Weeks start expanded. Collapsing is local presentation state keyed by course/week, not an activity completion event or a network operation. |
| Chat and navigation | Native route stack and established gestures remain in place. Reduced-motion scrolling jumps directly. Receiving Tutor updates must not pull a learner away from older messages. |

## Repeatable measurement

Run `flutter test test/features/home/presentation/home_overview_cubit_test.dart`.
The staggered-response test uses the Flutter test clock: plan, progress and
vocabulary finish at 40, 120 and 800 ms. The same probe was run before and
after changing the Home coordinator.

| Measurement | Before | After |
| --- | ---: | ---: |
| First authoritative plan published to Home state | 800 ms | 40 ms |
| Cold Home repository reads (plan / progress / vocabulary) | 1 / 1 / 1 | 1 / 1 / 1 |

This isolates waiting caused by the app from network duration. The baseline
already started all three reads concurrently; the 760 ms difference is in
publication, not backend speed. The separate activity-return test checks that
the new plan is not requested again, while both summaries are refreshed.
These are not mobile startup, raster time, FPS, memory, or live HTTP measurements.
Phone-based benchmarks were explicitly excluded. Platform-specific measurements
and a full per-screen icon/dependency review remain separate release checks.
