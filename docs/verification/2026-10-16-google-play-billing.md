# Google Play billing verification

## Scope

Completed the implementation in the user's `16003f6` commit without reverting
it. The follow-up authorizes a supplemental commit and normal push to main-dev.
No CI, signing, application ID, backend, or unrelated feature changes.

## Architecture and behavior

- `features/premium/domain`: typed catalog, plan, entitlement, purchase events,
  repository/store contracts; no plugin types in presentation.
- `features/premium/data`: authenticated products/verify/ai-usage calls and Google
  Play adapter. Prices and billing periods come from Google, not local constants.
- `features/premium/presentation`: account-owned coordinator, localized shared
  banners and redesigned upgrade page. One stream listener survives route changes.
- `app/billing_scope.dart`, `app.dart`, `app_dependencies.dart`, `bootstrap.dart`,
  `app_router.dart`: login/restore/logout lifecycle and the existing Premium route.
- EN/VI localization, generated localization files, plugin dependencies and debug
  log redaction cover account IDs and both verification-data fields.

Login subscribes before restore. Purchased/restored events are serialized and
verified with `serverVerificationData`; only verified entitled, non-PENDING
purchases can be completed. Then ai-usage supplies the current plan. No local
benefit activation, web checkout, invented quotas, or class-placement API.

PREMIUM offers only PRO_MAX. A verified restored Google subscription supplies
the replacement purchase parameter. PRO_MAX has no purchase CTA. Failed restore
blocks checkout to avoid accidentally purchasing a second subscription. Missing
or ambiguous Google base plans, promotional/installment offers, unknown plan and
package mismatches cannot be purchased. Pending purchases are not completed.

The supplemental changes handle plain Android cancellation/error events, clear
native token/offer caches on account changes, discard late results, and bind
requests to account credentials. Unauthorized requests refresh once and retry
the same token only within the same session. Explicit restore recovers failed
verification or a missing store callback without starting another purchase.

## UI and rendered review

Compact plan summary, backend benefit descriptions, Google price/period, shared
in-button progress, restore/manage and existing legal links. Purchase activity
does not replace the screen or remove Back navigation. Errors use the existing
timed app banner. Content scrolls and wraps at large text sizes.

Widget captures in ignored `build/billing-review/` cover 320dp/1.6 VI,
390dp/1.0 VI, 390dp/1.0 EN dark, and 640dp/1.3 EN. The small VI and dark EN
captures were inspected directly, as was the regular VI capture during the
initial implementation. No overlap or clipping was observed in those captures;
widget tests also scroll to the actions and check Flutter exceptions.

## Verification results

- `fvm flutter test test/features/premium --no-pub --reporter expanded`:
  **72 passed**, including the final coordinator regression tests. An earlier
  68-test run also generated the rendered captures described above.
- `fvm dart run build_runner build --delete-conflicting-outputs`: exit 0; no
  generated-content diff. Existing AppConfig registration warnings remain;
  AppConfig is registered at runtime in bootstrap.
- `fvm flutter analyze --no-pub`: only 10 pre-existing informational lints in
  ignored `build/fcm_test_temp/flutter_tools.4648e224/.../listener.dart`.
  No application/test-source diagnostics and no analysis/CI rules changed.
- `fvm flutter analyze --no-pub lib test`: **no issues found**, exit 0.
- `fvm flutter test --no-pub --reporter expanded`: **2,171 passed**, exit 0;
  one full-suite run, including the existing router, auth, Home and learning tests.
- Formatter check on all 23 changed Dart files against origin/main-dev:
  **0 changes**, exit 0. `git diff --check`: exit 0.

## Deployment boundary

The production Android applicationId remains **app.nexlingo** (development and
staging have suffixes). The supplied document's `com.nexlingo.app` is an example,
not the installed package. Backend `packageName`, Google products, and the Play
listing must match the actual installed app. A mismatch is surfaced and checkout
disabled; the app does not silently change its signing/package identity.

Only ordinary recurring base subscription offers are supported by the supplied
catalog contract. Multiple base plans require an explicit backend selection
contract before they can be supported safely. Teacher/class placement remains
unimplemented because the supplied documentation marks that API as in design.

Automated tests mock billing and HTTP boundaries. No release build, device,
real charge, refund, or Play Console configuration was performed. End-to-end
checkout must be verified separately with an app distributed through Play;
the supplied backend contract explicitly rejects license-test purchases (7004).
This report does not claim a live payment or remote CI passed without evidence.
