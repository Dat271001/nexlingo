# Home Layered Hero

Approved scope: user prompt d40fd645 and explicit approval to reuse
`assets/images/home_background.png`. Current branch/worktree retained.
No installed Superpowers or suitable UI specialist skill is available; use the
repository product/UX rules and implemented components.

## Journey And Contract

Home -> existing due review or Learn CTA; recommendation -> due review or the
existing generic Speaking entry; search -> searchable vocabulary catalog; Pro ->
existing Premium. Child routes preserve caller through push, tab changes remain
go. No new navigation architecture or API reads. Entire Home scrolls, superseding
the previous fixed brand/Pro header. Bottom navigation remains shell-owned.

Header shows session identity with a neutral avatar fallback; no email fallback
or fake user. Notification service/count is unavailable: retain disabled icon
with existing localized explanation, no badge. No global search service exists:
use vocabulary search and label it accordingly. No Today Plan or lesson-roadmap
data exists in Home: only render vocabulary aggregate mastery with its explicit
label, never relabel it as today's plan completion. Keep existing due-vs-Speaking
presentation choice, not a new mobile recommendation engine.

## Layout And States

- Image extends behind safe-area/header and one translucent learning card. Use
  cover without distortion, bounded decode dimensions, no blur/shadow. Hero
  minimum height follows viewport, grows naturally for text. Small mascot stays
  outside title/subtitle/CTA rectangles with the same lifecycle-owned controller.
- Foreground surface overlaps the image by 32dp, rounded 28dp top corners, no
  outer card/border. Readable width constrained, one scroll viewport.
- Reuse section header, skeleton, notices, primary button, feature cards and
  current tokens. Keep theme-aware dark surfaces; subdued illustration in dark.
- Initial missing data: local skeletons; cached data remains visible. Failures:
  scoped retry only, unaffected content/CTA remain. Zero due: positive existing
  clear-queue copy, not a numeric zero card. Missing/inconsistent mastery: no bar.
- Accessible controls >=48dp, long names wrap, EN/VI, 320-600+ and text 1.6.
  No network image/avatar assumption; broken optional avatar falls back.

## Plan

1. Implement local Home composition/tokens and localized header labels.
2. Adapt focused tests to new scrolling geometry without removing responsive or
   Rive lifecycle coverage; test genuine identity, safe areas, asset, progress,
   section loading/errors and navigation.
3. Format, analyze, focused Home tests, fixture screenshot review and diff check.
   No full suite, APK/profile/device performance tests, backend changes or git
   commit/push/merge. Record actual results and remaining manual QA.

No blocking product unknowns; unsupported Today Plan/notifications remain absent.

## Approved Follow-Up: Fixed Background And Compact Shortcuts

The user's September 28 follow-up supersedes the scrolling-image geometry:
the illustration stays fixed in the viewport while all Home content scrolls.
Compact the learning card with smaller theme typography and a trailing,
content-width CTA (retain a 48dp touch target). Place a translucent rounded
shortcut surface above the lower For you sheet, containing vocabulary, sounds,
speaking and games. Use white circular icon surfaces and neutral dark labels in
light mode; preserve theme contrast in dark mode. Move existing shortcuts rather
than duplicating them. Prefer four columns; wrap to two when localized text or
accessibility scaling needs more room. All destinations and data states remain
unchanged. No new product unknowns.

Plan: update only Home composition/tokens/short labels, assert background stays
fixed during scroll and CTA/shortcut geometry, then format/analyze, run focused
Home/navigation tests and inspect fresh mobile/dark fixture screenshots.

## Second Approved Follow-Up

User requests a near-square, right-aligned learning card; lower For you sheet;
tighter margins/spacing and smaller corner radii; more transparent shortcuts
with fully opaque white icon circles and smaller neutral icons. Remove header
search, retain the unavailable-notification tooltip with a light circular
background and neutral foreground. Vocabulary search remains available inside
the existing vocabulary destination. Keep dark-mode contrast and all data,
retry, CTA and shortcut navigation behavior. No new business behavior.

