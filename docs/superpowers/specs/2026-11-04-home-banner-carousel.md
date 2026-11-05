# Home Suggestion Banners

User approves replacing Home suggestion tiles with illustrated, swipeable banners
and page indicators, with full-width carousel viewport outside Home side padding.
Keep Today Plan primary, Continue hidden, and class/rhythm sections unchanged.

Reuse the four existing destinations: vocabulary review/catalog (server due count),
AI speaking catalog, IPA catalog, vocabulary games. Start at AI speaking with
adjacent previews. Explore more selects the existing Practice root. No invented
offers, entitlement claims, recommendation ranking, API or persistent state.

Four bundled generated transparent bitmap illustrations over tinted backgrounds;
all copy/CTA remain localized Flutter widgets. Use gentle blue, mint, periwinkle
and pale yellow. Live theme colors protect contrast; large-text mode gives copy
more width and reduces art contrast. Normal-size art occupies a separate right
region without cropping. Text measurement chooses a stable shared banner height.
Native PageView with snapping, no auto-play/timer and reduced-motion support.
Restore current page across snapshot rebuilds.
Safe-area-adjusted heading; carousel reaches actual viewport edges, no overflow
hack or negative padding. Avatar/notification/routing behavior unchanged.

Journey: Home -> swipe/dot -> banner CTA -> existing destination -> Home same
carousel page; Explore more -> Practice selected tab. During initial loading,
non-numeric banner content is available without fabricated counts. Warm refresh
updates vocabulary caption/destination only. Image error retains solid readable
background, no network request. Double taps cannot push duplicate routes.

No applicable installed specialist/Superpowers skill; repository UX and design
rules govern implementation. Explicit reference approves presentation scope.

Plan: inspect shared layout/routes/tests -> generate assets -> isolate full-width
carousel -> responsive/accessible banner widgets -> localized copy -> tests,
analyzer and render review at phone/tablet, large text and dark theme.

## Verification

### Current Override: Field-Only Loading And Equal Dots

The user's correction supersedes the full-region skeleton below. Remove
HomeOverviewSkeleton and keep the real Home layout mounted from the first frame.
Existing plan progress and rhythm values use small skeletons only when data is
missing; class artwork and heading stay visible while missing metadata uses small
lines. Class detail stays disabled until its ID arrives; See all remains available.
Previously loaded values remain visible during refresh, using existing in-memory
state only, not an invented persistent cache. Error and empty handling unchanged.
All three indicator dots stay 7x7 circles; only color marks selection. Tighten
centres to 24dp with 48dp vertical targets as explicitly requested.

Verification: 176 Home/classroom/coordinator tests and 18 router Home tests passed;
scoped analyzer clean. Nine focused loading/carousel cases also passed with renders.
Reviewed `artifacts/ui-review/home-field-loading/home-field-only-loading.png` and
phone banner renders: artwork/labels remain visible, equal 7dp round dots are 24dp
apart, and only missing data fields pulse. Warm-refresh tests preserve existing
values. Logs: `artifacts/home-field-full-tests.log`,
`artifacts/home-field-router-tests.log`, `artifacts/home-field-analyze.log`.
No native-device run performed.

### Three Banners And Coordinated Loading

Latest explicit request removes the games promotion (games remain in Practice),
reduces vertical card padding from 16 to 8dp, and aligns label/title/description/
action slots across the three remaining banners at one measured natural height.
Circular paging now uses three logical items. No fixed height clips large text.

Cold Home uses one shared skeleton region for plan, rhythm, optional classrooms
and suggestions until the existing HomeOverview snapshot is ready. Classrooms
already participate in that coordinator; no new requests or backend rules are
introduced. Warm refresh retains visible data, failures retain existing banner
handling and empty classes disappear only when the full snapshot is revealed.
The class card stays tappable, with its circular arrow decoration removed.

Plan: compact shared text slots/remove games -> coordinated skeleton -> remove
class arrow -> delayed-class regression, layout/render review, analyzer/tests.
Verified: 176 Home/classroom/coordinator tests covered. Initial combined run had
173 passes and three legacy-loading assertions; after updating those assertions
to the new skeleton contract, the three targeted reruns passed. Router Home group
passed all 18 tests. Scoped analyzer clean; formatter and diff whitespace check
passed. Reviewed phone renders for aligned speaking/IPA banners and coordinated
loading, with carousel layout tests covering tablet, dark and large text.
Evidence: `artifacts/home-three-full-tests.log`,
`artifacts/home-three-loading-tests.log`, `artifacts/home-three-router-tests.log`,
`artifacts/home-three-analyze.log`, `artifacts/ui-review/home-three-banners/`.

### Approved Compact Loop Follow-Up

The user requested shorter/narrower banners, larger centre card, shorter side
previews, perpetual wrapping and closer indicators. Keep the existing journey,
four generated assets, live counts and all destination/error states unchanged.
Use 84% phone viewport and 520dp tablet pages. Reduce content padding/gaps and
visual CTA height to 36dp while preserving its padded touch target. Copy/illustration
remain separate left/right regions, with large-text layout adapting naturally.
Scale side cards vertically to 86%, interpolating continuously with page offset.
Repeat logical items using a lazy PageView; rebase the physical index only at
scroll end to maintain both directions indefinitely without unbounded offsets.
Dots select the nearest equivalent page, use 32x48dp targets (explicit density
request) and an active pill rather than color alone. No timer/autoplay added.

Plan: compact content -> loop and scale transition -> regression tests for both
wrap directions, indicators, route return and height -> analyzer and render review.
Follow-up verified: 164 Home tests and 18 router Home tests pass. The interaction
test exercises eight swipes in each direction (two complete cycles), centre/side
scale, compact height, 84% viewport, indicator spacing and route return. Scoped
analyzer reports no issues. Phone/tablet and large-text/dark renders were reviewed
in `artifacts/ui-review/home-carousel-compact/`. Logs are
`artifacts/home-carousel-compact-full-tests.log`,
`artifacts/home-carousel-compact-router-tests.log` and
`artifacts/home-carousel-compact-analyze.log`. No native-device run performed.

### Initial Implementation Verification

- Dart formatter: five scoped Dart files unchanged after formatting.
- Flutter analyzer: five scoped presentation/test files, no issues.
- Home page suite: 164 passing tests, including full-width viewport, swipe,
  indicators, stable height, route return/selection and Practice-tab navigation.
- Router Home group: 18 passing tests with real feature destinations.
- Rendered widget-test images reviewed for all four banner artworks at 390dp,
  tablet at 768dp, 320dp/200% text and dark theme/160% text. Additional Home
  layout tests cover English/Vietnamese and widths through 1024dp.
- Evidence: `artifacts/home-carousel-tests.log`,
  `artifacts/home-carousel-router-tests.log`,
  `artifacts/home-carousel-analyze.log`, and
  `artifacts/ui-review/home-carousel-2026-11-04/`.
- No native device run or release build performed for this presentation change.
