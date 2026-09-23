# Learning Overview Plan

- [x] Create branch from clean main; inspect flow, summary owner and components.
- [x] Record screenshot-derived screen/state contract and data constraints.
- [x] Implement localized learning header, progress and destination layouts.
- [x] Add state/navigation/responsive coverage and inspect rendered samples.
- [x] Run formatter, analyzer, focused tests and diff check; report limitations.

## Verification - September 21, 2026

- New Learn tests with real-font rendering: PASS 18/18, 14s. Forty fixture PNGs
  cover EN/VI, phone/tablet, light/dark and text scale up to 1.6.
- Vocabulary, router, localization and core-cache regression: PASS 153/153, 52s.
- `fvm flutter analyze --no-pub`: PASS, no issues, 31.7s.
- Formatter: three edited Dart files, zero changes; `git diff --check`: PASS.
- Inspected 390/1.0 VI header and lower content, 430/1.3 VI dark cards,
  320/1.6 VI cards and 1024/1.6 VI header/progress. Content wraps and scrolls;
  the current bottom bar or tablet rail remains intact.
- Rendered samples use synthetic test summaries, not new physical/backend
  evidence. No full suite, APK, device interaction, commit, push or merge.

Ignored evidence: `artifacts/ui-review/learning-ui-sep21/`,
`learning-ui-sep21-tests.log`, `learning-ui-sep21-focused.log` and
`learning-ui-sep21-analyze.log` in the same ui-review directory.

## Compact Revision - September 21, 2026

- [x] Use shared mascot beside smaller header copy, compact progress, remove
  history/insight shortcuts and equalize exploration cards by localized content.
- [x] Preserve summary/SWR, six remaining destinations and reduced-motion fallback.
- [x] Verify real native mascot identity across refresh/tab changes, geometry,
  EN/VI and responsive text without fixed content-height expectations.
- [x] Fresh Learn + Vocabulary page tests with captures: PASS 29/29, 8s.
- [x] Fresh Vocabulary/router/localization/cache/shared-mascot selection:
  PASS 166/166, 38s. Analyzer PASS, no issues, 19.3s. Formatter zero changes.

Evidence in `artifacts/ui-review/learning-ui-compact-sep21/`: 31 fixture PNGs,
including the real Rive header. Inspected 390/1.0 VI header/exploration,
320/1.6 VI header/progress, 430/1.3 VI dark exploration and the native mascot
capture. Real-font rendering and default-test-font geometry both pass. Final logs:
`learning-ui-compact-sep21-rendered-final.log`,
`learning-ui-compact-sep21-regression.log`,
`learning-ui-compact-sep21-analyze-final.log` under `artifacts/ui-review/`.

Intermediate regression failures were test-harness problems: a rigid progress
height limit, reduced motion applied to unrelated flashcard fixtures (triggering
an existing AnimatedSize assertion), and a wrapped Learn fixture missed by a
type check (leaving continuous animation during pumpAndSettle). Reduced motion
is now explicit and limited to Learn layout/navigation fixtures; the native
test still executes Rive. The earlier failed/stopped logs are not PASS evidence.
No flashcard production changes or claim of flashcard reduced-motion certification.

No full suite, APK build/install, device/backend operation, commit, push or merge.
Current branch remains `feat/learning-ui-polish`; shared mascot internals and
existing Home/SWR work are untouched.

## Root-Only Navigation Revision

- [x] Inspect shell, nested routes, observers, guarded exits and approved request.
- [x] Limit shell navigation to the five matched tab-root routes.
- [x] Update route regressions to assert nested full-screen behavior and Back.
- [x] Run relevant tests/analyzer/formatter, inspect rendered navigation, diff check.

Verification for the root-only revision:

- Router with captures: PASS 60/60, 32s; 84 fixture images across EN/VI,
  320/360/390/430/1024 widths, large text, and dark mode.
- Router, Home, Vocabulary, core-cache, shared mascot and focused-learning
  regression selection: PASS 241/241, 46s. No full suite was run.
- Analyzer: PASS, no issues, 15.0s. Formatter: five files, zero changes.
  `git diff --check`: PASS.
- Matched top route works for `go`, `push`, query-bearing roots and legacy
  redirects. Multi-level Back hides navigation until root; root tab selection,
  repeated taps, list scroll/state, cache reads and mascot ownership remain
  covered. SRS Stay and Leave confirmations retain their existing behavior.
- Inspected VI word-list renders at 390/1.0 and 1024/1.0, plus Settings at
  320/1.6. No bottom bar/rail or reserved shell gap remains on these nested
  screens. Root return and full-size child geometry are asserted in tests.
