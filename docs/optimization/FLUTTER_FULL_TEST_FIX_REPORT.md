# Flutter Full Test Fix Report

Date: 2026-11-19

## Status

- Follow-up CI failure: OTP retry-time assertion repaired; **307 authentication
  tests and three 16-test OTP reruns passed**. See the follow-up section below.
  The 3308-test result recorded here predates this test-only follow-up; the
  complete suite was not rerun for this additional assertion repair.
- FIXED: All 23 failures reproduced by the baseline, verified by focused and
  related regression runs.
- VERIFIED: 360 related regression tests, 11 rendered-review tests, changed-file
  formatting and scoped static analysis.
- VERIFIED: Final full suite **3308 passed / 0 failed / 0 skipped**, exit 0.
  JSON reporter confirms `success: true`, zero error events; 384612ms total
  reporter time (expanded test timer: 06:21).
- NEEDS_CI_VERIFICATION: The actual GitHub Actions Ubuntu run, including its
  Linux Rive preparation, generated-file check, full analysis and Android smoke
  build. No remote run was started and no build was performed locally.
- BLOCKED: No local implementation blocker. Complete logs for the originally
  reported 24 CI failures were not available; do not equate local verification
  with a successful remote pipeline.

## Baseline And Safety

The supplied CI excerpt reported **3284 passed / 24 failed**. One complete local
expanded run reproduced **3285 passed / 23 failed**, exit 1, with the same 3308
test total. The missing CI-specific failure cannot be identified from the
excerpt. The complete local inventory below is evidence, not an assumption that
all CI failures shared one cause.

Baseline output: `artifacts/flutter-full-test-baseline-2026-11-19.log`.

Work stayed on `feat/progress-premium-wow-redesign`, starting from clean HEAD
`806fbfe8144d9b3eefefed42c27550f23b99a164`. No branch operation, reset, stash,
clean, commit, push, merge, dependency/SDK upgrade, deployment or app build was
performed. No tests were deleted or skipped. No business rule, API contract,
permission, learning outcome or CI check was changed.

## Every Reproduced Failure

All entries below are FIXED and covered by the successful related regression
run. Numbering identifies 23 individual baseline failures.

### Router: `test/app/router/app_router_test.dart`

1. `classroom notification material=false opens directly and Back returns to inbox`
2. `classroom notification material=true opens directly and Back returns to inbox`
3. `final assessment entry preserves Home and Roadmap Back destinations`
4. `rendered five tabs 320.0/1.0/en`
5. `rendered five tabs 320.0/1.0/vi`
6. `rendered five tabs 320.0/1.6/en`
7. `rendered five tabs 320.0/1.6/vi`
8. `rendered five tabs 360.0/1.0/en`
9. `rendered five tabs 360.0/1.0/vi`
10. `rendered five tabs 390.0/1.0/en`
11. `rendered five tabs 390.0/1.0/vi`
12. `rendered five tabs 430.0/1.0/en`
13. `rendered five tabs 430.0/1.0/vi`
14. `rendered five tabs 1024.0/1.0/en`
15. `rendered five tabs 1024.0/1.0/vi`
16. `roadmap retry -> settings -> explicit COMPLETE -> COMPLETED, no guessed Home`

### Chat: `test/features/chat/chat_widget_test.dart`

17. `chat fits text and composer 320.0/1.6/vi/false`
18. `chat fits text and composer 320.0/2.0/en/true`

### History: `test/features/roadmap/presentation/roadmap_history_test.dart`

19. `history list and read-only details 320.0/1.6/vi`
20. `history list and read-only details 320.0/2.0/en`

### Roadmap: `test/features/roadmap/presentation/roadmap_page_test.dart`

21. `fixed summary and stage sheet at 2x text Size(720.0, 360.0)`
22. `fixed summary and stage sheet at 2x text Size(320.0, 568.0)`
23. `path and stage details responsive 320.0/2.0/en`

## Root Causes And Repairs

