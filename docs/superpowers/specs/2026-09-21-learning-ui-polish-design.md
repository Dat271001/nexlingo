# Learning Overview Visual Polish

Approved visual direction: the user's September 21 reference screenshot and
request for a quick implementation on a new branch. Created
`feat/learning-ui-polish` from clean main `1a63024`. No applicable installed
Superpowers/UI specialist skill; repository product and design rules apply.

## Screen Contract

Learn tab -> inspect vocabulary overview -> choose words, due review, games,
topics, flashcards or existing progress/history. Keep current route ownership,
Back behavior, full-screen study exits, summary-only read and SWR refresh logic.

Header uses the existing supplied robot PNG (static, bounded decode) with the
reference's greeting and supportive copy. Three horizontal mode cards have
colored icon blocks; two exploration cards wrap or stack; the bottom accent
row opens existing vocabulary progress. History remains an icon action beside
the study-modes heading. The shell/bottom navigation is unchanged.

The API's total/mastered counters are overall vocabulary data, NOT today's goal.
Label the progress tool Vocabulary progress and calculate only its display ratio
when total > 0 and 0 <= mastered <= total. No fabricated 12/20 goal, daily word
count, unlock, XP or card-management feature. Flashcards remain view/practice.

## States And Layout

- Loading: compact progress feedback; navigation stays usable.
- Missing/invalid summary: neutral unavailable copy, no made-up zero/percentage.
- Empty catalog: introductory progress copy; existing catalog entries remain.
- Error/retry: existing notice and explicit force refresh; retained data stays.
- Success: returned total/mastered/due only; zero-due action keeps existing route.
- Narrow/large text: stack header, progress and mode content; exploration becomes
  one column. No fixed text heights, clipping, intrinsic layout or animation.
- EN/VI, dark/light, safe areas and 48dp actions retain existing theme tokens.

No backend, repository, cache, auth, mascot engine, dependencies or product rules
change. Verify navigation, state/ratio mapping, read guards, responsive renders,
analyzer and focused tests. No full suite, APK, profiling or account mutation.

## Approved Compact Revision

The user's follow-up supersedes the larger screenshot-derived composition:
keep smaller title/subtitle and the shared NexLingoMascot in one row, including
narrow/large-text layouts. Remove the speech bubble, Learn history shortcut and
bottom insight strip. Progress keeps the same authoritative ratio but uses a
smaller ring and one description beside it. Existing progress/history routes
remain available outside this page; repositories and SWR ownership do not change.

Use the existing mascot component's native loading, fallback, reduced-motion and
route lifecycle behavior without changing its implementation. Exploration cards
share width/height measured from both localized contents at the actual text scale;
stack as before when space is tight. Four small text measurements for this bounded
pair avoid intrinsic layout and arbitrary fixed card heights. Add equal-geometry,
compact-header, removed-action and real mascot identity/lifecycle regression checks.

## Approved Root-Only Navigation Revision

The latest request replaces the September 19 policy of keeping navigation on
catalog/detail/selection screens. Only Home, Learn, Practice, Progress and Profile
roots show bottom navigation (or the tablet rail). All deeper routes, including
Speaking selection and Settings, hide the shell navigation without reserving space.

Keep existing nested navigators, route observers, branch state, auth redirects,
aliases, audio ownership and feature PopScope confirmations. The shell builder
uses the matched top GoRoute, including imperative pushes, to decide visibility;
no path-prefix guessing, manual back stack or route remount is introduced.
Back remains available at every level and restores the owning tab navigation
only after returning to its root. Root query parameters do not hide the tabs.

Verify go/push/pop, cross-area shortcuts, aliases, multi-level Back, SWR retained
list state, root tab switching/repeated taps, SRS confirmation, Speaking selection,
IPA and Profile subroutes. Render compact/tablet nested screens and root returns.
No backend, business, source-of-truth, subscription or mascot runtime changes.

## Approved Vocabulary Catalog Revision

Center the catalog/topic AppBar title. Replace wrapped CEFR buttons with one
horizontal scroll row: All/A1..C2, 8dp gaps, faint selected blue/check, thin neutral
outlines, no shadows. Use native single-selection chips, roughly 36-40dp visual
height at default text size with accessible padded tap targets; grow for text scale.
Existing debounce, server-side filter, pagination, stale-response and cache rules
remain owned by VocabularyListCubit. No local filtering or new data calls.

Restyle VocabularyWordTile as an opaque rounded card with an actual image or
neutral placeholder, word, optional IPA/definition, CEFR badge and returned
progress-status badge. Audio remains a separate circular 48dp control using the
same player/loading/stop/unavailable behavior; card opens the same detail route.
Learning/reviewing colors only decorate server status. Missing status is omitted;
unknown retains its localized neutral label. No hardcoded screenshot vocabulary.

Use the existing theme/radii, solid pale page background, no shadow/blur/intrinsic
layout. Media is bounded and cached. Long text wraps; small/large-text cards move
metadata below the media/title row instead of narrowing it until clipped.
Verify horizontal reachability through C2, search/filter identity, independent
audio/detail taps, all statuses, missing/broken image/audio, loading/empty/error,
EN/VI, dark/light and 320dp/1.6; render and inspect. No backend or learning writes.

## Approved Vocabulary Detail Revision

User-approved September 21 request: catalog -> word detail -> existing single-word
flashcard practice -> Back. Rename the localized AppBar to Vocabulary detail /
Chi tiet tu vung. Keep the same route, detail/audio Cubits, SWR reload, word ID,
practice query and server-provided progress. No business unknown blocks this UI.

