# Speaking Report Cards And Pull-To-Refresh

## Approved Scope

User requested removing the duplicate report heading and Check status button,
adding pull-to-refresh, and presenting report sections as polished cards.
Keep the existing AppBar title and reuse NexLingoCard, NexLingoNotice and tokens.
No changes to routes, API contracts, scoring, session lifecycle or persistence.

## Journey And States

Conversation End / active session report -> report -> read-only refresh -> Done
when completed, or existing Back/Leave and explicit retry actions.

| State | Contract |
| --- | --- |
| Evaluating | Render available scores; missing scores say not assessed; no polling. |
| Pull down | Await the existing refresh Future; one read, no End/input replay. |
| Short report | Always-scrollable content still supports the gesture. |
| Refresh failure | Keep existing cards, show localized failure, allow another pull. |
| Evaluation failed / End unconfirmed | Preserve explicit retry actions and busy guards. |
| Completed | Show backend results and Done; pulling can refresh without mutation. |
| Narrow / large text | Equal-width score cards grow naturally; details remain scrollable. |

## Plan

1. Replace the duplicate header and status button with RefreshIndicator.
2. Group scores, criteria and feedback in shared cards, without nested cards.
3. Adapt focused page tests for the gesture and single title; format/analyze,
   inspect rendered report states, and check whitespace. No device tests/build.

## Verification

- Formatted both changed Dart files. Flutter analyzer: no issues.
- All 20 Speaking page tests passed, including a real pull gesture, waiting
  for the report Future, one GET per refresh, no polling, offline recovery,
  End retry and completed Done navigation across existing viewport cases.
- Inspected completed cards at 320 and 390 widths and offline presentation
  at 320 with 1.6 text scaling. Content wraps and scrolls without overflow.
- Render captures: `artifacts/ui-review/speaking-2026-09-13/report-cards-2026-10-02/`.
- `git diff --check` passed; only existing line-ending conversion warnings.
- No device testing, app build, backend mutation, commit or push.