| Group | Evidence and root cause | Repair | Code type |
| --- | --- | --- | --- |
| 1-2 | `ProviderNotFoundException<ChatInboxCubit>` in the course connection boundary. The shared router harness omitted the ChatScope that production already owns. | Mount the real ChatScope around the harness with existing fake repository/realtime implementations; dispose owned realtime transport. Preserve notification destination and Back assertions. | Test infrastructure |
| 3 | Empty default roadmap fixture has no final summit; the assertion also expected the obsolete inline Start action. | Supply a populated, completed backend-shaped roadmap. Exercise summit -> root bottom sheet -> Start -> assessment -> Back. Assert no implicit session start, sheet dismissal and correct source restoration. | Fixture and current-flow assertions |
| 4-15 | A structural `.first` lookup assumed every tab had ListView/SliverPadding trailing padding. Empty roadmap uses SliverFillRemaining; populated roadmap uses an indexed sliver and a trailing spacer. | Use a populated roadmap. Test the actual final milestone's hit testing and bottom clearance above floating navigation rather than the incidental padding widget. Preserve all five tab target, SafeArea, rail/full-screen and Back checks. | Fixture and behavioral assertions |
| 7, additionally exposed after fixing the fixture | At 320px/1.6x Vietnamese, the pinned header left too little space above floating navigation; the summit was outside the hit-testable viewport at the scroll end. | Compact existing title tokens and horizontal gutters on short large-text screens; retain data and scaling. Keep the actual hit-testing/clearance assertion, with geometry diagnostics on failure. | Production responsive layout |
| 16 | Settings fixture omitted server-owned `dailyGoalOptions`, so the requested 30-minute chip correctly did not exist. | Provide explicit options in this scenario only; retain the exact retry/status/save/complete request counts and no-guessed-Home assertions. | Fixture |
| 17-18 | A long incoming message was offscreen/unbuilt in reversed lazy history at large text, so the avatar finder matched zero. | Reveal the incoming message before asserting avatar/name; restore the newest-message position before composer/send/read checks. Preserve empty-send, duplicate-send and delivery assertions. | Deterministic interaction |
| 19-20 | The test tapped before visibility/layout settled, and the expanded module count could be lazy/offscreen. | Settle ensureVisible, assert the target can be hit, expand, then reveal the module count. Keep read-only, count and no-action assertions. | Deterministic interaction |
| 21-22 | Real pinned-header regression: only 32/0px of journey viewport, plus a 12px overflow on the small portrait case. | Use existing compact typography/spacing; omit only decorative mountain artwork when large text needs its width. Retain goal, both levels, percentage, progress bar and counts. Do not suppress text scaling or reduce the existing >80px viewport requirement. | Production responsive layout plus assertions for decoration fallback |
| 23 | The center of a very tall stage row lay beyond the screen even though its marker was visible. | Reveal and tap the visible stage marker, asserting hit-testability before opening details. | Stable action target |

These are not routing business-logic changes: production GoRouter, notification
target resolution and final assessment session rules are unchanged. Real audio,
microphone and network services were not introduced into any tests.

Pronunciation/IPA history, practice and report tests passed the complete baseline;
there was no failure evidence justifying edits there. They remain included in
the final whole-suite verification, alongside the other learning features.

## Modified Files

Production:

- `lib/features/roadmap/presentation/roadmap_page.dart`
- `lib/features/roadmap/presentation/widgets/roadmap_summary.dart`

Tests:

- `test/app/router/app_router_test.dart`
- `test/features/chat/chat_widget_test.dart`
- `test/features/roadmap/presentation/roadmap_history_test.dart`
- `test/features/roadmap/presentation/roadmap_page_test.dart`

Documentation:

- `docs/superpowers/specs/2026-11-19-full-test-reliability.md`
- `docs/optimization/FLUTTER_FULL_TEST_FIX_REPORT.md`

## Verification

All commands used the FVM-installed SDK at
`C:\Users\HP\fvm\versions\3.44.2\bin`, not an upgraded/global SDK.

| Check | Result | Evidence |
| --- | --- | --- |
| Complete baseline, `flutter test --no-pub --reporter expanded` | 3285 passed, 23 failed; exit 1 | `artifacts/flutter-full-test-baseline-2026-11-19.log` |
| Focused roadmap/history/chat iteration | 57 passed; exit 0 | `artifacts/flutter-full-test-focused-features-fixed-2026-11-19.log` |
| Entire router, roadmap, final assessment, chat and onboarding settings regression | 360 passed, zero failed; exit 0 | `artifacts/flutter-full-test-related-regression-2026-11-19.log` |
| Rendered review with existing capture helper and real fonts | 11 passed, zero failed; exit 0 | `artifacts/flutter-full-test-rendered-review-2026-11-19.log` |
| Format all six changed Dart files; `dart format --output=none --set-exit-if-changed` | Six checked, zero changed; exit 0 | Same Dart formatter/version as CI |
| `dart analyze` with the six changed file paths | No issues found; exit 0 | Initial import-order notices repaired and scoped analyzer rerun |
| `git diff --check` | Exit 0 | No whitespace errors; only Git's Windows LF/CRLF advisories |
| Final complete suite | 3308 passed, zero failed/skipped; exit 0 | `artifacts/flutter-full-test-final-2026-11-19.log` and `artifacts/flutter-full-test-final-2026-11-19.json.log` |

The intermediate router run found the additional compact-header clearance
problem; it was not accepted as partial success. The final 360-test regression
includes that entire router file after the layout repair.

