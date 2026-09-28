# Premium Blue Visual Revamp

## Approved Direction And Boundary

The September 27 user brief approves a theme-first, mobile-only visual revamp.
Current branch/worktree is retained, including Google OAuth and earlier UI work.
No installed Superpowers or UI specialist skill is available; repository product,
UX, component, architecture and responsive rules govern this implementation.

Neutral content, restrained semantic blue, compact type, flat borders and a
shared edge-to-edge overlapping sheet replace unrelated local treatments. Sheets
are page bands, not floating cards containing more cards. Existing imagery and
mascot are reused; no new asset, font, plugin or backend dependency is needed.

The reference numbers, roadmap weeks, daily minutes and recommendations are
illustrative, not new data contracts. Home keeps the requested fixed NexLingo /
Premium / notification header and existing recommendation/continue destinations.
Progress continues to label its actual vocabulary metric, not an invented CEFR
roadmap. Premium preserves the current branch's offers and callbacks, without
claiming that this visual task implements payment or entitlement.

## Journey And Screen Contracts

| Screens / journey | Purpose and primary action | Retained state / exits | Visual decision |
| --- | --- | --- | --- |
| Login/Register -> existing resolver | Authenticate or register | Validation, keyboard, OAuth cancel/error, duplicate guards, secure session | Theme-driven compact neutral forms; no flow edits |
| Home -> Learn/Review/Practice | Continue supported learning | Independent summary/stats, retained SWR, retry, fixed header | Soft hero with existing single mascot; white sheet prioritizes recommendation and shortcuts; quiet metrics |
| Learn/catalog/detail -> study/game | Find/read/practice real vocabulary | Search/filter/paging/audio/flip/SRS, caller Back, instant game feedback | Light rows, neutral sections; first-read list skeletons |
| Progress -> vocabulary/IPA/history | Inspect real progress | Missing metrics, independent failures, refresh | Actual summary above a white sheet, overview and compact destination rows |
| IPA overview -> library/detail/practice | Select a supported sound/activity | Bookmark/audio/recording/score/permission flows | Shared layered overview and predictable list skeletons; learning controls preserved |
| Speaking -> session/report | Existing conversation and feedback | Recorder/player/SSE/retry/recovery/exit | Neutral interaction surfaces; report summary above shared sheet |
| Profile -> Settings/security/logout | Identity and account actions | Cached identity, failure notice, dialogs, real caller Back | Soft identity header; divided rows in one unframed white sheet |
| Settings | Theme/language/security | Current cubits/preferences/actions | White grouped surface, subdued labels and dividers |
| Placement -> result -> existing next step | Complete backend-scored setup | All question/recording/submit/resume/error state | Neutral answers with semantic selection; layered result only |
| Premium -> existing offer callback | Inspect/select the same offer | Selected plan, close/support/upgrade callbacks | Soft blue heading and natural-height white sheet; no commerce changes |

## State And Accessibility Rules

- Initial predictable content: shared skeleton shapes, one subtle color animation
  per region; no shader/blur. Reduced motion, hidden routes/TickerMode and app
  background pause animation. No additional data requests or loading delay.
- Cached/SWR: retain content; existing small refresh indicators remain. Never
  replace valid content with skeletons. Action spinners remain on actions.
- Empty/error: existing localized notice and retry paths; no invented metrics.
- Success/selection: text/icon accompanies semantic color. New blue70/white
  combination must pass contrast; adjust the suggested shade if needed.
- Header height follows content, not a fixed viewport. Sheets own no scrolling
  or state. Existing lazy lists stay lazy. Text scaling and wrapping remain.
- Keep 48dp actions, SafeArea, keyboard handling, route stacks and mascot identity.

## Implementation Plan

- [x] Read product/design contracts and inspect current shared/feature UI.
- [x] Update palette, semantic roles, typography and Material component themes.
- [x] Add shared layered content and lightweight skeleton primitives with tests.
- [x] Migrate major compositions; use shared tokens across secondary screens.
- [x] Verify formatter/analyzer, relevant existing tests and rendered samples.
- [x] Record coverage and remaining manual QA; no full suite/APK/profile/device.

No unresolved product decision is implemented. User-approved existing actions and
data are the boundary; this spec only resolves presentation details from the brief.

## Verification Outcome

Analyzer is clean; 37 affected Dart files format without changes and diff-check
passes. Successful focused selections: feature flows 404/404, shared/theme/main
screens/router/fast-boot/IPA 367/367, Speaking/short IPA loading 17/17, and shared
sheet/skeleton lifecycle 12/12. These runs overlap and are not summed as unique
tests. Real-Rive layout/lifecycle tests remain enabled; no full suite/build/device.

Rendered samples were inspected for Home, Profile, Progress, Premium, placement
result, Speaking report, Register/keyboard inset, Login, IPA, Learn explore and
skeleton. Native keyboard/accessibility, full device/theme/locale state matrix
and live external/service flows remain manual QA, not claimed certification.

Evidence and remaining checks:
[review report](../../../artifacts/ui-review/premium-blue-design-system-2026-09-27.md).
