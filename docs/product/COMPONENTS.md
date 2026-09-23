# Component Registry

This registry is intentionally small. It lists shared primitives and meaningful reusable component families that future agents should inspect before creating new UI.

Do not catalog every feature-local widget. Do not create a new shared abstraction merely because a shared `AppCard`, `AppButton`, or `AppScaffold` is absent. Add shared abstractions only when there is demonstrated reuse or a clear product-level pattern.

## Design-System Primitives

- `AppColors`: primitive, semantic, neutral, accent, and pronunciation color values.
- `AppColorScheme`: app-specific theme extension for background, surface, text, link, and status roles.
- `AppTypography`: Material text theme mapping.
- `AppSpacing`: spacing scale and screen padding values.
- `AppRadius`: radius scale and pill radius.
- `AppTheme`: Material 3 light/dark theme wiring.
- `AppThemeExtensions`: `BuildContext` access to app color extensions.

Use these before hardcoded visual values.

## Responsive And Layout Helpers

- `ResponsiveBuilder`, `ResponsiveInfo`, `DeviceClass`, `ContentConstraints`, and shared constraints.
- Use Flutter-native constraints, SafeArea, flexible layout, wrapping, and scroll views.
- Do not add a second responsive framework.

## Shared State Widgets

### `AppLoadingIndicator`

Use for centered loading states with optional semantic label.

Relevant states: loading, slow network, submission progress when a feature-specific progress component is not needed.

### `AppEmptyState`

Use for empty collections or not-found style states with optional action.

Relevant states: empty, no result, not found.

### `AppErrorState`

Use for recoverable full-screen errors with optional retry.

Relevant states: error, retry, network failure presentation when retry is supported.

### `AppSectionHeader`

Use for simple section headings with optional trailing action.

## Overview Surfaces

`lib/shared/widgets/nexlingo_surfaces.dart` supplies `NexLingoFeatureCard`
(single destination, optional backend metric), `NexLingoSummaryBand` (opaque,
unframed summary) and `NexLingoNavigationRow` (compact secondary destination).
Use existing theme/spacing/radius tokens, natural text height and Material ink.
No shadow, forced clipping, animation or nested card sections. Feature pages
still own state, data, navigation and any primary hero layout.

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

Use the shared overlay notification presenter for global operation feedback from presentation listeners. Supported variants are error, success, and warning. Keep field validation inline, keep data/domain layers unaware of UI notifications, and route success/error/warning surface feedback through `AppNotification` instead of feature-local SnackBars.

## Feature-Local Families To Inspect

### Auth UI Family

Inspect before auth-related UI changes: `AuthBackground`, `AuthCard`, `AuthHeader`, `AuthTextField`, `AuthPrimaryButton`, `AuthNavigationPrompt`.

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