Final command:

```text
flutter test --no-pub --reporter expanded --file-reporter json:artifacts/flutter-full-test-final-2026-11-19.jsonl
```

After successful completion, the JSON reporter file was renamed to
`artifacts/flutter-full-test-final-2026-11-19.json.log` without modifying its
contents, keeping generated evidence under the existing `*.log` ignore rule.
Its final event reports success, and all 3308 visible test results succeeded
with no skips. The final run covers all learning features, IPA/pronunciation,
teacher chat, courses, enrollment requests, router and shared widgets.

### Rendered Evidence

Images are local generated artifacts under
`artifacts/ui-review/full-test-fix-2026-11-19/`, not new app assets. Inspected:

- `320-1.6-vi-tab1-scrolled.png`: pinned summary, visible/tappable final medal,
  floating navigation and gesture clearance.
- `roadmap-reference-390.0-1.0-vi.png`: normal mountain artwork, server values,
  progress/count labels and winding journey remain intact.
- `roadmap-fixed-small-720.0-360.0.png` and
  `roadmap-fixed-small-320.0-568.0.png`: 2x stage-sheet title/progress and
  independently scrollable module content.
- `chat-detail-320.0-1.6-vi-false.png`: incoming avatar/name, readable long
  messages and composer remain visible.
- `history-details-320.0-2.0-en.png`: read-only expanded history and module count
  remain readable in dark mode.
- `roadmap-reference-320.0-2.0-en.png` and
  `1024-1.0-en-tab1-scrolled.png`: large-text dark summary and tablet-width
  floating-navigation clearance.

Review scope is these rendered widget-test states, not a claim of device/manual
verification of every screen.

## SDK And CI Audit

- `.fvmrc`: Flutter 3.44.2; local `flutter --version`: Flutter 3.44.2 / Dart
  3.12.2. `pubspec.yaml` requires Dart `^3.12.2`.
- `.github/workflows/ci.yml` installs the version from `.fvmrc` on stable,
  resolves dependencies, runs code generation/generated-file verification,
  formatting, analysis, Linux Rive runtime setup, the expanded test suite and
  an Android profile smoke build.
- Local final test command matches the CI test command, adding only a JSON
  file reporter. `--no-pub` uses the existing resolved dependencies; lockfile,
  package manifest and workflow were not edited.
- Linux Rive preparation is already explicit in CI. No evidence justified
  changing its workflow, SDK, native setup or exit handling.
- Test logs stay in Actions logs by existing policy. Local diagnostic logs and
  captures under `artifacts/` match existing ignore rules; no CI artifact-upload
  or ignore-configuration change.
- NEEDS_CI_VERIFICATION: Local host is Windows. The one-failure difference from
  the supplied CI excerpt and any platform-only issue require the next actual
  Ubuntu run; no remote CI success is claimed.

## Follow-Up: OTP Rate Limit On CI

The next user-provided CI excerpt identified:

`test/features/authentication/data/email_otp_contract_test.dart: email rate limit 1016 honors JSON retryAfterSeconds`

The excerpt did not include the assertion stack. Local baseline of this file
passed 16/16, but inspection exposed a timing-dependent assertion: it compared
a microsecond-resolution `DateTime.now()` sample with a `retryAt` constructed
from integer milliseconds, then truncated the difference to whole seconds.
For example, a start time ending in `.123456` and a same-millisecond response
produce a deadline ending in `.123000`; the difference is 89.999544 seconds,
whose `inSeconds` is 89, not the expected 90. The old upper bound also assumed
that local request processing took no more than about one second.

FIXED: Both 1015 and 1016 cases now compare integer millisecond timestamps.
The expected deadline must be between request-start + exactly 90 seconds and
request-end + exactly 90 seconds. This uses the actual request interval rather
than adding arbitrary slack, sleeping or changing the backend delay. The tests
also explicitly assert failure, a non-null deadline, the original error code,
one request and zero token writes. No production code or CI configuration was
changed.

VERIFIED with Flutter 3.44.2 / Dart 3.12.2:

- Entire `test/features/authentication` directory, randomized seed `20261119`:
  **307 passed**, exit 0.
- OTP contract file with seeds `17`, `1016`, `4242`: **16 passed per run**,
  all three exit 0.
- Scoped analyzer: no issues. Changed-file format check and `git diff --check`:
  exit 0.
- Logs: `artifacts/email-otp-authentication-regression-2026-11-19.log` and
  `artifacts/email-otp-contract-seed-{17,1016,4242}-2026-11-19.log`.

NEEDS_CI_VERIFICATION: Rerun the actual Ubuntu workflow to confirm the reported
failure no longer occurs there. No remote CI success is claimed, and no new
whole-suite result is claimed for this follow-up.
