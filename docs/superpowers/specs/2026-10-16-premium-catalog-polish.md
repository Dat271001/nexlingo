# Premium catalog presentation refinement

## Approved scope

### Follow-up: comparison purchase screen

User requests the supplied three-plan layout: compact selectable Basic/Premium/Pro
Max cards, comparison section, mascot header, one bottom upgrade action, and no
reload or restore controls. Use current catalog descriptions, real store prices,
and a selected badge, not unverified Best Seller claims or illustrative prices.
Keep Basic informational, no downgrade purchase. On narrow/large-text viewports,
allow horizontal scrolling of the three columns without shrinking accessible text.
Entry/exit and account verification remain unchanged. Upgrade action can refresh
missing prices and retry the existing restore before checkout; failed checks show
the shared banner, never bypass package/price/entitlement validation. Dev/iOS remain
non-purchasing. Verify responsive layout, selection, recovery, and duplicate taps.
The precise production device/store failure is unknown without runtime evidence.
This follow-up supersedes the app-bar restore/menu and stacked-card presentation
described below. Existing subscription management remains available for verified
subscriptions; restore is only an internal checkout recovery operation.

Follow-up verification: 87 premium tests passed; after responsive table refinement,
16 selected UI/navigation tests passed. Reviewed 390dp light and 320dp/1.6 text
captures in `build/billing-comparison-review`. Production without a price may now
request checkout revalidation, but no native purchase starts without an actual
store offer and successful recovery. User confirms installation via USB, not Play.
USB itself does not preclude billing: Google's license-tester exception requires
matching package and a configured tester account. No device purchase was attempted.
Reference: https://developer.android.com/google/play/billing/test
Scoped analyzer: no issues; formatter and diff check pass. No commit/push.

The user confirms the successful production catalog is being viewed in the
development flavor. They want the real plans visible there without a configuration
error, a richer but compact purchase-focused screen, no footer explanation/legal
buttons, no prominent restore action, and safe unsupported purchase UI for iOS.
No new payment backend, local entitlement, price, benefits or Apple integration
is authorized. Use the existing billing contracts, theme and timed app banners.

## Journey and screen contract

Existing Home/Profile/quota entry -> same Premium route -> inspect real catalog
and prices -> buy on supported installed package -> existing verify/complete flow.
Back remains available. Current plan and server subscription dates remain visible.
The app-bar menu retains explicit restore/manage recovery, without footer clutter.
No platform/provider names appear in user-facing purchase status or errors.

| State | Presentation and behavior |
| --- | --- |
| Catalog loading | Matching card skeletons, stable header and scroll |
| Catalog loaded, prices pending | Real plan content; only price slots shimmer |
| Known .dev/.staging suffix | Real catalog preview; no configuration banner or store query; no invented price or checkout |
| Unexpected package mismatch | Retain catalog; block checkout, timed generic banner, no inline error panel |
| Store/network failure | Retain loaded content; transient banner and compact refresh action |
| No catalog | Neutral plan-unavailable presentation and refresh action, not a technical error page |
| iOS/other unsupported store | Read current plan only; no Google product API/plugin/restore; neutral unavailable state, no purchase/menu controls |
| Purchase/restore | Existing account listener, in-action progress, duplicate locks |
| Small/large text/dark | Natural-height cards, wrapped descriptions, scroll and 48dp touch targets |

## Visual direction

Static primary-tinted page band fading into the normal surface, one existing
mascot bitmap, compact current-plan line, distinct plan icons and clean price /
description / action hierarchy. Premium remains the first option for BASIC;
PRO_MAX is the only upgrade for PREMIUM. No invented recommendation/popularity
badge, extra carousel, continuous animation, blur, or background orbs.

## Plan

1. Complete: catalog preview / unsupported states and retained catalog on errors.
2. Complete: existing page, menu and EN/VI strings; payment verification unchanged.
3. Complete: formatter, scoped analyzer, 83 premium tests and the Home navigation regression test pass.
4. Complete: inspected rendered production, dev preview, dark mode, 320dp at 1.6 text scale, empty/error and unsupported states. Fixed the background to fill the viewport even with short content.
5. Complete: final verification; dev previews the real catalog without checkout, production still requires actual store prices and backend verification.

No commit/push or device/build operation is part of this UI follow-up.

## Verification notes

- `fvm flutter test test/features/premium --no-pub --reporter expanded --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=build/billing-polish-review`: 83 passed.
- `fvm flutter test test/app/router/app_router_test.dart --no-pub --plain-name "Home Pro opens Premium and Back preserves Home scroll" --reporter expanded`: passed.
- `fvm flutter analyze --no-pub lib test`: no issues. Formatter and `git diff --check`: passed.
- Screenshots are local under `build/billing-polish-review`; catalog descriptions match the supplied production response. Prices in production-mode screenshots are store test fixtures, not production constants.
- Dev/staging never subscribe, restore, query store prices, or buy. Catalog refresh failures retain the purchase-disabled state.
- Unsupported platforms read current plan only; no Apple purchase backend or fallback Google flow is introduced.
- Real store checkout and device/iOS execution have not been performed in this UI follow-up.
