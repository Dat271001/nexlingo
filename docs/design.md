# NexLingo Design System

Current implementation reference, aligned September 30, 2026 with the approved
white-canvas Premium Blue refinement. [DESIGN.md](../DESIGN.md) defines priority;
[component registry](product/COMPONENTS.md) identifies reusable APIs. Explicit
product requirements and verified behavior take precedence over visual examples.

This replaces the historical purple/Inter/placeholder-screen proposal. It does
not introduce features, paid entitlements, learning rules or route changes.

## Identity

Calm, compact and friendly. Neutral surfaces carry content; blue identifies the
next action, selection and focus. Aim for 70-80% white/neutral surface, 15-20%
text/divider tones and 5-10% signature blue. These are composition guidelines,
not measured runtime rules. Teal/amber/red are reserved for meaningful semantic
states, not unrelated decorative icons. Usually one strong accent per item.

Use opaque surfaces and thin borders. Page sections are unframed; repeated
destination items and genuinely grouped tools may use cards. Do not nest cards.
Keep one primary task/action per section and at most one supporting mascot per
major screen. Never add Rive instances to list rows.

## Ownership

| Concern | Implemented owner |
| --- | --- |
| Primitive palette | `lib/design_system/foundations/app_colors.dart` |
| Semantic app roles and status surfaces | `app_color_scheme.dart`, exposed as `context.appColors` |
| Material colors and component themes | `lib/design_system/theme/app_theme.dart` |
| Typography | `app_typography.dart` |
| Spacing and radii | `app_spacing.dart`, `app_radius.dart` |
| Standard icon/target/button/modal/motion dimensions | `app_metrics.dart` |
| Responsive page padding and readable constraints | `lib/core/responsive/` |
| Shared widgets | `lib/shared/widgets/` |
| Global operation feedback | `lib/shared/notifications/` |

Keep this ownership. Do not create a parallel theme folder, a second responsive
framework or wrappers that merely rename Padding/Row/Column.

## Colors

Features use `Theme.of(context).colorScheme` or `context.appColors`, not static
primitive colors. Both themes explicitly map Material 3 roles, including
container/fixed/inverse roles; they do not derive unspecified purple/teal
surfaces from a seed.

| Role | Light | Dark |
| --- | --- | --- |
| Primary action | #2E70DA | #91B9FF |
| Primary container | #EAF2FF | #203657 |
| Supporting learning accent | #0F766E | #79D5C8 |
| App background | #FFFFFF | #121418 |
| Surface | #FFFFFF | #1B1E24 |
| Input/subtle surface | #F8FAFD | #121418 |
| Card border | #E8EEF6 | #3E4550 |
| Input border | #DCE5F0 | #3E4550 |
| Material subtle container | #EEF0F3 | #242830 |
| Body | #172554 | #E4E7EC |
| Secondary text | #64748B | #AFB8C6 |
| Success foreground | #16784F | #7ED5A9 |
| Warning foreground | #966000 | #F2C16B |
| Error foreground | #BA3039 | #FFB3B7 |

Actual `onPrimary`, `onSurface`, `onErrorContainer` and other paired roles
are authoritative. Do not assume white text on every blue/semantic surface.
Success/warning/info backgrounds are opaque semantic surfaces produced centrally.
Status always includes a label, icon or value. Shared role contrast tests target
at least 4.5:1 for normal foreground/background pairs; rendered review is still
required for local composition and disabled states.

The raw `blue10` through `blue100` scale lives in `AppColors` and the reference
neutral 0-100 scale in `AppNeutralPalette.tone0` through `tone100`. Blue70 is
slightly deeper than the suggested #3478E5: white labels have 4.72:1 contrast
instead of 4.23:1. Feature code consumes semantic roles, not raw shades.

`context.appColors` adds `primarySubtle`, `primaryPressed`, `selectedBorder`,
`progressSoft`, `surfaceMuted`, `textSecondary`, `textTertiary` and `textMuted`.
Material `primaryContainer` remains the soft selected surface; `primary` is the
strong progress/action role. Muted text is not suitable for essential small copy.

Legacy palette constants remain for compatibility, including the older neutral
25-900 naming convention. Do not confuse `neutral100` with raw `tone100`.
They are not the preferred
feature API. Transparent Material ink/clip backgrounds are intentional, not a
brand color.

## Typography

