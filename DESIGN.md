# Nexlingo Design Rules

This file is the canonical entrypoint for visual design decisions. Read it before UI work. Use `docs/design.md` as the deeper reference and inspect current implementation under `lib/design_system/` and `lib/shared/` before coding.

## Rule Priority

1. Explicit feature requirements.
2. Known / Verified product behavior.
3. Existing Flutter architecture and route/component patterns.
4. `docs/product/PRODUCT.md`, `docs/product/USER_FLOWS.md`, and `docs/product/UX_PRINCIPLES.md`.
5. This file, `docs/design.md`, and implemented design-system tokens/components.
6. UI/UX specialist recommendations.

## Drift Rule

Implement consistently with the current system now; resolve system drift deliberately later.

If this file, `docs/design.md`, and implemented tokens/components disagree, use current implemented tokens/components for the immediate change, record the mismatch as design drift, and propose explicit alignment before changing the system.

## Mandatory UI Rules

- Use existing `ThemeData`, `AppColors`, `AppColorScheme`, `AppTypography`, `AppSpacing`, `AppRadius`, and `AppThemeExtensions` where they fit.
- Do not introduce arbitrary colors, font sizes, radii, shadows, or spacing when a current token fits.
- Search `docs/product/COMPONENTS.md`, `lib/shared/widgets/`, and relevant feature-local widgets before creating new UI components.
- Do not create shared abstractions such as `AppCard`, `AppButton`, or `AppScaffold` during unrelated feature work without demonstrated reuse or a clear product-level pattern.
- Preserve the existing friendly, modern, focused learning identity.
- Blue is the primary brand. Features use semantic ColorScheme/appColors roles
  for light/dark support; neutral surfaces and border separation come first.
- Normal light-mode pages use pure white. All AppBars use primary/onPrimary,
  centered 18px semibold titles and matching status-bar contrast. Preserve scenic auth,
  splash, Welcome/setup headers and intentional immersive backgrounds. Dark mode
  retains its dark roles. Cards use the shared opaque hierarchy: standard border
  only, interactive elevation 1, featured elevation 2; never translucent glass.
- Premium Blue uses blue sparingly for actions, selection and progress; default
  icons/text are neutral. Use shared layered page bands on approved overview/result
  surfaces, not decorative nested cards. Predictable first loads use the shared
  skeleton; cached/SWR content stays visible during refresh.
- Use compact shared typography, no decorative blur/glow/multi-shadow layers,
  and at most one supporting mascot on a major screen.
- Review responsive behavior, long text, localization, accessibility, SafeArea, and keyboard behavior where applicable.

## Root Screens: Premium Blue 2.0

- Root navigation is one floating fully rounded pill with transparent outer
  margins, not an opaque bottom strip. A tonal capsule contains the selected
  filled icon and small label; inactive destinations use outlined icons. Keep
  safe insets, 48dp touch targets and existing focused-flow hiding. Only compact
  navigation labels cap text scaling at 1.5x; screen content remains unchanged.

- Preserve Home's scenic image, crop and proportions. Today Plan remains its
  primary action; compact semantic statistics keep numbers ahead of artwork.
- Root Learn, Practice and Progress use natural-height editorial titles on a
  white (dark-theme surface) canvas, not the detail-page blue AppBar treatment.
- Roadmap and Practice pin their editorial title/subtitle above scrolling
  content. Roadmap uses an illustrated level summary without internal tabs;
  three-line lesson cards are blue when available, green when completed and
  gray when locked, with trailing actions rather than leading module icons.
- Practice leads with an illustrated Speaking card and five landscape illustrated
  skill tiles in 2-2-1 rows: Vocabulary, Pronunciation, Reading, Listening and
  Grammar. Large text can stack tiles. Games belong inside Vocabulary.
  Compact bordered utility rows contain only Assignments, Dictionary and
  Flashcards, with plain blue icons; keep sections unframed. This approved
  illustration-led screen uses bundled artwork, not continuous animation.
- Progress answers how learning has changed: a fixed editorial header, compact
  illustrated CEFR/mastery card and three drill-down previews for activity,
  skills and milestones. The ability card uses bundled pale-blue artwork with
  a real-data sparkline; preview bars and numbers are live widgets, not bitmap text.
  Show seven server-dated study indicators, three skills and current/target
  milestone values. Keep interactive charts, six skill tiles, full deltas/focus and achievement lists
  on their detail screens, not the overview. Detail pages use the shared AppBar
  and native Back; skills lead to evidence and existing reports. Keep sections
  unframed; individual skill/milestone items use existing card tokens. Do not
  duplicate Home XP or compute CEFR, mastery, trends or achievements locally.
  Chart nulls remain gaps; missing skills are unassessed, not zero.
- Use existing semantic colors, flexible content heights and reduced-motion
  behavior. Retain native ink feedback and existing progress transitions;
  root tab changes use one direct 320ms horizontal transition and a sliding
  selection capsule, honoring reduced motion. No per-card entrance animations,
  animated gradients or new UI packages.

## Deeper Reference

Operation errors use one shared Material-styled notification banner, never an
additional error sheet or inline error panel. Banners never offer Retry; retain
recovery on the originating page. Non-error navigation actions such as Open may
remain. Purchase checkout paints a locked, in-button loading state before opening
the store; do not attempt to restyle or suppress Google Play-owned dialogs.
Do not add an app banner for native checkout errors after invoking the store;
preflight, restore and backend failures still use the shared error banner.

Use `docs/design.md` for the current token/component reference, aligned with the
September 27 Premium Blue revamp. When it drifts from implementation, follow the drift
rule above. Product behavior, route ownership and source-of-truth rules are not
defined by visual mockups.