- Initial router run failed only because the overlay test expected a BackButton
  on Premium's custom-close page. It now uses system Back; no Premium code changed.

Ignored evidence: `artifacts/ui-review/root-navigation-sep21/`,
`root-navigation-sep21-rendered.log`, `root-navigation-sep21-focused.log`,
`root-navigation-sep21-analyze.log` under `artifacts/ui-review/`.
These are local fixtures, not fresh physical or backend verification. No APK,
device interaction, commit, push, merge or branch switch. Prior Learn edits remain.

## Vocabulary Catalog Revision

- [x] Inspect catalog, list controller, word/status/media widgets and fake coverage.
- [x] Center title, introduce scrolling thin CEFR chips and reference-style cards.
- [x] Add filter/media/geometry/state tests and inspect rendered EN/VI layouts.
- [x] Run focused regression, analyzer/formatter and diff check.

Verification for the catalog revision:

- Catalog default-font tests: PASS 21/21, 15s. Final real-font capture run:
  PASS 21/21, 11s, 20 PNGs across EN/VI, 320/390/430/1024 widths, text scales
  1.0/1.3/1.6 and light/dark samples.
- Router, all Vocabulary, shared mascot, focused-learning surface, core-cache
  and localization selection: PASS 190/190, 1m05s. This is not the full suite.
- Final analyzer: PASS, no issues, 25.9s. Formatter: four Dart files, zero
  changes. Localization generation and `git diff --check`: PASS.
- Inspected final 390/1.0 VI catalog, 320/1.6 VI scrolled cards, 430/1.3 VI
  dark catalog and 1024/1.6 EN catalog. Cards wrap without fixed content heights;
  the 48dp audio controls stay separate from detail navigation. Horizontal chips
  have 8dp gaps and no elevation. C2 is reachable by a horizontal drag.
- Three initial default-font cases exposed AppBar's centered-title collision
  adjustment beside Back. Symmetric trailing space now preserves actual title
  centering, not just the `centerTitle` flag. The geometry assertions remain.
- The retained-list router test now identifies the vertical list by its existing
  PageStorageKey, instead of accidentally selecting the new horizontal filter
  Scrollable. Same-state, same-offset and no-additional-read assertions remain.
- Fixture status/media tests cover missing/unknown server status, unavailable
  audio, failed images, play/stop, and loading/error/retry/empty states. No local
  progress inference or change to search, pagination, SWR or playback ownership.
- Some IPA glyphs appear as missing-glyph boxes in the captured test font; these
  renders are not physical font-fallback certification. No production font or
  server-supplied IPA was changed. Image-success loading was not newly verified
  on a real backend; image placeholders/error handling are fixture-tested.

Ignored evidence under `artifacts/ui-review/`: `vocabulary-catalog-sep21-final/`,
`vocabulary-catalog-sep21-default-font-tests.log`,
`vocabulary-catalog-sep21-rendered-final.log`,
`vocabulary-catalog-sep21-focused-final.log` and
`vocabulary-catalog-sep21-analyze-final.log`. Earlier failed logs are retained,
not relabeled as final passes.

No full suite, APK build/install, device/backend operation, commit, push, merge
or branch switch. Existing Learn and root-only navigation WIP remains intact.

## Vocabulary Detail Revision

- [x] Inspect detail route/data/audio, shared flashcard context and existing tests.
- [x] Restyle only detail summary/context, rename title, keep primary action.
- [x] Extend existing detail widget coverage for actions, collapse and layout.
- [x] Run scoped tests, inspect renders, analyze, format and check diff.

Scoped widget verification: existing `vocabulary_pages_test.dart`, filtered to
`detail polish|actual catalog and practice|rendered vocabulary surfaces`.
Default-font run PASS 20/20 (10s); real-font capture run PASS 20/20 (11s).
The added cases stay in the existing widget-test file. Coverage includes US/UK
play/loading/stop, optional missing data/media, initial error/retry, retained
expanded notes/dialogue through revalidation failure/retry, the actual existing
catalog-to-detail-to-flashcard route, and Back in EN/VI. No review/game writes.

Sixty detail fixture images cover 320/360/390/430/1024 widths, text scales
1.0/1.3/1.6, EN/VI and a dark sample. Inspected final 320/1.6 VI summary with
Back, 390/1.0 VI summary/context, 320/1.6 EN notes and 430/1.6 VI dark dialogue.
Text sections have natural heights, with neutral surfaces and no nested cards,
new shadows/blur or repaint boundaries. Placeholder is explicitly neutral;
real photo/audio delivery, IPA platform fallback and TalkBack need device checks.
No physical, APK or performance claims are made by these fixture renders.