Use a content-growing minimum aspect ratio (1.12), 300dp maximum learning-card
width, 12dp page margins/card radii, 74% minimum hero region and 48% shortcut
surface opacity. Icon circles and touch targets stay 48dp; icons shrink to 20dp.
Update geometry/style tests, retain responsive matrix and review fresh renders.

Verification: 84 Home tests and 6 focused Home router tests passed. Removed only
the obsolete header-search navigation case; vocabulary shortcut coverage and
the full responsive matrix remain. Assertions cover trailing card geometry,
notification disabled styling, smaller icons and opaque icon circles over the
48% surface. Reviewed 390dp, 320dp, large-text and dark captures under
artifacts/ui-review/home-compact-card-2026-09-28/. Analyzer reports no issues;
format and diff checks pass. Device status-bar/font/gesture QA remains manual.

## Initial Implementation And Verification

- Implemented the single scroll, illustrated header, translucent mastery card,
  32dp image/sheet overlap, recommendation, responsive statistics and existing
  quick actions. Pro remains available beside the For you heading. No new API,
  unread count, roadmap or recommendation model was introduced.
- Reused AppSectionHeader, NexLingoPrimaryButton, NexLingoSkeleton,
  NexLingoNotice, existing feature surfaces and the lifecycle-owned mascot.
  Home-specific layout helpers remain private to Home rather than adding a
  second generic card system. Home geometry/opacity tokens live in AppMetrics.
- Home widget tests: 84 passed, including the retained EN/VI responsive matrix,
  real Rive lifecycle, 600dp coverage, notch-safe header, cached refresh,
  authoritative progress, section failures/retry and CTA navigation.
- Focused Home router tests: 6 passed, including Premium return/scroll retention
  and real learning destinations. Flutter analyze: no issues. Dart formatting
  and git diff --check passed; Git only reported repository line-ending notices.
- Rendered fixtures reviewed at 320dp (1.0/1.6), 390dp, 600dp and dark large text.
  Evidence: artifacts/ui-review/home-layered-2026-09-28/. Hero/card spacing was
  compacted after the first review. Large text grows the hero and remains
  scrollable; the short 320x568 viewport cannot show the entire hero at 1.6.
  Captures use the fixture's Roboto font, not a claim of exact device font parity.
- Logs: artifacts/ui-review/home-layered-tests.log,
  home-layered-routes.log and home-layered-analyze.log in the same directory.
- Remaining manual QA: device status-bar contrast/insets, real avatar loading,
  Android/iOS gesture navigation, pull-to-refresh and font rendering. No APK,
  full suite, profile or device performance test was run. No commits or pushes.

## Follow-Up Verification

- Background now lives outside the scroll viewport's content; all foreground
  content still shares one scroll. The hero region targets at least 62% of the
  available viewport, growing for content, placing For you below the shortcuts.
  Removed the old image/sheet overlap token because the image is now fixed.
- Smaller title/supporting text use existing typography tokens. The CTA is
  content-width, trailing, with a 48dp minimum target. Shortcuts reuse the four
  existing push destinations, not new actions; the old duplicate grid is gone.
- 85 Home tests and 6 focused Home router tests passed. The responsive matrix
  now asserts a fixed background rectangle after scrolling, usable final stats,
  and shortcut text fit. Added compact CTA, four-column VI shortcuts, themed
  circle colors and lower sheet geometry checks. Analyzer: no issues.
- Reviewed fresh 390dp and 320dp VI screenshots, 320dp large-text shortcuts and
  dark large-text Home. Captures: artifacts/ui-review/home-fixed-background-2026-09-28/.
  Logs use the home-fixed-background- prefix in artifacts/ui-review/.
- Device status-bar/gesture/font QA remains manual. No business logic, backend,
  full-suite, APK/profile runs or git publication changes.
