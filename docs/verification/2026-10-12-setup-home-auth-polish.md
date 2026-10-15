# Setup, Home and Auth Verification

## Changes

- Compact three-column assessment skill overview (five actual backend scores,
  two rows). Large-text narrow layouts reflow to two columns. Strengths/focus
  use aligned, numbered feedback with compact section headings.
- Placement idle/active recording controls are blue/white. Discard is next to
  retake after capture; the existing cancellation event deletes the audio file.
- Removed the roadmap next-step sentence in the shared loading/loaded layout.
- Fixed Home identity/actions header, borderless notification bell, and PRO
  action using the existing Premium route. Header reflows for narrow/large text.
- Both auth forms explicitly advance focus for non-final keyboard submissions;
  final Done only dismisses. Focused keyboard card lift is 64 px.
- Crown is the upstream Lucide SVG, with its ISC notice included as an asset.

## Checks

- Format: 14 changed Dart files, no remaining formatting changes.
- Scoped analyzer: 14 items, no issues (`build/setup-home-auth-analyze.log`).
- Targeted normal-font run: 324 passed (`build/setup-home-auth-final-tests.log`).
  Files: placement result/view, auth layout/login/register, Home, account setup,
  notification widgets and onboarding settings.
- Rendered result checks plus two existing real-router regressions: 11 passed
  (`build/setup-home-auth-route-result.log`). PRO opens Premium and Back retains
  Home scroll; the bell reuses the existing notifications route.
- Initial broader rendered pass: 261 passed, with Home, recording, roadmap and
  keyboard captures. Updated result captures were inspected after refinement.
- `git diff --check`: clean (existing line-ending notices only).

Screenshots: `artifacts/ui-review/setup-home-auth/{home,rendered}`. Inspected VI
Home 390/1.0 and 320/2.0, recording active/ready, both auth keyboard states,
result VI 390/1.0 and 320/2.0, and EN 320/1.0. English skill labels fit without
splitting words; large feedback text remains scrollable above the fixed CTA.

An initial new bounds assertion incorrectly included line-ending whitespace in
centered text. It now checks both edges of every visible word; no overflow
assertions were removed. No skips, business-rule changes, full suite or build.
Remote CI/CD has not been run; these are local targeted verification results.
