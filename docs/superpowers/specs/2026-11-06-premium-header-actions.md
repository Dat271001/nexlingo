# Premium Header Actions

The user explicitly requests removing Reload and Restore Transactions buttons
from the upgrade screen. This overrides the always-visible header controls in
the earlier billing UI specs, not the billing contract.

Scope: remove only the two header icons. Keep Close, plan selection, upgrade,
subscription management, legal links, and existing pull-to-refresh. Account-owned
automatic restoration, checkout recovery, verification, pending payments and
duplicate-purchase guards remain unchanged. No new billing behavior or endpoint.

Journey: Home/Profile/quota prompt -> Premium -> browse/upgrade or Close.
Loading and checkout keep their existing locks. Catalog errors remain shared
banners; pull-to-refresh can recover. Unsupported/preview screens omit the same
header icons without enabling purchases.

Plan: remove controls, update widget assertions and gesture-based refresh tests,
retain restoration regression coverage, format, analyze and run Premium tests.
Use existing rendered test capture for compact/large-text layouts. No app build.

Update localized error copy that previously directed users to the removed
Restore control; do not suggest purchasing again to resolve an existing payment.

Verification: 127 Premium tests and 5 rendered layout cases pass. Scoped analyzer
reports no issues. Existing pull-to-refresh and account restoration tests pass.