Normal page bodies are white, including Home, catalog, progress and account
screens. Keep scenic Login/Register, Splash, Welcome/setup branded headers and
intentional immersive scenes. `NexLingoCard` standard/interactive/featured levels
centralize opaque surfaces, 1px border, 16/20dp radii and 0/1/2 elevation. Theme
shadows use navy at 4%; repeated content defaults to no shadow. Inputs use the
subtle fill role. Light-blue containers belong inside controls/cards, not as the
normal page canvas. Dark mode remains supported.

All AppBars use `ColorScheme.primary` with `onPrimary` text/icons, centered
titles and matching status-bar contrast, including root screens without Back.
Scrolling does not tint or elevate the bar. Custom Home/auth headers are unchanged.

Keep the existing platform Material font stack. No Inter asset, font download or
new font package is introduced. Android/rendered review uses Roboto; iOS should
be checked with its platform text rendering. All letter spacing is zero, and
system text scaling remains enabled.

| Role | API | Size / line height | Weight |
| --- | --- | --- | --- |
| Screen title / major word | `headlineLarge` | 26 / 34 | 700 |
| Compact screen title | `headlineMedium`, `headlineSmall` | 24 / 32 | 700 |
| App bar title | `AppTypography.appBarTitle(color)` | 18 / 24 | 600 |
| Dialog title | `titleLarge` | 20 / 28 | 600 |
| Section header | `AppTypography.sectionTitle(context)` | 18 / 24 | 600 |
| Card title | `titleMedium` | 16 / 24 | 600 |
| Compact title | `titleSmall` | 14 / 20 | 600 |
| Learning/body text | `bodyLarge` | 16 / 24 | 400 |
| Secondary body | `bodyMedium` | 14 / 22 | 400 |
| Caption | `bodySmall` | 12 / 18 | 400 |
| Button/filter | `labelLarge` | 14 / 20 | 600 |
| Metadata/navigation | `labelMedium`, `labelSmall` | 12 / 16 | 600 |

Display roles 32/40, 28/36 and 32/40 remain available for genuinely prominent
results, not compact panels. Learning targets may be larger than body text.
Use wrapping and flexible layout before reducing type. No viewport font scaling,
global text-scale clamp or fixed-height text card.

## Spacing, Radius And Dimensions

Reuse the existing 0/4/8/12/16/20/24/32/40/48/64/80 spacing scale.
Screen-padding tokens offer 16/20/24. Existing `ContentConstraints.pagePadding`
is retained: 20 on phones, 28 from 600 and 40 from 840, with form/page maximum
widths 480/1180. Some established feature layouts use their own constrained
16/20/24 composition. Default internal padding is 16; section gaps are 20-24.
Do not globally change these constraints without checking the affected flows.

| Component | Radius / size |
| --- | --- |
| Compact detail/control | 8 or 12 |
| Standard card / button / input | 16 |
| Hero / focused learning card / dialog | 20 |
| Bottom sheet | 24 top corners |
| Status/filter chips | Pill |
| Standard icon | 24; compact icon 20 |
| Important interactive target | 48 minimum; never below 44 |
| Primary button | Minimum height 52, natural height for wrapped text |
| App bar | 56 |
| Shared dialog | Maximum width 460, responsive inset, no fixed height |

Legacy aliases remain to avoid unrelated churn. Content-specific image aspect
ratios, waveform geometry and recorder dimensions can stay local. Do not mint a
token for every single-use measurement.

## Shared Component Rules

### Buttons And Inputs

Native FilledButton, OutlinedButton, TextButton, IconButton, TextField and chips
receive consistent component themes. Do not wrap each framework widget just to
rename it.

`NexLingoPrimaryButton` adds full-width layout, stable leading/loading space,
wrapped centered labels and disabled submission. The caller owns loading state
and duplicate guards. `AuthPrimaryButton` delegates to it while retaining its
public API. Keep AuthTextField and existing input validation/autofill behavior.
Input labels, password visibility semantics and keyboard scrolling remain intact.

### Surfaces And States

Reuse `NexLingoFeatureCard`, `NexLingoSummaryBand`,
`NexLingoNavigationRow` and `AppSectionHeader`. Feature-local hero and learning
task layouts can remain local. Feature icons default to neutral 24dp within a
48dp area; theme-blue is reserved for an intentional primary destination.
Use `AppEmptyState` and `AppErrorState` for existing empty/error paths.

