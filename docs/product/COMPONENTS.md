# Component Registry

## Learning Filters And Artwork

- `AppFilterBar<T>` shares Dictionary's single-select ChoiceChip row with
  vocabulary progress and assignment statuses. It scrolls horizontally; each
  feature retains query and loading ownership.
- `LearningBooksArt` is the Today Plan book illustration. `LearningArt` uses
  `LearningArtwork` for streak, XP, mastery, flashcards and pronunciation.
  Both reserve their layout, exclude decorative semantics and decode bundled
  assets at display size without a network request. Match artwork to its domain
  instead of repeating the book image across every learning surface.
- `AssignmentSummary` and `AssignmentCard` remain feature-owned; submission
  rules stay in the repository/cubit.

This registry is intentionally small. It lists shared primitives and meaningful reusable component families that future agents should inspect before creating new UI.

Do not catalog every feature-local widget. Do not create a new shared abstraction merely because a shared `AppCard`, `AppButton`, or `AppScaffold` is absent. Add shared abstractions only when there is demonstrated reuse or a clear product-level pattern.

## Design-System Primitives

- `AppColors`: primitive, semantic, neutral, accent, and pronunciation color values.
- `AppColorScheme`: app-specific theme extension for background, surface, text, link, and status roles.
- `AppTypography`: Material text theme mapping.
- `AppSpacing`: spacing scale and screen padding values.
- `AppRadius`: radius scale and pill radius.
- `AppMetrics`: standard icon/touch/button/app-bar/modal dimensions and small state motion.
- `AppTheme`: Material 3 light/dark theme wiring.
- `AppThemeExtensions`: `BuildContext` access to app color extensions.

Use these before hardcoded visual values.

## Responsive And Layout Helpers

- `ResponsiveBuilder`, `ResponsiveInfo`, `DeviceClass`, `ContentConstraints`, and shared constraints.
- Use Flutter-native constraints, SafeArea, flexible layout, wrapping, and scroll views.
- Do not add a second responsive framework.

## Shared State Widgets

### `NexLingoArtisticAppBarBackground`

Static clipped blue waves and a faint book illustration for existing branded
detail AppBars, wired through `nexLingoAppBar.flexibleSpace`. White foreground
and light status icons apply only to these bars; neutral local themes and
`nexLingoTabAppBar` are unchanged. Class details explicitly uses this variant.
The painter also fits a SliverAppBar without owning height, insets or scrolling.
No animation, blur, image decoding or global AppBarTheme override. See
[scope and verification](../superpowers/specs/2026-11-01-artistic-app-bars.md).

### `AppBottomNavigationBar`

Five shell destinations share one bounded floating surface with rounded corners
and transparent margins. `AppShell.extendBody` exposes the page behind it while
inherited bottom padding keeps final content reachable. A tonal capsule contains
the selected filled icon and small label; inactive icons are outlined. Height
adapts to measured localized labels (navigation-only scale cap 1.5x), retaining
48dp targets, focus order, selected semantics and reduced-motion behavior.
Existing route ownership, same-tab no-op and focused-learning hiding are unchanged.
Icons are 20dp with 11sp labels; Home uses bundled Material home outline/rounded
fill icons without a chimney. The outer surface is a full pill with a soft shadow.
Root scroll viewports reach the screen bottom; bottom navigation clearance belongs
inside scroll content, not an outer SafeArea. Detail pages keep their own insets.
One shared capsule glides between destinations. `AppBranchTransition` preserves
branch Navigators while sliding directly between selected pages over 320ms,
retargets interrupted motion and disables inactive focus/semantics/tickers.
Reduced motion bypasses both transitions.

### Full-Bleed Seasonal Home Header

