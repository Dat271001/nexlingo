# Google Play billing and upgrade screen

## Approved scope and evidence

The user's October 16 implementation brief approves this design. Sources:
`C:/Users/HP/Downloads/mobile.md`, `D:/api-docs (1).json`, existing Premium route,
authenticated Dio, SessionBloc and shared buttons/notifications. No applicable
installed Superpowers or UI specialist skill; repository UX/design rules apply.
Supersedes the static duration offers, not other learning or account behavior.

## Journey / screen contract

Home/Profile/quota dialog -> existing `/premium` -> backend catalog + current
plan -> Google product prices -> explicit purchase -> Google UI -> verify ->
complete eligible purchase -> refresh ai-usage. Back remains available while
the account-scoped listener finishes work. App login/restoration subscribes once
and restores purchases; logout cancels the listener and rejects stale results.

White/blue compact summary, two naturally sized plan cards with real store price
and backend description, shared action buttons, secondary restore/manage and
existing legal links. No fabricated prices, discounts, trial or benefit quotas.
PREMIUM offers only PRO_MAX; PRO_MAX has no purchase CTA. Unknown current plan
blocks purchasing until refreshed. No VNPay or web checkout.

| State | Presentation / behavior |
| --- | --- |
| Initial/backend/store loading | Shared skeleton; retain loaded content on refresh |
| Missing product/store unavailable/package mismatch | Unavailable state, reload action, no purchasable fallback |
| Launching/waiting/verifying | In-button progress and localized status; lock purchase actions |
| Pending | Informational banner/status; no completion or local entitlement |
| Purchased/restored | Sequential verify, duplicate event protection; no token logging |
| Verify failure / 7001 / 7004 / 7005 / 7006 | Typed localized banner; no completion; explicit restore retries |
| Network recovery/restart | Google restore redelivers; no invented persistent token queue |
| Empty restore | Explicit no-purchases message after restore/event work completes |
| Upgrade | Verified current Google PREMIUM purchase supplies replacement parameter |
| Manage | Google management URL using verified catalog package and product |
| Small screen/large text/dark | Scrollable full content, wrapping text, 48dp targets, tokens |

## Safety decisions

Real production applicationId is `app.nexlingo`; development/staging add suffixes.
Documentation example `com.nexlingo.app` is not copied into configuration. Compare
catalog packageName with installed package and block checkout on mismatch.
Only backend `entitled == true` (and non-PENDING state) permits completion;
current access is always refreshed from ai-usage. No local benefit activation.
Base subscription offers only: do not select a promotional/trial price without
its terms; ambiguous base plans are unavailable rather than guessed. Replacement
uses the store's configured replacement mode, no invented proration policy.
No class-placement UI/API is added: that contract is explicitly still in design.

Billing requests capture their account credentials. A 401 can refresh credentials
and retry the identical request once within the same session revision; no generic
mutation replay or cross-account retry. Native offers/purchase tokens are cleared
on account changes, and late old-account catalog results are discarded. Android
cancel/error events without native Google purchase details still unlock checkout.

## Verification

Typed API/store mapping, duplicate events/taps, pending, verify/complete ordering,
failures, restore/restart, account changes, upgrade and management; responsive
EN/VI widget tests and rendered captures. Format, analyzer, focused tests, one
full suite, diff check. No release builds, device operations or CI edits.
The user's follow-up explicitly authorizes a supplemental commit and push to
`main-dev`, preserving their existing commit and without rewriting history.
Real Google purchase/refund remains a Play-distributed app test, not automated
or performed by this task (the supplied backend rejects license-test purchases).
