# Seasonal Home 2.0

## Approved Journey

The supplied feature prompt and additional entry-point requirements approve:
Home seasonal Today Plan -> floating palette button -> dedicated full-screen
personalization -> swipe/tap four seasonal previews -> Apply -> Home. Back
discards draft selection. No image uploads, weather/location or new backend API.
The current branch is retained; no commit/push or release/device operations.

## Screens and State Contract

- Home retains its compact pinned greeting. A single integrated seasonal Today
  Plan hero scrolls with the existing scrollable. Its palette button reserves a
  48 dp target and scrolls with the scene; Home has no horizontal theme gesture.
- Compact vocabulary-scoped streak, XP and mastered count follow the Hero.
  Existing vocabulary/learning routes remain intact; no global XP is invented.
- Personalization reuses the real Hero presentation with read-only plan data,
  no CTA navigation or fetching in preview. Four finite snapping pages, season
  selection semantics and an accessible bottom Apply action. Each preview can
  scroll vertically on short/large-text screens without moving the bottom action.
- Draft is local to the page. Apply performs one guarded local write, then
  updates the account-bound visual Cubit and returns. Failed writes preserve the
  draft and previous selection, reporting via the shared banner. Selecting the
  saved season avoids writes. Leaving mid-write cannot apply a different account.
- Local SharedPreferences are keyed by account identity. Invalid/missing/read
  failure falls back to Summer. No theme is shown from a prior account. Pending
  reads cannot overwrite a later Apply; disposed owners ignore late results.
- Today Plan keeps its authoritative Cubit, deduplication and route behavior.
  No plan/stat refresh is triggered by entering, previewing or applying themes.
  Cached data remains during refresh; first loads skeletonize fields, not art.
- Empty/completed/error/missing-plan views retain honest copy and actionable
  personalization. Preview remains available without plan data.

## Visual and Performance Decisions

Generate four local bitmap scenes from one consistent study-room composition.
No random remote imagery. Artwork is decorative and excluded from semantics;
UI copy remains live Flutter text. Reserve a quiet region for copy and use a
localized scrim only where needed. The small palette button uses a translucent
fill without blur. Decode to bounded physical widths and use the standard asset
image cache. Lazy carousel loads adjacent scenes, not four full-resolution images.

Optional mascot reactions and ambient particles are deferred in this iteration;
the four scenes prioritize a coherent, uncluttered study environment. No
perpetual ticker, parallax, blur or full
screen animation. Native page snapping and brief explicit transitions respect
reduced motion. Frame timing requires device profiling and will not be claimed.

## Verification Plan

1. Inspect data/navigation/preferences/assets and preserve existing behavior.
2. Add account-local seasonal storage/Cubit and generated artwork integration.
3. Reuse Hero presentation, reorder Home and add dedicated preview route.
4. Test persistence, corrupt values, accounts, pending/error writes and cancel;
   widget states, CTA data, scroll/Back, carousel, no-refetch and accessibility.
5. Format and scoped tests while iterating; render all seasons and narrow/large
   text. Run analyzer and one final full suite per the explicit feature prompt.
6. Report assets, measured checks and unmeasured runtime limits.

No suitable installed Superpowers/UI specialist skill is available. Repository
product/design/component contracts and the user's approved specification apply.

## Implementation Findings

- Home return callbacks may run after the pushed route future completes. Consume
  the personalization return explicitly; subsequent learning exits still refresh.
- Apply during a carousel animation saves the explicitly tapped season, not an
  intermediate page. User swipes take control of selection.
- Descriptive preview content scrolls on narrow screens and large text. Back and
  the bottom Apply area stay reachable.
- An active success banner exposed a host-replacement race at session expiry.
  Notification synchronization is deferred during frame build/disposal, covered
  by host replacement and authenticated-route tests.
- The header PRO action is constrained so long localized labels wrap next to the
  notification button on narrow screens with increased text size.
