# Adaptive Learning and Vocabulary Review v2

Implementation authorized by the attached fast-production task on the current
branch. Sources: both November 24 mobile change documents and `D:/api-docs (14).json`.
No branch changes, builds, real backend requests or manual device testing.

## Journey and Screen Contract

Home/Today Plan/vocabulary/topic -> scheduled review -> server exercise -> graded
feedback -> Continue -> official summary -> original caller. Word detail -> Known
Check uses the same engine; expandable word history loads independently on demand.
Legacy flashcards and teacher assignments retain their existing routes and rules.

| State | Behavior |
| --- | --- |
| Initial/recovering | Bounded request, disabled actions, account-scoped session ID |
| Exercise | Backend position, typed question model, stable keyboard-aware CTA |
| Hint/submission | Single flight, preserve input and frozen elapsed time |
| Accepted | Server feedback only, explicit Continue, authoritative XP |
| Uncertain write | GET session before retry; never change frozen payload |
| Unsupported/malformed | No submission; reload or leave, never skip |
| No due words | Quiet empty state and Back |
| Expired/completed | Server reconciliation and official complete summary |
| Exit/account change | Dispose audio/owners, ignore stale responses; no auto-complete |

Reuse shared blue AppBar, typography, spacing, image boundary, audio Cubit,
notifications, authenticated Dio and cache invalidation. UI/UX guidance is advisory:
scrolling content, accessible tap-to-match, no color-only correctness, no nested
cards, and localized labels. No new design system or dependencies.

MASTERED counts include PROFICIENT. Unknown statuses remain unknown in domain
but use MASTERED display. FAIR remains parseable, not a v2 rating option. All
learning outcomes, schedule, ranking and correctness are backend-owned.

Verification: focused DTO/repository/state/widget/navigation regressions, code
generation, format and affected-module analysis. Device acceptance belongs to owner.