Use an unframed image-first summary, neutral image fallback, word/IPA, CEFR/status
badges, meaning, compact US/UK controls and the existing primary practice action.
Context uses 16dp padding, 20-24dp section gaps and 16-20dp corners: example card,
compact noninteractive phrase rows, collapsible notes and dialogue. Notes and
dialogue retain independent expansion state through data rebuilds and navigation;
speaker labels use returned speaker names, never fabricate A/B for missing names.
No example audio exists in the current domain model, so no audio action is added.

Existing flashcard context presentation stays unchanged. Applicable states:
initial loading/error/retry, retained data on revalidation failure, optional
missing media/context/status, playing/loading/unavailable audio, collapsed and
expanded context, long text, small screens, EN/VI, dark mode and large text.
No fixed text heights, blur, gradients, shadows or new repaint boundaries.
Verify only scoped Vocabulary widget tests (with rendered evidence where practical),
analyzer, formatting and diff check; no full suite, APK, profile or device activity.

## Approved Flashcard Flip Revision

User-approved task: existing catalog/detail -> flashcard or due SRS session ->
recall front -> tap to reveal -> optional repeated flips -> existing Next/rating
-> next word starts on front. Keep the session frame, close confirmation, progress,
audio owner, reveal acknowledgement, submission/retry and backend scoring intact.
Front has image (neutral fallback), word, IPA, compact US/UK and localized hint.
Back has word/meaning and existing contextual content; no duplicate outside card.

FlashcardView alone owns a 250ms AnimationController. RotationY changes visible
side at halfway with counter-rotation for readable back text. Preserve the session
`revealed` acknowledgement as a one-time eligibility event, not visible-side state.
Subsequent flips never call reveal again. Key by word ID and index so even a repeated
ID in a later session position starts front without an old-side frame.

A bounded card viewport (360-560dp, responsive to available screen height) keeps
both faces and controls stable. Each face scrolls if content/text scale exceeds
that viewport; this intentional inner scroll handles long content without oversized
empty fronts. Hidden face is offstage, noninteractive and absent from semantics.
Audio buttons win their own gesture arena; card taps never play audio. Accessible
card tap semantics, keyboard activation and reduced-motion immediate switching
remain local. No blur, shadow animation, perspective shader, new package or layer.

Verify reversible/rapid flips, midpoint text orientation, audio isolation,
next/reset, reduced motion, hidden semantics, 320dp/1.6 and unchanged SRS guards.
Only scoped existing Vocabulary/flashcard widget tests and analyzer/diff checks;
no full suite, APK, device/backend calls or profile.

## Approved Caller-Aware Navigation Revision

The user's September 21 request supersedes canonical-branch Back for in-app
shortcuts. Opening a child uses push; AppBar/system Back pops to the actual caller,
preserving its element, filters, scroll and pending UI state. Tab selection and
explicit Home/Profile root switches remain root transitions; auth/setup redirects
and invalid-route recovery still replace the flow. No manual history singleton.

Affected journeys: Home shortcuts; Learn/progress/catalog/detail; game selection,
history and result; Practice/IPA library/bookmarks/mastery/detail/history/practice;
Profile direct password change versus Settings/password change.

| State / screen | Entry / primary action | Exit contract |
| --- | --- | --- |
| Read-only child, loading/error/ready | Push from current screen; existing retries | Pop to actual caller; root-only bottom bar unchanged |
| Active review/game/recording | Existing session and submit controls | Preserve Stay/Leave and pending/recording guards |
| Completed game | Replay unchanged | Back to games pops to picker, retaining topic; standalone fallback is picker |
| Completed flashcard/review | Again unchanged | Localized Back pops to source detail/catalog/Home; standalone fallback is Learn |
| IPA detail -> history | Push existing history URL | Back to detail pops; direct history URL includes detail ancestor |
| Auth/setup or invalid URL | Existing redirects/recovery | No Back into invalid/authenticated stale state |

No data models, writes, XP/SRS, cache, session recovery or backend changes.
IPA child navigation stops reference audio; returning from practice refreshes
existing detail history, and returning to bookmarks/mastery reuses their existing
read methods so retained screens do not hide changes made in the child.

Verify actual controls, caller identity and multi-level Back, not only URL strings.
Focused router/Vocabulary/IPA/Home tests, analyzer, format/diff and rendered game
result review only; no full suite, APK, device mutation, commit or push.

## Approved Progress And Detail Touch Revision (September 22)

The user requests horizontally scrolling progress filters matching the CEFR
catalog chips, refined light progress cards, and no pressed flash/grey overlay
on Vocabulary Detail expanders. This is presentation only.

Journey: existing Learn/Progress entry -> status/due filters -> progress card ->
word detail -> Back to retained progress filters/scroll. Whole-card navigation
and existing caller-aware routing remain unchanged.

| Surface/state | Presentation and interaction contract |
| --- | --- |
| Status filter | Single horizontal row, 8dp gaps, selected check/tint, no shadow, minimum 48dp tap target; existing query values only |
| Progress ready | Growing neutral cards with word, returned status, optional localized next-review date and navigation chevron; no invented percentages, images or scores |
| Loading/empty/error/more | Retain existing paged body, refresh, retry, due switch and load-more behavior |
| Detail notes/dialogue | Local no-splash/no-pressed-highlight theme; existing expansion, PageStorage, semantics, keyboard focus and content remain intact |
| Small/large-text/dark | No fixed text heights or clipping; existing word sizing and status presentation reused, theme-aware surfaces |

Use existing tokens, simple Material/InkWell and lazily built cards; no blur,
shaders, large shadows, intrinsic layout or new dependency. No business unknowns
or backend changes. Verify focused progress/catalog/detail/router tests, real
font renders at 320/360/390/430 plus large text/dark, analyzer and diff check.
