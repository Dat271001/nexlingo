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

## Deeper Reference

Use `docs/design.md` for the current token/component reference, aligned with the
September 27 Premium Blue revamp. When it drifts from implementation, follow the drift
rule above. Product behavior, route ownership and source-of-truth rules are not
defined by visual mockups.