`SeasonalHomeHeader` is the shared Home/personalization composition. Artwork
starts at the viewport's top and side edges; greeting, PRO and notifications
respect actual safe insets. The 48 dp palette action sits at the lower right,
12 dp above the plan. Home extends only the decorative background 64-96 dp
behind the next naturally sized card; a static bottom gradient blends into the
page color. No transform, blank layout gap, rounded image edge or blur is used.
The entire header scrolls with Home; there is no pinned greeting or Home swipe
gesture for theme changes. A local `StatusBarRegion` provides dark system icons
over a light top scrim, reverting to the page's theme after scrolling away.
The personalization carousel previews this header inside a padded rounded frame,
never the Today Plan, and blends into its neutral surface without overflow. A
locally neutral shared AppBar and one set of thumbnail season labels frame the
selection; the shared Apply button stays inside the bottom SafeArea.

`SeasonalArtwork` owns bounded image decoding and retains the decoded scene until
its replacement is ready. Only the image crossfades, respecting reduced motion,
route visibility and app lifecycle. Four photographic JPEGs share one room and
camera. `SeasonalAmbience` adds at most twelve subtle outdoor marks above the
scrim, clipped to the visible glass and control-free spacer. Only their tight
bounding region repaints. Its controller pauses offscreen,
on hidden routes/tabs and in the background; reduced motion and memory pressure
fall back to static artwork. No blur, shaders or whole-page animation ticks.

`TodayPlanHomeCard` renders the primary Home action from the shared TodayPlanCubit.
On Home, `HomeOverviewCubit` starts plan/rhythm/review reads together and supplies
one committed snapshot to `TodayPlanHomeCard`, `HomeLearningRhythm` and
`HomeLearningFocus`. First reads keep skeletons until a complete usable snapshot
or settled batch exists; warm refreshes retain the previous snapshot. Return,
resume, pull and retry join the same refresh. Cards outside Home retain their
standalone live-state behavior. No new persistent cache or auth wait is added.
Its `TodayPlanSummary` is a compact 24 dp rounded interactive card floating over
the header's lower fade, with state-specific supporting copy, backend minutes, a slim progress
bar and a compact tonal Start/Continue CTA beside progress (stacked at narrow
widths/large text; existing review, empty and retry states retain their actions).
Progress changes animate briefly unless reduced motion is
enabled. `HomeLearningRhythm` follows with two equal compact surfaces for
learner-summary streak and today's total minutes, preserving unknown values.
`HomeLearningFocus` observes the same plan and offers one supported in-progress
activity, otherwise due vocabulary review. It hides when neither is available.
Vocabulary XP/mastery no longer occupy Home. Four horizontally scrollable
quick-action cards follow: review/catalog, pronunciation, speaking and word
games, without a separate Practice link. Neither seasonal previews
nor Apply fetch a plan. See the focused
`2026-10-13-home-plan-statistics-refinement.md` spec for these two surfaces;
the October 14 `2026-10-14-premium-seasonal-home.md` spec supersedes artwork
and overlap; `2026-10-14-home-final-polish.md` supersedes CTA, ambient
visibility and preview presentation. The October 20
`2026-10-20-home-learning-focus.md` spec supersedes statistics and lower sections.

`HomeSeasonCubit` holds only account-scoped device-local visual preference.
Draft selection belongs to the personalization page; persist only on Apply.
Thumbnails and the finite carousel share that draft. Back discards it and the
saved selection disables redundant writes. Home retains its scroll offset.
See `docs/superpowers/specs/2026-10-13-full-bleed-seasonal-home.md`.

### Network Images

`AppNetworkImage` in `lib/shared/widgets/app_network_image.dart` is the only remote
image renderer. It uses `cached_network_image` with its shared default cache;
features pass URLs only. Null/blank/non-HTTP(S)/malformed URLs and failed loads
use a neutral fallback, with no banner or per-rebuild logging. Loading is static;
the success fade uses `AppMetrics.stateChange` and respects reduced motion.
Width/height or tight parent constraints reserve image bounds; otherwise an image
reserves 16:9 space. Decode width follows slot width times DPR, not a fixed
thumbnail cap. Optional physical-pixel cacheWidth/cacheHeight override decoding.
Fit, alignment, radius, semantics and custom placeholders/fallbacks remain small
presentation options; local assets/icons/SVGs do not use this component.

`AppAvatar` composes that renderer with circular clipping and initials/person or
an existing asset fallback. Home and Speaking reuse it; VocabularyImage remains
an aspect-ratio adapter. Rule Markdown routes remote images through the same
renderer and retains the package behavior for local images.

