# Today Plan Compact Cards

## Approved Scope

Implement the user's reference for Today Plan detail, not the Home entry card.
Keep the pinned header and date. Use a compact progress summary with duration
beside the percentage, and activity cards with category/time, title/reason,
existing artwork at the upper right, progress, and a bottom-right pill action.
Use existing surface, blue, warning and success tokens and LearningArt assets.
No new API calls, metrics, learning rules, routes or capabilities.

## Journey and States

Home opens the existing Today Plan route; activity actions open the existing
destination and refresh on return. Preserve duplicate-navigation protection.
Ready/in-progress actions remain enabled when currently actionable. Completed
activities retain green disabled actions and borders. Unsupported destinations
keep the existing explanatory banner path. Overdue assignments remain openable
and keep the corner badge, without repeating the overdue explanation.
Unknown progress/minutes stay absent; do not substitute invented zero values.
Loading, empty, failure, retry and stale-data behavior remain unchanged.

## Responsive Contract

Natural-height content, no title truncation. Artwork has a stable 56dp box.
Progress and action share the footer at normal phone widths; narrow layouts
and large text stack the footer. Summary duration also wraps when needed.
Actions have a compact 32dp visual minimum and at least a 48dp touch target.

## Implementation and Verification

- [x] Inspect screen, cards, presentation mapping, navigation and existing tests.
- [x] Update summary/activity composition without changing behavior.
- [x] Adjust affected responsive layout assertions; retain route/state tests.
- [x] Format and check scoped diff.

Per the user's standing request, do not run tests, analyzer or builds.
No rendered review or CI pass is claimed without execution.

## Follow-Up: Home Discovery Copy

The user subsequently approved changing the Home entry title to "Hom nay hoc
gi?" with a short backend-backed lesson preview. Use nextRecommendationId among
unfinished TODO/IN_PROGRESS activities, falling back to the first such activity
in server order. Do not invent a recommendation or make another request.
The CTA reads View plan, since it opens detail rather than starting a lesson.
Completed/empty/error/loading states, metrics and coordinated snapshots remain
unchanged. Keep the detail screen title. Add localized English/Vietnamese copy
and update focused title/action/preview tests without running them.

Latest user refinement supersedes the CTA copy above: use Start for nonempty
unfinished plans, keeping the existing detail destination. Add up to three
distinct localized activity categories from unfinished server activities below
the suggested lesson. No guessed activities; completed plans omit categories.
Retain Review, empty-plan View plan and error Retry actions.
