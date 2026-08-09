# Nexlingo Agent Instructions

## Mandatory Reading

For meaningful feature/UI work, read these before proposing or implementing:

- `docs/product/PRODUCT.md`
- `docs/product/UX_PRINCIPLES.md`
- `docs/product/USER_FLOWS.md`
- `docs/product/SCREEN_CONTRACTS.md`
- `DESIGN.md`
- `docs/product/COMPONENTS.md`
- `README.md`
- `docs/architecture-boundaries.md`
- `docs/feature-template.md`
- `docs/responsive-layout.md`
- relevant `docs/superpowers/specs/*` and `docs/superpowers/plans/*`

## Required Feature/UI Workflow

Use applicable Superpowers skills. For meaningful feature/UI tasks, follow:

requirement -> product context -> user goal -> complete user journey -> affected screens -> screen contract -> applicable state analysis -> UI/UX specialist analysis where available and relevant -> DESIGN.md/component check -> Superpowers design/spec approval -> implementation plan -> implementation -> analyzer/tests -> rendered UI review -> fixes -> verification.

Do not implement a requested screen in isolation. Inspect related routes, screens, BLoCs, repositories, models, localization, tests, and components first.

## Source-Of-Truth Priority

Priority order:

1. Explicit user requirements.
2. Known / Verified product behavior.
3. Existing application behavior and architecture.
4. `PRODUCT.md`, `USER_FLOWS.md`, and `UX_PRINCIPLES.md`.
5. `DESIGN.md` and the implemented design system.
6. UI/UX specialist recommendations.

## UI/UX Specialist Governance

Use an available UI/UX specialist skill for meaningful UI analysis or review where relevant. Treat it as an advisor, not product truth. Adapt recommendations to Flutter/mobile constraints and reject recommendations that invent unsupported product behavior or apply web/desktop-only patterns.

If no suitable UI/UX skill is available, continue with repository UX principles, `DESIGN.md`, existing components, and Superpowers reasoning.

## Product Behavior Boundary

Agents may complete UX behavior autonomously when it does not change product semantics: loading presentation, empty presentation, understandable errors, retry UI for existing retryable operations, validation feedback, duplicate-submit prevention, layout/responsiveness, accessibility, localization-safe layout, keyboard/focus handling, SafeArea, long-text handling, interaction feedback, and navigation clarity inside an already-supported flow.

Agents may not invent new capabilities, business states, backend contracts, persistence/offline semantics, roles, permissions, learning/progress rules, AI behavior, analytics requirements, destructive/irreversible actions, or changes to established business outcomes.

Material unknowns must be recorded in the Superpowers design/spec and approved before implementing the affected behavior.

## Verification

For docs-only work, verify scope, links, and consistency. For code/UI work, also run formatter, analyzer, relevant tests, rendered UI review where practical, fixes, and final verification. Do not claim visual correctness without rendered evidence when no rendered evidence was inspected.

## Feature Definition of Done

For each feature, apply the relevant checks:

- Product goal is understood; existing flows, screens, and components are inspected.
- The complete user journey and affected screens are considered, with a screen contract/state matrix recorded in the Superpowers spec.
- Materially blocking unknowns are approved before affected behavior is implemented.
- The primary action and exits are clear; navigation has no dead ends.
- Applicable loading, empty, error, retry, validation, submission, and duplicate-submit prevention states are handled.
- SafeArea, keyboard, long text, small screens, and large text are considered where applicable.
- Layout is accessibility- and localization-safe; existing tokens and components are used.
- No unsupported business capability is invented.
- Formatter, analyzer, and relevant tests pass; rendered UI is reviewed where practical, and visual or interaction issues are fixed.
