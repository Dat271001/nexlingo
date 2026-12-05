# iOS Firebase integration

Approved scope: implement iOS notifications and Crashlytics on the current branch.
Reuse the registered `app.nexlingo` Firebase app and all existing account-scoped
notification routes, token ownership, logout cleanup and sanitized diagnostics.

## State contract

| State | Behavior |
| --- | --- |
| Initial startup | Existing deferred Firebase owner; no new blocking initialization |
| Permission denied | Backend inbox remains available; no repeat prompt |
| APNs token absent | No FCM token request; existing resume/token-refresh events retry |
| Foreground push | Existing silent inbox/chat refresh; no duplicate OS banner |
| Background/cold tap | OS notification; existing auth-gated navigation |
| Account change/logout | Existing token cleanup and generation guards |
| iOS crash policy | Same development-off/production-approval/emergency gates |
| iOS reports | Automatic collection stays off; approved prior-session reports are explicitly sent; unapproved backlog is deleted |

The single unflavored iOS Runner is the production bundle. Only the production
Dart entry point can match that unflavored build for reporting. Named flavors
continue to require an exact entry-point match. Production approval remains empty.
Explicit report submission on iOS avoids persisting an automatic-collection opt-in
that could upload reports before the next process evaluates a stricter policy.
Android automatic collection behavior is unchanged. Pre-Dart/crash detail gaps and
native SDK behavior require a device check, not a claim from unit tests.

## Plan and boundaries

1. Enable the existing gateway on iOS; guard FCM requests on APNs readiness.
2. Send `IOS` device type using the existing token request's string field.
3. Extend reporting support and use the real platform diagnostic tag.
4. Add push entitlement, background modes, and opt-in symbol-upload build phase.
5. Test permission/token failure, policy, configuration, account ownership and
   Android regression with FVM. No dependency or endpoint changes.

The APNs private key, Apple Team ID, signing/provisioning, archive and physical
delivery/crash checks remain external steps. No private keys are committed.
Symbol publication remains opt-in, matching the existing release policy.

## Verification

FVM focused run: 68 tests passed across gateway, configuration, repository,
FCM service and crash policy/sink/reporting. Additional native wiring test added;
all five configuration tests passed afterward. Targeted analysis of nine Dart
files is clean. Plist/entitlement XML parses successfully. Git Bash validates
script syntax and its default-off branch exits successfully. No macOS build,
APNs upload, physical notification delivery or real crash transmission performed.