Initial failures were test synchronization: lazy content needed layout after
scrolling and recreation before assertions; `pageBack` also assumed an English
tooltip in VI fixtures. Tests now settle after scrolling and tap the actual
BackButton. Geometry, expansion and navigation assertions were retained.

Evidence under `artifacts/ui-review/`: `vocabulary-detail-sep21/`,
`vocabulary-detail-sep21-default-final.log`,
`vocabulary-detail-sep21-rendered-final-verified.log`, and
`vocabulary-detail-sep21-analyze.log`. Previous failed logs are retained separately.

Final analyzer: PASS, no issues (32.2s). Formatter: three Dart files, zero
changes on final check. `git diff --check`: PASS. Localization generated normally.
Stayed on `feat/learning-ui-polish`; no backend/business/cache/recorder changes,
full suite, APK/profile, device interaction, commit, push or merge.

## Flashcard Flip Revision

- [x] Inspect flashcard/review Cubits, frame, audio, context and existing tests.
- [x] Implement local reversible flip, neutral faces and compact pronunciation.
- [x] Extend focused widget tests for flip/audio/reset/motion/geometry/semantics.
- [x] Run scoped tests, inspect renders, analyzer, formatter and diff check.

Focused selection: existing `flashcard_view_test.dart` and
`vocabulary_pages_test.dart`, name filter
`reveal|card identity|rapid reverse|flip layout|learn-only flashcards|actual catalog and practice|rendered vocabulary surfaces`.
Final default-font PASS 15/15 (4s); capture run PASS 15/15 (9s).
Eight focused flip PNGs cover 320/360/390/430 at text scale 1.6, front/back and
one dark configuration. Existing whole-page captures also regenerated. Inspected
320 front/back, 430 dark back and VI full SRS front at 390/1.0.

The local controller changes side at half of a 250ms Y rotation; sampled transform
X scale is positive before/after the switch, so visible text is not mirrored.
Tests verify repeated flips retain the same state, only one reveal acknowledgement,
no parent rebuild per animation frame, hidden back semantics, independent audio,
rapid reversal and immediate reduced-motion switching. The long back scrolls
inside the fixed card viewport. No raster/FPS claim is made by these widget tests.

Keyed word/index changes dispose any in-flight old flip; face scroll controllers
do not restore a previous card's offset. Next also resets the existing outer page
scroll before advancing. Existing SRS retry uses the same attempt, ratings remain
locked during submit, and the next word starts front at page offset zero. No
repository/Cubit/scoring/session-frame source was changed, and fixture review
writes are not backend writes.

The first expanded-test run exposed two test-harness assumptions: a semantics
handle must close before end-of-test verification, and Material tap/scroll feedback
can schedule frames even with flip motion disabled. Tests now dispose the handle
in finally and inspect the flip controller itself (idle at value 1 immediately).
No animation delay, geometry or business assertion was weakened to address them.

Evidence under `artifacts/ui-review/`: `flashcard-flip-sep21/`,
`flashcard-flip-sep21-rendered.log`, `flashcard-flip-sep21-final-tests.log`, and
`flashcard-flip-sep21-analyze.log`. Manual device checks remain for actual remote
image/audio, TalkBack focus and touch/scroll feel. No full suite, APK/profile,
device interaction, commit, push, merge or branch switch.

Final flip verification: analyzer PASS, no issues (75.0s); formatter four Dart
files, zero changes; `git diff --check` PASS. Localization generation succeeded.
No dependency, cache, logger, repository or session-Cubit diff was introduced.

## Caller-Aware Navigation Revision

- [x] Inspect entry points, session exits, route topology and retained state.
- [x] Record user-approved caller-aware contract and intentional root exceptions.
- [x] Reproduce caller loss and game result destination with focused regressions.
- [x] Change child navigation/result exits without changing guards or business logic.
- [x] Verify router and affected feature tests, rendered result, analyzer and diff.

Verification completed September 21; final log/render review and formatter/diff
closure September 22. No runtime test is relabeled as a fresh September 22 run.

- Reproduction: Home -> game picker -> Back expected `/home`, actually `/learning`.
- Root cause: child/shortcut `go` rebuilt canonical ancestors; shared result
  action always went to Learn. Child entries now push; results pop with a scoped
  no-history fallback. Game result is localized Back to games / Ve tro choi.
