# Home And Vocabulary CI Regression Fixes

Scope: repair the five reported widget-test failures without changing product
behavior. Home's status-bar annotation follows the header's layout bounds, while
its scenic decoration extends below those bounds under the plan card. Verify
scrolling the annotation out of view using the header bounds, preserving the
cutout/DPR, icon contrast, fixed navigation and personalization Back assertions.

Vocabulary uses a lazy ListView. On 320px screens at 1.6x text, the review button
is not built at initial scroll position. Capture and check the initial summary,
scroll the action into view, then compare document-space coordinates to preserve
the summary-before-action check. Retain all text-fit, reachability, navigation,
48dp target, locale and theme checks; do not enlarge cacheExtent or shrink text.

Plan: reproduce the exact failures, update their geometry/scroll assumptions,
run both affected suites and scoped analyzer/formatter, and inspect relevant
rendered captures. Existing screen contracts and backend flows apply. No new
product decision, UI design or specialist approval is needed for this test fix.

## Verification

- Reproduced all five reported failures, then verified each passes after the fix.
- All 172 tests across the two affected files pass with normal CI test settings.
- Scoped analyzer, formatter and diff whitespace checks pass.
- The five targeted cases also pass with capture enabled. Inspected Home with
  status/safe insets and Vietnamese 320px/1.6x vocabulary navigation renders in
  `artifacts/ui-review/ci-scroll-regressions-2026-10-30/`.
- Only tests and this scope record changed; production UI/data code is unchanged.
  Remote CI and release builds were not run.