Use new/versioned URLs for changed images. There is no Mobile avatar upload/edit
flow to invalidate today. A future successful same-URL update must evict only its
cached URL and resized memory variants, not the full cache. Do not clear image
caches on navigation, refresh, login or startup; this is independent of the
account-scoped metadata/SWR cache and does not grant offline-learning capability.

### `AppLoadingIndicator`

Use for short, unpredictable operations with optional semantic label. Prefer
`NexLingoSkeleton` for first reads of predictable lists/sections; retain action
spinners and real upload progress.

Relevant states: loading, slow network, submission progress when a feature-specific progress component is not needed.

### `NexLingoLoader`

`nexlingo_loader.dart` provides a rounded, two-tone blue painted ring (46dp,
3.5dp stroke, 1100ms cycle) above a one-line navy/blue `NexLingoWordmark`.
`showBrand: false` hides the wordmark; `size` controls ring size and an optional
`semanticLabel` describes the operation. Splash uses the branded variant;
`AppLoadingIndicator` reuses the ring while retaining existing size/caption APIs.
Only the ring repaints, isolated by RepaintBoundary. Reduced motion is static;
hidden routes, TickerMode and inactive lifecycle pause the loop. Keep action
spinners, content skeletons and determinate progress in their existing roles.

### `NexLingoSkeleton`

`lib/shared/widgets/nexlingo_skeleton.dart`: predictable first-read row shapes,
localized semantics and one lightweight color pulse per region. `SkeletonBox`
and `SkeletonLine` expose reusable shapes. Respects reduced motion, route
visibility, TickerMode and lifecycle. No shader/blur or per-row controller.
Do not render over cached data; caller owns loading, scrolling and padding.
An optional `child` supplies feature-specific SkeletonBox/Line layouts while
reusing the same region-level pulse; the default row layout is unchanged.

### `AppEmptyState`

Use for empty collections or not-found style states with optional action.

Relevant states: empty, no result, not found.

### `AppErrorState`

Legacy recoverable-error entry point: sends its title/message to the shared
transient banner, never inserts an error panel. Retains a quiet retry control
when provided, so recovery remains available after the banner expires.

Relevant states: error, retry, network failure presentation when retry is supported.

### `AppSectionHeader`

Use for 18px section headings with header semantics and optional trailing action.

## Shared Controls

`nexLingoAppBar` uses the global primary/onPrimary AppBar theme for detail screens.
Titles are centered, 18px semibold; preserve caller-owned Back/actions.
`nexLingoTabAppBar` is for tab roots with an existing AppBar: a surface/onSurface
background and title aligned to the leading edge, without Back, tint or shadow.
In light mode the root background is white; dark mode uses its readable surface.
Status-bar contrast follows each background. Home/Roadmap retain custom headers.

`NexLingoPrimaryButton` owns full-width wrapped labels, stable loading geometry
and disabled submission. Callers own async state and effects. Its shared
`NexLingoButtonAction` also tracks a returned Future and locks repeated taps until
settled; BLoC-driven actions must still pass `loading`. Return the Future from
async callbacks instead of discarding it. Synchronous navigation is immediate.
Auth gradient/secondary buttons use the same guard. `NexLingoButtonContent`
preserves label geometry while painting a semantic spinner inside the button;
it does not own business effects or error notifications. `AuthPrimaryButton`
delegates to the primary button without changing its existing API. Other button/input/filter
variants use native Material widgets with `AppTheme` component themes; do not
create naming-only wrappers.

## Overview Surfaces

