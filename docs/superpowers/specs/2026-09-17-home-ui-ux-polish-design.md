# Home UI/UX Polish

## Reference Revision

The user's subsequent image is the approved visual correction: the initial
engineering-style render was not visually accepted despite passing tests.
Increase brand prominence, add a 3D learner illustration, group real metrics
into one strip, use filled module tiles, an illustrated recommendation and
connected navigation nodes. Preserve the original page bitmap; the new
transparent character is decorative, never a learner avatar. No claim of
unread messages, CEFR, lesson counts, daily percentages, AI personalization,
completed curriculum or Premium activation is copied from the mockup.
Use unframed/full-width section bands instead of nested floating cards.
Home remains scrollable with the existing shell; compact layouts may use two
action columns and a full-width hero CTA. Large text may stack illustration
and copy. Keep every existing state/route/account guard and rerun rendered QA.

## Authority And Scope

The user's September 17 implementation brief approves this visual direction
and its truthful fallbacks. Branch feat/mobile-ui-ux-polish. Preserve the staged
home_background.png and Subscription stash. No backend/auth/payment/learning
rules or Speaking transport changes. No applicable installed Superpowers/UI
specialist skill; follow repository product/design workflow.

## Journey And State

Home -> due review when due > 0, otherwise Learning. Four actions open existing
Vocabulary/IPA/Speaking/games routes. Recommendation: due review or Speaking,
not AI-personalized. Avatar opens Profile; retain shell/back behavior.
Reuse VocabularyHomeCubit summary/stats reads only and account-keyed entry.
Refresh on return/resume and pull; dispose stale account requests.

Session name/email gives initials (domain has no avatar). Show only returned
XP/streak/mastered count. No CEFR inference. Today shows due count, not invented
daily XP/target completion. Separate overall mastery bar uses valid mastered/
total only. No completed/locked course milestones. Notifications remain disabled
with explanation, no badge/no-op. Remove obsolete Home Premium promotion only;
leave payment/Premium source/stash untouched.

## Design And Contract

Supplied bitmap cover with bounded decode and subtle overlay; solid brand-blue
primary panel; theme/typography/spacing/radius and Material icons. No generated
background, parallel design system or looping animation. The reference revision
adds only a transparent character illustration. Header -> hero -> real stats
-> due today -> four actions -> recommendation -> overall progress/history.
Natural heights, wrapped layouts, 48dp controls, EN/VI, dark surfaces.

| State | Behavior |
| --- | --- |
| Loading | Local placeholder, navigation works |
| Missing/zero | Omit absent metrics; preserve real zero; no fake numerator |
| Partial error | Local retry; recommendation fallback; no global error wall |
| Refresh | In-flight guard; retained data labelled by local error if stale |
| Account/disposal | Account-keyed subtree, ignore late completions |
| Narrow/large text | Scroll/wrap; one column if two would clip |
| Accessibility | Named actions, excluded decoration, no color-only meaning |

No new material business decision is introduced. The brief authorizes these
fallbacks. Known payment/notification contract work stays deferred.

## Verification

Home states, metrics, actions, route/account lifecycle; EN/VI real-font PNGs at
320/360/390/430/1024, 1.0/1.3/1.6 and dark sample. Inspect renders and fix issues.
Formatter/analyzer/full/focused Home/router/vocabulary/IPA/Speaking/auth/session/
localization gates, diff check and report. No commit/push/merge.
