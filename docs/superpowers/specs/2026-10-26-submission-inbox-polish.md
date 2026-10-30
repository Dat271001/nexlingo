# Submission, Inbox And Answer Feedback Polish

## Approved Scope And Journey

Explicit user request: text-only Forgot Password on Login; compact, professional
submitted-assignment report emphasizing teacher feedback; scramble tiles alone
show correctness; inbox read-all action moves to a trailing AppBar menu.

Existing Login -> Forgot Password, assignment -> immutable submission -> round,
and inbox -> validated target routes remain unchanged. Backend owns scores,
grading status, feedback and read-state mutations. No new capability or API.

| Surface / state | Decision |
| --- | --- |
| Login | Transparent TextButton without border, elevation or filled background; preserve focus, 48dp target, email handoff and busy guard |
| Submitted assignment | Status/date, prominent teacher feedback band with clearly labeled teacher score and existing audio, compact practice metrics and tappable word rows |
| Ungraded / missing feedback | Neutral localized absence copy; never invent feedback, zero scores or expected grading date |
| Legacy result | Preserve overall score/duration; omit absent word snapshot |
| Loading / refresh / error | Matching skeleton; retain existing snapshot on refresh and existing error/retry/authorization behavior |
| Scramble answer | Keep server-driven tile colors and expose correct/incorrect via live semantics; remove standalone result icon only |
| Inbox | Right-aligned overflow icon opens one read-all menu item; disable when no unread or mutation is pending; existing confirmed-read/error behavior retained |
| Small / large text / dark | Wrap metadata and word scores, full comments remain readable, theme tokens and SafeArea, scrollable content |

No installed applicable specialist skill. Follow repository UX/design rules.
User direction approves this presentation scope; no business unknown blocks it.

## Plan

- [x] Inspect affected pages, models, routes, components and existing tests.
- [x] Implement four changes and bilingual copy.
- [x] Verify feedback, audio, read-all guard, route behavior and responsive states.
- [x] Format/analyze, run focused tests and review renders.

## Verification

- Nine touched Dart files: formatter unchanged; scoped analyzer has no issues.
- Submission report, word-round pages and notification widgets: 51 tests pass.
- Router and Login regression suites: 153 tests pass.
- Reviewed report renders at 390px, 320px with 2x text, and English dark theme;
  notification menu with large text; incorrect scramble tile feedback.
- Captures: `artifacts/ui-review/submission-inbox-2026-10-26/`.
- `git diff --check` passes. No release build, physical-device review or remote
  CI run was performed for this change.