`lib/shared/widgets/nexlingo_surfaces.dart` supplies `NexLingoFeatureCard`
(single destination, optional backend metric), `NexLingoSummaryBand` (opaque,
unframed summary) and `NexLingoNavigationRow` (compact secondary destination).
`NexLingoNavigationRow.tonalIcon` opts into a subtle rounded icon background for
grouped account actions; default rows keep their existing plain icon treatment.
Set `onTap: null` to disable a pending action; optional `trailing` can show its
accessible progress indicator in place of the default chevron.
Use existing theme/spacing/radius tokens, natural text height and Material ink.
`NexLingoCard` centralizes standard (border only), interactive (elevation 1) and
featured (elevation 2) opaque surfaces with theme shadow, 16/20dp radius and 1px
border. Feature/game destination cards and Home reuse it; grouped account options
use one standard surface. An optional `color` supports semantic featured cards;
callers must supply matching readable foregrounds. No forced clipping, animation or nested card sections. Feature pages
still own state, data, navigation and any primary hero layout.
An optional `borderRadius` supports approved feature-specific token overrides;
Roadmap module cards use 24dp and match their InkWell radius to the surface.

`NexLingoLayeredContent` in `nexlingo_layered_content.dart` provides content-sized
white header plus Material content sheet with 24dp rounded top corners. Setup
flows explicitly opt into `brandedHeader: true` to retain their soft-blue band. A
Stack extends the header behind the corners without fixed text heights. This is
an unframed page band, not a floating card. Caller owns SafeArea/scrolling/state.
Used on Home, Progress, Profile, Premium, IPA overview, placement/speaking results.
No shadow, intrinsic sizing, extra clipping or animation is added.

## Shared Feedback

### `NexLingoDialog`

`lib/shared/widgets/nexlingo_dialog.dart` owns simple confirmation/error/info
dialog presentation. Use `showNexLingoDialog` and handle its typed primary,
secondary or null (dismissed) result in the caller. Keep business effects and
duplicate/pending guards in the feature. Short measured labels use compact
trailing actions: secondary first, primary last. Destructive compact actions
have a red outline and light semantic surface. Long labels retain primary-first,
full-width stacked actions or equal-width horizontal actions on wide layouts.
Measure actual localized text scale, retain 48dp touch targets, and scroll content.
Supports message or custom body, a semantic fallback icon (caller may override),
destructive styling and per-flow barrier dismissal. Complex interactive sheets
with long actions remain feature-owned.
Optional `onPrimary` runs a feature-owned async operation after a busy frame.
While pending, the pressed button shows a spinner and repeat/Cancel/Back/barrier
actions are blocked. Return false to retain the dialog after a recoverable
failure, true to close only this current dialog. Caller owns failure banners.
Without this callback, confirmation/navigation behavior remains immediate.

### `AppNotification`

Use the shared overlay notification presenter for global operation feedback from presentation listeners. Supported variants are error, success, warning and information. Keep field validation inline, keep data/domain layers unaware of UI notifications, and route operation feedback through `AppNotification` instead of feature-local SnackBars. Opaque semantic surfaces and icons support light/dark themes.

Errors expire after 4.5 seconds by default. Do not also insert an error card/text
into page content. Purchase errors follow this same rule, with no additional
app-owned bottom sheet. Exception: native store-checkout errors suppress the app
banner to avoid repeating Google Play's own UI; preflight/restore/backend errors
remain visible. Google Play's payment sheet is not app-themeable.
`AppErrorFeedback` bridges render-state failures to this
presenter without taking layout space, reports each visible failure once, and
guards dismissal on route or tab changes. An `AppFailure` identity with code
`networkUnavailable` uses the localized Internet
connection message. Simultaneous offline sections share the current banner
without restarting its animation or expiry. Other errors retain feature copy.
See [Home offline handling](../superpowers/specs/2026-11-04-home-offline.md).
Error banners have no action and must never offer Retry. Keep retry/refresh/restore on the page.
Non-error navigation actions such as Open remain supported. Prefer Bloc listeners
where they already own the notification. Preserve domain/learning status content
and field validation; those are not transient operation errors.

### `NexLingoNotice`

Inline info/success/warning message with an optional existing action. The legacy
error tone delegates to the transient banner and keeps only the recovery action
in layout. `VocabularyNotice` follows the same rule. Neither owns retry state.

### `showNexLingoBottomSheet`

Shared Material sheet chrome uses the theme, top radius, drag handle and safe
area. The feature builder owns title/content/scrolling, bottom safe padding and
keyboard insets. Speaking hints/text composer retain their specialized content
and typed outcomes. Do not migrate complex learning state into the helper.

