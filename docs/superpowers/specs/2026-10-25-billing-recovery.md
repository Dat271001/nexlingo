# Billing Failure Recovery

Update 2026-10-26: error presentation below is superseded by
[Billing Banner Feedback](2026-10-26-billing-banner-feedback.md). All app-owned
purchase errors now use one shared banner, with no sheets or inline error blocks.
Fresh-offer checks, verification and entitlement rules remain unchanged.

## Approved Scope And Evidence

The user reports visible Play prices but an item-unavailable purchase dialog and
requests a centered-icon error presentation. They confirm installation over USB.
The screenshot is Google Play UI, not Flutter UI: the app cannot restyle it.
No confirmed root cause without Play account/configuration and response evidence.
Official Google docs require matching package and a license tester for sideloaded
debug billing, and discourage stale ProductDetails at checkout. Existing code
already passes offerToken but caches details and drops typed purchase errors.

## Journey And State Contract

Premium -> select real store offer -> fresh Play query under purchase lock ->
compare selected base plan, price and period -> native Play checkout -> existing
backend verify/complete/plan refresh. No local entitlement or automatic repurchase.

| State | Decision |
| --- | --- |
| Price/offer changed | Refresh visible offers; stop checkout and ask user to review. |
| Missing offer | Stop; readable unavailable explanation, no guessed price/base plan. |
| Native checkout failure | No app sheet after Play checkout. Preserve typed error inline on Premium with explicit refresh/restore; outside Premium keep non-modal shared feedback. The plugin does not reliably expose whether Play showed a dialog, so never infer that an error is already visible and silently discard it. |
| Preflight/backend verification failure | Feature-owned dismissible sheet, centered icon/title/body; explicit refresh or restore recovery, never automatic charge. |
| Pending/canceled/success | Preserve existing non-error behavior. |
| Catalog/background failure | Preserve existing shared feedback outside checkout. |
| Leave screen/account change | No new sheets on hidden routes; discard late store reads; dismiss owned sheet on reset/disposal. |
| Small screen/large text/dark | Scrollable SafeArea sheet; existing theme, button, typography and radius tokens. |

Google's own dialogs remain unchanged. Test-account acceptance by the backend is
not modified. App/Console signing, distribution, regions, base-plan availability
and license tester settings require owner verification; no purchase is performed.
No applicable installed Superpowers/UI specialist skill; use repo design rules.

## Verification

Unit tests for fresh queries, typed Play errors, changed offers and account races;
widget tests for sheet/recovery and responsive renders; format/analyze and focused
tests. No live payment, release build or Play Console mutations.

## Follow-up: Duplicate Sheets

The user observed Google's error sheet followed by the app sheet. Native checkout
callbacks, failed launch results and launch exceptions must use inline feedback,
not another modal. Preflight failures and backend verification failures retain
the app-owned sheet. Track the error source, not message text or a timeout. Clear
it with the error and on account reset; do not change entitlement decisions.

Sources: https://developer.android.com/google/play/billing/test,
https://developer.android.com/google/play/billing/integrate,
https://developer.android.com/google/play/billing/errors.
