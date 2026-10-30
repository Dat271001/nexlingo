# Billing Banner Feedback

## Approved Direction

Follow-up approved: errors returned by the store checkout must not produce an
additional app banner after the Google Play sheet closes. Keep typed errors and
unlock controls, but suppress app feedback for native purchase-stream errors and
failures after calling the store's buy operation. Preflight, loading, restore and
backend verification failures still use the shared banner. The SDK does not
confirm whether each native failure was visibly presented; the user accepted
this tradeoff. Google Play's sheet cannot be restyled by the app; do not add a
replacement sheet or change the payment provider to imitate that request.

The earlier direction below is superseded only for store-checkout errors.

The user explicitly requests immediate in-button loading on Upgrade, one shared
Material-styled error banner, removal of the app's purchase error sheets/inline
panels, and no Retry action in banners anywhere in the app. This supersedes the
October 25 purchase-error presentation, not the billing/entitlement contract.
No suitable installed Superpowers/UI specialist skill; reuse DESIGN.md and the
existing shared notification host, buttons and responsive constraints.

## Journey And States

Premium -> select priced plan -> Upgrade locks immediately and paints a busy
frame -> existing preflight/fresh-offer/Play purchase -> backend verification.
Do not perform a real purchase in verification. Google-owned UI cannot be
removed/restyled by Flutter; remove only the app-owned extra error surfaces.

| State | Behavior |
| --- | --- |
| Tap/preparing/launching/waiting/verifying | Stable in-button spinner, no duplicate purchase or plan switch |
| Preflight/store/verification error | One shared dismissible, expiring error banner; no sheet/inline error block |
| Cancellation/pending/success | Preserve existing semantics; no local entitlement |
| Recovery | Existing on-screen restore/refresh/submit controls; never banner Retry or automatic repurchase |
| Account reset/disposal | Discard late work, dismiss only owned feedback, keep shared listener account-scoped |
| Global error feedback | Informational only; remove Retry plumbing, preserve page recovery controls |
| Non-error notifications | Keep existing meaningful actions such as Open notification |

Do not change billing endpoints, verification, completion, pricing, native offers,
account ownership or automatic purchase policies. Remove obsolete sheet code and
source-specific presentation flags. Test quick failures as well as slow requests,
native stream errors, duplicate taps, account resets, large text and dark mode.