## Feature-Local Families To Inspect

### Onboarding Presentation

`SetupStage` provides a readable scroll viewport with a fixed action footer when
height is bounded; the caller owns Scaffold, SafeArea and keyboard resizing.
It can also embed naturally in an existing scroll. `OnboardingStepHeader` and
`SetupHero` share localized progress and one lifecycle-owned mascot. Keep the
question scroll/controller stable across answers; reset its offset without
remounting the mascot. Backend destinations remain owned by the setup resolver.

`NexLingoSelectionOption` is the neutral/selected option primitive used by goal
survey, placement answers and daily XP. Callers own selection, validation and
pending guards. It wraps large text, exposes selection semantics, respects
reduced motion and uses no shadow. It does not grade answers or persist state.

`PlacementCoachReaction` is feature-local presentation derived only from
accepted server feedback. It never calculates CEFR, XP or learning progress.

### Auth UI Family

Inspect before auth-related UI changes: `AuthBackground`, `AuthCard`, `AuthHeader`, `AuthTextField`, `AuthPrimaryButton`, `AuthNavigationPrompt`.

Login/Register use `AuthScaffold` for a fixed image backdrop and keyboard-safe,
bottom-anchored scroll layout, plus the naturally sized `AuthCard` (28dp radius).
`AuthTextField.compact` shares their input appearance without changing Change
Password's default fields. `AuthGradientButton` and `AuthSecondaryButton` own the
repeated auth action styling; callers own loading, validation and callbacks.
Google's SVG or spinner occupies the secondary button's balanced leading slot.

### Pronunciation UI Families

Inspect before pronunciation-related UI changes:

- IPA phoneme/list cards;
- recording/practice controls, including upload progress and recoverable recording/submission panels;
- IPA result/history cards and score chips;
- audio action controls for reference media and TTS fallback;
- bookmark action controls;
- feedback chips and word/phoneme feedback widgets.

These are feature-local references unless a future approved plan extracts shared patterns.

IPA practice uses a prominent IPA target, a compact tonal recorder and a result ring
beside metric bars. `IpaPracticeWave` paints static section separators;
`IpaPracticeResultPanel` groups syllable and phoneme feedback into soft rounded
rows with read-only assessment icons and returned scores/correction details.
Error-type labels align with the trailing assessment edge. `RecordingControls`
groups ready instructions/start and active duration/waveform/stop/discard in the
same rounded surface, retaining accessible targets and reduced-motion support.
`ipa_assessment_presentation.dart` localizes open-ended backend
codes and resolves semantic colors without numeric scoring thresholds; unknown
values retain readable identity with a neutral fallback. The existing score
chip shares that color resolver. See the
[compact practice contract](../superpowers/specs/2026-11-04-ipa-compact-practice.md).

### Vocabulary UI Family

`lib/features/vocabulary/presentation/widgets/` owns catalog tiles, media
fallbacks, localized retry/empty presentation, flashcard reveal, typed game
questions, and the learning-session frame/result. These are feature-local,
not additions to the shared design system. Audio uses the existing shared
playback repository with one active owner. Session failures use the transient
banner while retaining the card/answer; flashcard failures have no retry button,
and the learner can tap the rating again. Server awards remain
session data. `FlashcardView` isolates its 250ms reveal animation and preserves
IPA/audio on both compact faces with a pinned flip hint. An optional answer input
and Check reveal the answer with local green/red border feedback against the
provided meaning, ignoring case and extra whitespace, without submitting ratings.
Check requires nonblank input; editing resets feedback. `ReviewRatingControls` is always
visible and lays out five labeled ratings with 48dp minimum targets. Only the
selected rating shows the shared circular loader, without resizing; all ratings
are disabled in flight. The shared assessment Cubit owns the frozen submission,
500ms transition and lifecycle-aware advance for learning and due-review. No
loading/receipt panel is appended below the card. `FlashcardResultPage` replaces
the completed study screen inside the same route, reusing the session frame,
mascot and statistic cards; only acknowledged count/XP appear in its summary.

