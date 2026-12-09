# Learner Profile

Current refinement: [Profile and Settings separation](2026-11-02-profile-settings-separation.md)
supersedes the account-action placement and detailed skill/focus/activity blocks
described below. Profile now keeps identity, ability card and one Skills entry;
all account actions belong to Settings.

Approved direction: user's acceptance of a learner-focused Profile, with calm,
clean, accessible UI. Existing product, UX, architecture, component and progress
contracts reviewed. No applicable installed Superpowers or specialist skill;
use repository guidance and Flutter-native layout.

## Contract

Profile answers who the learner is and their current assessed ability; Progress
retains detailed evidence, history and change. Entry remains the Profile tab.
Use real avatar/name/email, one neutral ability card with CEFR, source/date and
server mastery, an unframed compact skills snapshot, server-recommended focus,
and available activity count/streak. Open existing Skills/Activity details with
push and native Back. Settings gear opens existing Settings. Keep personal
information, subscription entry, password, public links and confirmed account
actions accessible; no editing/upload/achievement rules are introduced.

Verified inputs: AuthenticatedUser, LearnerProfile and LearningProgressSummary.
No verified goal or strengths classification exists in these models: omit goals
and strengths rather than derive them from titles, CEFR, or client thresholds.
Do not describe activities as completed lessons. Missing data is not zero.
No inferred CEFR from class level. Placement/practice source stays explicit.
No unsupported retest for completed accounts: only existing 5017 recovery uses
the established session resolver; ordinary unassessed profiles link to Practice.

## Architecture And States

Reuse LearningProgressRepository and LearningProgressCubit, loading profile and
summary only, not history/milestones. Existing account-scoped cache, request
coalescing and disposal guards stay authoritative; route key tracks account ID.
Pull/return/resume refresh existing identity and learner reads. No new endpoint,
dependency, persistence, polling or backend contract. Optional injection remains
available for isolated existing Profile tests.

| State | Presentation |
| --- | --- |
| First read | Localized layout skeleton; identity/settings remain usable |
| Success | CEFR/source/date, real scores, optional facts/focus |
| Refresh | Retain data; no skeleton replacement |
| Partial read | Show available data; no fabricated values |
| Network failure | Shared actionless error banner; explicit page retry |
| No assessment | Neutral unassessed copy and existing Practice entry |
| 5017 | Existing placement-required recovery; hide retained assessment |
| Missing field | Omit optional metadata; unassessed skill is not zero |
| Logout/delete | Existing explicit confirmations, busy state and cleanup |
| Small/large text | Natural heights, wrapping, one-column fallback, safe scroll |

No new action is triggered by merely viewing the page. Keep quiet touch feedback,
accessible tooltips and focus, 48dp targets, light/dark semantic tokens. Root
content scrolls behind the floating navigation with trailing clearance.

## Verification

Format/generate l10n, targeted analyzer, profile/progress/shared header/router
tests, rendered loading/success/missing/failure states in VI/EN, 320px and large
text/dark viewports. Preserve existing account action tests. No commit/push.

Completed: 243 scoped tests passed, targeted analyzer clean, formatter clean.
Reviewed generated widget screenshots for standard VI, dark EN, 320px large
text, lower account actions, loading, empty and network failure. CEFR metadata
is attached only to its corresponding profile value, never borrowed for the
summary fallback. Existing router tests now settle after scrolling to actions;
additional coverage checks skill-detail Back and session-expiration disposal.
Device/live-backend validation remains outside this verification pass.
