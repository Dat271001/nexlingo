# Component Registry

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

### `AppEmptyState`

Use for empty collections or not-found style states with optional action.

Relevant states: empty, no result, not found.

### `AppErrorState`

Use for recoverable full-screen errors with optional retry.

Relevant states: error, retry, network failure presentation when retry is supported.

### `AppSectionHeader`

Use for 18px section headings with header semantics and optional trailing action.

## Shared Controls

`NexLingoPrimaryButton` owns full-width wrapped labels, stable loading geometry
and disabled submission. Callers own async state and effects. `AuthPrimaryButton`
delegates to it without changing its existing API. Other button/input/filter
variants use native Material widgets with `AppTheme` component themes; do not
create naming-only wrappers.

## Overview Surfaces

`lib/shared/widgets/nexlingo_surfaces.dart` supplies `NexLingoFeatureCard`
(single destination, optional backend metric), `NexLingoSummaryBand` (opaque,
unframed summary) and `NexLingoNavigationRow` (compact secondary destination).
`NexLingoNavigationRow.tonalIcon` opts into a subtle rounded icon background for
grouped account actions; default rows keep their existing plain icon treatment.
Use existing theme/spacing/radius tokens, natural text height and Material ink.
No shadow, forced clipping, animation or nested card sections. Feature pages
still own state, data, navigation and any primary hero layout.

`NexLingoLayeredContent` in `nexlingo_layered_content.dart` provides content-sized
soft-blue header plus Material content sheet with 24dp rounded top corners. A
Stack extends the header behind the corners without fixed text heights. This is
an unframed page band, not a floating card. Caller owns SafeArea/scrolling/state.
Used on Home, Progress, Profile, Premium, IPA overview, placement/speaking results.
No shadow, intrinsic sizing, extra clipping or animation is added.

## Shared Feedback

### `NexLingoDialog`

`lib/shared/widgets/nexlingo_dialog.dart` owns simple confirmation/error/info
dialog presentation. Use `showNexLingoDialog` and handle its typed primary,
secondary or null (dismissed) result in the caller. Keep business effects and
duplicate/pending guards in the feature. Primary comes first, with full-width
stacked actions on narrow/large-text layouts and equal-width horizontal actions
when space permits. Supports message or custom body, optional icon, semantic
destructive styling and per-flow barrier dismissal. Complex interactive sheets
remain feature-owned.

### `AppNotification`

Use the shared overlay notification presenter for global operation feedback from presentation listeners. Supported variants are error, success, warning and information. Keep field validation inline, keep data/domain layers unaware of UI notifications, and route operation feedback through `AppNotification` instead of feature-local SnackBars. Opaque semantic surfaces and icons support light/dark themes.

### `NexLingoNotice`

Inline info/success/warning/error message, semantic icon, wrapping text and an
optional existing action. Use with retained content, not as a new error/retry
state owner. `VocabularyNotice` delegates its localized empty/retry presentation.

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

### Vocabulary UI Family

`lib/features/vocabulary/presentation/widgets/` owns catalog tiles, media
fallbacks, localized retry/empty presentation, flashcard reveal, typed game
questions, and the learning-session frame/result. These are feature-local,
not additions to the shared design system. Audio uses the existing shared
playback repository with one active owner. Session failures remain next to
the retained answer and its retry control; server awards remain session data.