Live mini-games use `RoundCatalogPage`, `RoundWordsPage`, `WordRoundPage` and
`RoundHistoryPage`. Topic and assignment word lists share server status and
progress presentation. `RoundFooter` pins the action inside SafeArea; selected
options show an in-button spinner. `WordRoundCubit` owns frozen requests,
server feedback and recovery, never local grading. `RoundPagedView` retains
items during refresh and uses localized empty/banner/skeleton presentation.
`WordSubmissionPage` renders immutable submission snapshots and graded teacher
feedback. The previous local-game widgets remain unrouted compatibility code.

### Home Suggestion Carousel

`HomeQuickActions` owns a full-viewport `PageView`, outside Home's padded content
column. Three illustrated banners reuse existing vocabulary, speaking and IPA
routes. Copy stays localized, image assets are bundled, and shared measured text
slots align content across cards. A shared measured
height prevents layout shifts. Circular paging rebases only after settling;
side previews scale vertically with scroll position and compact indicators select
the nearest equivalent page. It preserves selection across data refresh and
navigation, supports reduced motion and large text, and prevents duplicate pushes.
See the [carousel contract](../superpowers/specs/2026-11-04-home-banner-carousel.md).

Home keeps its artwork, headings, metric labels and suggestions visible during
initial loads. Only plan progress, metric values and missing class text use small
shared skeleton shapes. Warm refresh retains previous values and classes; no new
persistent cache is introduced. The class card has no arrow badge, and its initial
placeholder cannot open an unknown class. Carousel indicators are equal round
dots with color-only selection and compact 24x48dp targets.

### Personal information

`PersonalInformationPage` retains the shared app bar and read-only summary,
then enables Edit after loading the authenticated profile. The optional
repository supports legacy read-only fixtures; production injects the profile
repository. `PersonalInformationCubit` owns loading/saving and prevents duplicate
updates. Name and phone use existing form/button components; email stays
read-only. Shared notifications report API failures/success, and the shared
dialog protects unsaved drafts. Server responses update account-scoped cache
and session identity. See the [API update contract](../superpowers/specs/2026-11-04-personal-information-update.md).

The AppBar now owns the edit icon, and the avatar owns the photo action. A single
information frame distinguishes editable white fields from gray locked email.
iOS requests native Photos access when needed; Android uses selected-file access
through the system picker, without broad storage permissions. See the
[control and permission follow-up](../superpowers/specs/2026-11-04-personal-information-polish.md).

### Contextual Mascot Reactions

`shared/mascot/mascot_reaction_overlay.dart` provides `MascotReaction`,
`MascotReactionController` and `MascotReactionOverlay`. Place the overlay above
the page in a bounded Stack; the feature owns and disposes the controller and
supplies localized copy and a verified event. The shared widget owns transient
display, early dismissal, pointer/semantics isolation, SafeArea, lifecycle and
reduced motion. One retained mascot receives bounded local motion accents.

Placement Test and unrouted legacy mini-games use feature-local adapters. Correctness, streak
thresholds and event deduplication stay in those adapters, never in the shared
component. Placement uses backend feedback only; unknown correctness is neutral.
See the [shared mascot contract](../superpowers/specs/2026-10-12-shared-mascot-placement.md).

Live server-owned mini-games use `GameFeedbackNotice` in a reserved header area,
not the blocking mascot overlay. `GameSoundButton` controls device-local optional
sound effects via `GameFeedbackCubit`; confirmed answer IDs are deduplicated and
instructional audio takes precedence. The result retains its existing mascot.
See [nonblocking game feedback](../superpowers/specs/2026-11-01-minigame-feedback.md).

The overlay supplies `NexLingoMascot.reactionId` only for new reactions, replaying
the authored expression without replacing the artboard. Normal rebuilds retain
the pose. Placement no longer repeats coach text/icons in the question header;
backend answer explanations remain available. Reading passages have localized
task guidance and a full-text card in the existing question scroll. See the
[reading/expression follow-up](../superpowers/specs/2026-10-12-placement-reading-expressions.md).