`NexLingoLayeredContent` gives a content-sized soft header and a white/dark-theme
Material sheet with 24dp top corners. A Stack extends the header 24dp behind
the sheet. It is an unframed page band, not a card; callers own scrolling,
SafeArea, constraints and state. It introduces no fixed-height header, shadow,
clip, intrinsic pass or controller. Material ensures ListTile ink stays visible.
Used by Home, Progress, Profile, Premium, IPA overview and placement/speaking
results. Do not use it for every detail page or wrap sections in extra cards.

`NexLingoSkeleton` replaces first-read spinners for predictable lists/sections.
`SkeletonBox` and `SkeletonLine` are shared shape primitives. One 1600ms subtle
color pulse drives a region; no shader sweep, blur or per-row controller. It
pauses for reduced motion, inactive routes, TickerMode and app background, then
disposes with the region. Caller owns loading state and scrolling. Keep action
spinners, real upload progress, and unpredictable-operation indicators.

Do not replace retained SWR content with skeletons or a full-screen spinner on refresh.
`NexLingoNotice` provides inline info/success/warning/error feedback with icon,
wrapping message and optional existing action. Retry behavior stays in the
feature. Raw exceptions and backend payloads are not user-facing messages.

### Dialogs, Sheets And Notifications

`showNexLingoDialog` / `NexLingoDialog` provide typed primary/secondary/dismissed
results. Narrow or large-text layouts stack equal-width actions, primary first.
Wider layouts use equal-width actions when labels fit. Feature code owns logout,
exit, cancellation and destructive effects.

`showNexLingoBottomSheet` uses the themed top radius, drag handle, safe-area
handling and scroll-controlled sizing. The feature builder still owns content,
title, scrolling, bottom SafeArea and keyboard inset handling. Speaking retains
its specialized hints and text composer; no state is moved into shared chrome.

`AppNotification` is the established transient overlay presenter with a Material
surface, not a new messaging service. Error/success/warning/information
use semantic icons/colors and localized accessibility labels. Keep field
validation inline. Avoid feature-specific SnackBar styling or new timers.

### Filters

Use existing horizontally scrolling ChoiceChip filters. Selected has subtle
blue surface and check; unselected is neutral, without shadow. Native padded
tap targets are retained, even when visual content is compact. Labels and height
may grow with text scale. Do not clip text to force a 36px interactive height.

## Navigation And Product Boundaries

The five current mobile tabs are Home, Learn, Practice, Progress and Profile.
Settings remains under Profile. Tab roots own navigation chrome; deeper and
active learning flows preserve their current full-screen behavior and Back stack.
Do not reintroduce the historical Settings tab or change push/pop/go semantics
during a visual migration.

- Home: one mascot hero, next action first, backend statistics secondary.
- Learn: existing progress, Vocabulary/Review/Game entries and exploration.
- Vocabulary: neutral image fallback, real level/status, existing audio and CTA.
- Flashcard: one task surface, existing front/back and grading behavior.
- Placement: existing adaptive question/result states, recorder and exits.
- Speaking: existing SSE, journal/recovery, player/recorder and mascot lifecycle.
- Progress/Profile: real data, compact summaries and preference rows.
- Premium: preserve the behavior available on the branch; visual polish is not
  proof of entitlement, pricing authority or a working checkout integration.

## Rendering And Motion

Cards, notices and banners use opaque surface/border separation and no heavy
shadow. Do not use BackdropFilter, decorative ShaderMask, animated blur/gradient,
colored multi-shadows, glow or full-screen translucent decoration.

Small native state transitions use 160ms. Existing task-specific transitions,
flashcard flip, waveform and Rive lifecycle remain separate, deliberate systems.
Do not create more looping animations or blanket RepaintBoundaries. The existing
mascot paint boundary is retained for its measured architecture benefit.

Use cached media abstractions and decode-size hints when appropriate. Clip only
where media corners or task geometry genuinely require it. Missing raster media
uses a neutral placeholder or a real bundled asset, not a broken path.

## Review Checklist

- Check 320/360/390/430/600+ widths, English/Vietnamese, light/dark and large text.
- Check wrapping, readable learning targets, touch targets, keyboard and SafeArea.
- Check loading/retained-content refresh, empty, error/retry and disabled states.
- Check dialog actions, sheet content, banners, audio and Back/tab navigation.
- Check Home, Vocabulary, Placement, Speaking and Profile with real device fonts.
- Keep backend, domain, cache/SWR, authentication and learning outcomes unchanged.
- Run formatter, analyzer and focused UI tests; inspect rendered samples.
- Do not claim full-app, performance or physical-device certification from
  widget screenshots. Manual device review remains a separate gate.