- Auth/setup redirects, root-tab switches, invalid-route recovery and active
  session confirmation rules remain intentional exceptions. No manual stack.
- IPA history's URL is unchanged; a direct history URL now includes detail below
  it. The uncached route fixture observes both detail/history reads; this is not
  a claim of request coalescing. Existing repository/cache policy is unchanged.
- Focused router, Vocabulary pages, IPA widget directory and Home file:
  **243/243 PASS**, 53s. Includes actual game completions from Home/Learn/direct
  URL, topic preservation, history round-trip, flashcard completion back to detail,
  retained progress filters, direct versus Settings password entry, IPA return
  and bookmark refresh, Home Rive lifecycle, root-only navigation and exit guards.
- Capture-enabled game completion selection: **3/3 PASS**, 8s; three 390dp VI
  fixture images. Inspected `game-result-home.png`: localized result action is
  visible, no overlapping labels or shell navigation. Synthetic fixture receipts
  are not physical game writes, real XP or backend/runtime evidence.
- `fvm flutter analyze`: **PASS, no issues**, 71.4s. Normal dependency resolution
  reported newer packages but did not change dependency files.
- Final formatter check: 23 Dart files, zero changes. `git diff --check`: PASS.
- Initial new tests needed the existing fixture's example ID, read-only permission
  fake, lazy-list scrolling, and a locale-independent BackButton finder. Existing
  IPA assertions expecting go's routeInformationProvider URL now check active
  router state plus rendered destinations and Back; no production workaround.

Evidence in ignored `artifacts/ui-review/`: `caller-navigation-sep21-reproduction.log`,
`caller-navigation-sep21-final-focused.log`, `caller-navigation-sep21-rendered.log`,
`caller-navigation-sep21-analyze.log`, and `caller-navigation-sep21/` captures.
Earlier failed development runs are retained, not counted as passes.

Remains on `feat/learning-ui-polish`; existing UI WIP preserved. No full suite,
APK/profile, device/backend interaction, source-of-truth change, commit, push,
merge or branch switch. Log completion was checked on continuation; no matching
test/analyze runner remains active. Physical Back gestures/audio continuity have
not been newly verified on a device.

## Progress And Detail Touch Revision (September 22)

- [x] Inspect progress query/state/paging, catalog style, detail expansion and routes.
- [x] Record the user-approved presentation contract and unchanged behavior.
- [x] Implement single-row filters, progress cards and locally quiet expanders.
- [x] Add focused interaction, responsive and pressed-effect regression tests.
- [x] Inspect rendered evidence; run focused tests, analyzer, formatter/diff.

Presentation is implemented without changing query, paging, cache, repository,
SRS or routing logic. Existing word sizing/status badges are now shared by catalog
and progress; no new backend fields, inferred progress or per-row detail reads.
Detail's local Theme disables only splash/pressed highlight, preserving focus
feedback and the existing ExpansionTile state/semantics.

Scoped Vocabulary progress/catalog/pages plus router files: **130/130 PASS**,
47s. Real-font progress/detail render and pressed-pixel selection: **25/25 PASS**,
15s. Final progress fixture was improved to include the real Back affordance;
that complete file reran with captures: **14/14 PASS**, 8s.

Tests cover one-row chip geometry/48dp targets, last-chip reachability, unchanged
status/due queries, duplicate selection, caller/state preservation, loading,
empty/retry/refresh, retained cards after load-more failure, server-provided
statuses/dates and naturally growing content. Press-and-hold produces identical
pixels before release on both detail expanders; Enter still toggles via focus.
The initial focus assertion read a nullable external FocusNode rather than the
actual inherited node. The harness was corrected; no production workaround.

84 PNGs in ignored `artifacts/ui-review/vocabulary-progress-sep22/`: 24 progress
and 60 detail views. Inspected 390/1.0 VI, 320/1.6 VI including Back, 430/1.6 dark
progress and 390/1.0 VI expanded detail. These are fixtures, not physical/backend
evidence. No full suite, APK/profile, device/backend interaction or commit/push/
merge. Existing WIP remains on `feat/learning-ui-polish`.

Final analyzer: **PASS, no issues**, 11.3s. An initial unused private badge `key`
warning was fixed by removing that now-unused constructor parameter. Final
Vocabulary progress/catalog/pages rerun: **61/61 PASS**, 18s. Formatter five Dart
files: zero changes; final `git diff --check`: PASS (existing LF/CRLF notices
only). No dependency, core/cache, domain, repository or Cubit diff was introduced.
Physical touch/scroll feel and TalkBack have not been newly checked on a device.
