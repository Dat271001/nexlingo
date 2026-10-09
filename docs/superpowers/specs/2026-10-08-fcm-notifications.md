# FCM and Backend Notifications

## Approved Scope and Evidence

The user's implementation brief approves P0 inbox, badge, read actions and Android
FCM integration. Six endpoints verified in D:/api-docs (3).json; the user confirmed
this is the intended contract file. type/refUrl have no navigation schema.
Only exact existing local routes are accepted. Assignment/external URLs are not.
No applicable installed Superpowers/UI specialist skill; follow repo design rules.

Existing staged work, including Firebase configuration, is preserved. The new
feature branch starts at the current working branch because changing to main-dev
would risk unrelated staged work. No reset, stash, commit, merge or push.

## Journey and State Contract

Login entry -> request Android notification permission after the first frame,
without blocking the form. Intro/Register do not request it; leaving Login before
Firebase initialization cancels that deferred prompt. Authenticated/restored
sessions retain permission synchronization and bind FCM only to that account.
Home bell -> inbox -> mark read -> supported destination
-> normal Back. Cold taps wait until authentication/setup and router are ready.
Firebase failures never block login or opening backend history.

| State | Presentation / handling |
| --- | --- |
| Initial load | Shared skeleton, normal Back |
| Loaded | Backend items, authoritative unread count, load more |
| Empty | Localized empty state; pull refresh |
| Read/read-all pending | In-action spinner, duplicate guards |
| Error | Shared transient banner; explicit list retry |
| Refresh error | Preserve last-good content |
| Permission denied/token null | Inbox still usable; retry sync on resume |
| Account change/logout | Clear inbox/badge; discard stale results/taps |
| Unsupported refUrl | Stay in inbox; never open arbitrary URL |
| Narrow/large text | Flexible text, natural item height, scrollable body |

No local notification database, polling, optimistic read success, iOS changes or
new learning flows. Background handler initializes Firebase only; Android owns
system presentation. Foreground uses one shared banner, not a second system alert.

## Implementation Plan

1. Feature domain repository/entities and Dio implementation of six APIs, with
   pinned account/revision and bounded requests; no credential logging.
2. Testable FCM adapter/lifecycle service; singleton listeners, token dedupe,
   bounded pre-logout cleanup, auth-gated tap queue.
3. Account-owned Cubit, app integration, safe routes, inbox/badge, localized copy.
4. Focused repository/Cubit/service/widget regression tests, responsive render.
5. Format, full analyzer, focused tests, full suite, diff/status. No build/device.

Physical push delivery, Android permissions and real backend device ownership
remain manual-device verification items, not claims made by mocked tests.

Android permission is requested once per installation; resume reads the current
OS setting without repeatedly prompting after denial. Firebase handler and tap
wiring follow https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages.
The supplied root google-services.json contains app.nexlingo. In the subsequent
commit/CI request, the user authorized Firebase CLI configuration of development.
Client app.nexlingo.dev was registered in englishapp-97a3e and its SDK config was
downloaded to android/app/src/development/google-services.json. Android startup
and the background handler use native flavor resources, not production Dart
options. Production config and all application IDs remain unchanged. Staging
still needs a matching client before building the staging flavor.
Reference: https://firebase.google.com/docs/projects/multiprojects.

## Implementation and Verification

Implemented feature files under lib/features/notifications and its matching test
directory. Composition lives in lib/app/notification_scope.dart and bootstrap;
existing SessionBloc/logout confirmation, Home bell, router, logging redaction
and EN/VI localizations are integrated. The only new Android configuration change
is POST_NOTIFICATIONS. Existing staged Firebase/Gradle/dependency work is retained.

Logout keeps its confirmation action busy while bounded token removal runs;
failed removal never prevents local logout. Inbox/badge results and token work
are account-scoped. Raw push content is not displayed across account changes.

Verification uses mocked Firebase and HTTP, not a live backend. Real-font widget
captures at 390/1.0, 320/2.0 and 800/1.5 were inspected for layout and readable
actions. Captures are ignored artifacts under artifacts/ui-review/notifications-*.

The local C: drive was full; verification commands use process-local TEMP/TMP
on D: instead. No machine-wide settings or analyzer rules were changed. Do not
run analyzer concurrently with tests when their temporary Dart listeners are
inside this workspace: analyzer can otherwise inspect those generated files.
Final command results:

- `fvm dart format <32 changed Dart files>`: passed, 0 changed.
- `fvm flutter test --no-pub test/features/profile/profile_page_test.dart
  test/features/notifications --reporter expanded`: 69 passed, including 33
  Notifications tests and the logout-loading regression.
- `fvm flutter test --no-pub --concurrency=4 --reporter expanded`: 1,827 passed,
  exit 0, 4m48s on the final code. Log: build/fcm_test_temp/full-suite-final.log.
- Focused log: build/fcm_test_temp/focused-final.log. Logs stay ignored.
- `fvm flutter analyze --no-pub`: no issues, exit 0, 41.0s. Log:
  build/fcm_test_temp/analyze-final.log. Run separately after test temp cleanup.
- `git diff --check` and `git diff --cached --check`: passed.
- `git status --short`: feature changes remain uncommitted, alongside the
  preserved pre-existing staged work. Branch: feature/fcm-notifications.

The later development Firebase configuration adds two package/client regression
checks. `fvm flutter test --no-pub test/features/notifications --reporter expanded`
passes all 35 tests; its log is build/fcm_test_temp/firebase-flavor-tests.log.
The final `fvm flutter analyze --no-pub` also passes with no issues (36.3s),
logged in build/fcm_test_temp/firebase-flavor-analyze.log.
The 1,827-test full-suite result above predates this native-initialization change;
the PR/main-dev CI must verify the resulting final commit, including its Android
development profile smoke build. No CI step is removed or bypassed.

### Real-Device Follow-Up

- Allow/deny Android notification permission; inbox must remain usable in either
  case. Re-enable in OS settings and resume to synchronize the token.
- Send foreground, background and terminated-app notifications. Confirm one
  presentation, backend badge/inbox refresh, and one safe route after each tap.
- Verify signed-out cold taps wait for login/onboarding; unsupported refUrl opens
  inbox without opening an external URL.
- Test logout, offline logout and account A -> B. Confirm backend token ownership
  and that no A inbox/badge/message text remains in B's session.
- Check pagination and read/read-all against the deployed backend, including
  transient failures. Automated passing tests do not verify actual FCM delivery.

The implementation verification batch did not build, launch a device, change
signing/CI, commit, push, merge or deploy. A subsequent user request authorizes
commits, pushing the feature branch and merging only into main-dev after CI.
