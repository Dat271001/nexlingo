# Tutor Refactor Plan

- [x] Review full Tutor flow, shared design, state contracts and UX skill guidance.
- [x] Split presentation into bloc/pages/widgets/navigation/overlay.
- [x] Isolate streaming builds, stable list identity and scroll updates.
- [x] Retain drawer state and isolate bubble dragging.
- [x] Refine neutral chat, composer, prompts and history UI.
- [x] Add regression/render tests, format, analyze and verify.

Verification (2026-11-27): 85 Tutor tests and 317 related Home/router/connection
tests passed. Six render/isolation tests passed again after lint cleanup.
`flutter analyze --no-pub lib test` and scoped formatter checks passed. Reviewed
light/dark, narrow/large-text, drawer and keyboard PNGs. No fresh app build or
real-device raster benchmark was run.
