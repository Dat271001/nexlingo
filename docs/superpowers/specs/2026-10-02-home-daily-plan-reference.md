# Home Daily Plan Reference

## Approved Direction

User supplied a mobile reference and requested a fast Home presentation update,
with appropriate temporary content where APIs are missing. No backend, routing
semantics, dependencies, build or analyzer changes. No installed Superpowers or
UI specialist skill applies; use repository UX/design/component rules.

## Screen Contract

Home remains the authenticated learning hub. Use a white, content-sized scroll
layout: real identity/time-of-day greeting/date, a primary-blue daily activity
card, vocabulary continuation, horizontal recommendation cards, then compact
real statistics. Replace the old viewport-sized hero and shortcut panel.

Primary action opens due review when due words exist, otherwise Learn. Continue
opens the existing vocabulary catalog. Recommendations retain vocabulary,
pronunciation, Speaking and games entry points; progress and Pro retain existing
routes. Notification remains unavailable without a fake unread badge.

Only existing vocabulary summary/stats and authenticated identity are used.
No extra reads. Due count is labeled as words to review; aggregate mastery is
labeled as vocabulary progress. Do not invent minutes, lessons, modules, roadmap
completion, suggested phonemes or daily-goal completion. Use generic learning
copy when data is absent. The daily card's circular icon is not a progress gauge.

## States And Implementation

1. Retain current refresh, lifecycle and route-return Cubit ownership.
2. Reuse card, section heading, skeleton, notice and existing visual tokens;
   add only Home-specific geometry tokens and localized EN/VI copy.
3. Keep cached data visible, section retries, zero-due fallback and optional
   metrics. Use SafeArea, natural text heights, wrapping and constrained width.
   Recommendation cards use equal natural height across four bounded items.
4. Format, regenerate localization and check diff. No build/analyze or device
   run; rendered correctness and integration remain unverified in this pass.

The supplied reference approves visual direction. No blocking business unknown
is introduced because unavailable information is not represented as real data.

## Outcome

Implemented in Home using the existing summary/stats Cubit without new API
requests. Added localizable time-of-day greeting and daily activity copy, real
avatar/initial fallback, aggregate vocabulary mastery, four equal-height
horizontal destination cards and unframed XP/streak metrics. Notification has
no fabricated badge; missing minutes/module/phoneme data is not displayed.

Ran localization generation, Dart formatter and scoped diff whitespace check.
No build, analyze, tests, native/device run or rendered review was performed.
Existing historical Home geometry/mascot tests target the previous design and
will need alignment before the next test verification pass.

## Compact Card Follow-Up

User requested rounder, lightly elevated and smaller cards. Daily activity uses
28dp corners/elevation 2 and 16dp padding; its smaller status icon and Start CTA
share a row at normal text sizes, with a large-text stacking fallback. Continue
and suggestion cards reuse the featured shared surface (20dp/elevation 2).
Suggestions shrink to 180-220dp with smaller icons, copy and gaps; equal natural
heights and horizontal scrolling remain. No data or navigation changes.
Formatter and scoped diff check only; no build, analyzer, tests or rendered QA.
