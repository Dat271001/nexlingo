# Flutter Product Development System Design

Date: 2026-08-09

## Goal

Create a minimal documentation and workflow source of truth so future Codex
feature/UI tasks reason about the complete Nexlingo mobile product experience
before implementation.

The system must help future work follow this sequence:

```text
requirement
-> understand existing product context
-> identify user goal
-> analyze complete user journey
-> derive affected screens
-> screen contract
-> applicable state matrix
-> UI/UX specialist analysis where available and relevant
-> check against DESIGN.md and existing components
-> Superpowers design/spec approval
-> implementation plan
-> implementation
-> analyzer/tests
-> rendered UI
-> UI/UX visual review where useful
-> fixes
-> verification
```

## Approved Scope

The implementation plan for this slice should create or update only these
project workflow/source-of-truth files:

```text
AGENTS.md
DESIGN.md
docs/product/PRODUCT.md
docs/product/UX_PRINCIPLES.md
docs/product/USER_FLOWS.md
docs/product/SCREEN_CONTRACTS.md
docs/product/COMPONENTS.md
```

This slice is documentation/workflow only.

Do not refactor Dart code, restructure the design system, add packages,
introduce Widgetbook/golden-test infrastructure, create a custom Codex skill,
or modify application behavior.

## Existing Context To Reuse

Future docs should reference and reconcile existing project sources rather than
duplicating them:

- `README.md`: stack, architecture, run/test commands, current product summary.
- `docs/architecture-boundaries.md`: feature-first clean architecture rules.
- `docs/feature-template.md`: feature folder and implementation shape.
- `docs/responsive-layout.md`: Flutter-native responsive approach.
- `docs/design.md`: deeper visual design-system reference.
- `docs/superpowers/specs/*` and `docs/superpowers/plans/*`: prior approved
  feature decisions and implementation plans.

Repository inspection found the app already has feature-first clean
architecture, `flutter_bloc`, `go_router`, `get_it`/`injectable`, strict
analyzer settings, English/Vietnamese localization, responsive helpers,
design-system foundations, shared loading/empty/error widgets, and a developed
pronunciation practice vertical.

## Document Responsibilities

### `AGENTS.md`

Mandatory workflow instructions for future agents working in this repository.
It should require agents to:

- read the product/design/workflow docs before meaningful feature/UI work;
- use applicable Superpowers skills;
- inspect related routes, screens, BLoCs, repositories, models, localization,
  tests, and components before designing new UI;
- reason from user goal and journey before creating a screen;
- include screen contracts and applicable-state analysis in the Superpowers
  spec for task-local feature/UI work;
- use an available UI/UX specialist skill for meaningful UI analysis/review
  where relevant, while treating it as advisory rather than product truth;
- run formatting, analyzer, relevant tests, rendered UI review where practical,
  and final verification before completion.

### `DESIGN.md`

Canonical visual-design entrypoint and mandatory rule layer.

It must not duplicate token tables from `docs/design.md`. It should instead
point to `docs/design.md` as the deeper reference and to actual implementation
tokens/components under `lib/design_system/` and `lib/shared/`.

When documentation and implementation disagree:

```text
Implement consistently with the current system now;
resolve system drift deliberately later.
```

Current implemented tokens/components are used for immediate code consistency,
but they are not automatically permanent product truth. Mismatches must be
recorded as design drift and proposed for explicit alignment.

### `docs/product/PRODUCT.md`

Evidence-based product source of truth. It should describe Nexlingo as a
Flutter mobile English-learning app with bilingual English/Vietnamese support,
authentication/onboarding, shell navigation, settings, and a developed
pronunciation practice vertical.

Known domains include auth/session, onboarding, shell navigation,
pronunciation exercises, dialogue pronunciation practice, pronunciation
history/detail, theme/language settings, and thin or unresolved learning/profile
areas.

Unknown business decisions must be clearly marked instead of guessed.

### `docs/product/UX_PRINCIPLES.md`

Mobile UX rules for:

- screen purpose and next action clarity;
- primary/secondary/destructive actions;
- loading, empty, error, retry, validation, disabled, and submission states;
- duplicate-submit prevention;
- SafeArea, back navigation, keyboard/focus behavior, scrolling, touch targets,
  long text, text scaling, localization-safe layout, and accessibility.

Applicable-state analysis must not force unsupported product behavior. For
example, offline presentation for a network failure may be appropriate, but
offline caching/persistence must not be invented unless already supported or
explicitly required.

### `docs/product/USER_FLOWS.md`

Journey-level flow reference, not a rigid product specification.

Each section should distinguish:

- `Known / Verified`: behavior directly supported by code, docs, tests, routes,
  BLoCs, repositories/services, or prior Superpowers specs.
- `Inferred From Current Implementation`: candidate behavior implied by current
  UI/demo surfaces. It may inform proposals, but must not be silently promoted
  into confirmed business rules.
- `Unknown / Unresolved`: business decisions future agents must not invent.

Known behavior may be relied on. Inferred behavior may inform proposals.
Unknown behavior must not be invented.

Where practical, known flows should cite lightweight evidence such as a route,
Bloc/state flow, repository/service, test, existing design/spec, or
documentation file.

Flow entries should use:

```text
Entry point -> Screen/action -> Decision -> Screen/action -> Success
```

The first implementation of `USER_FLOWS.md` should cover these evidence-based
baseline flows:

- onboarding/auth/session;
- shell/main navigation;
- pronunciation exercise selection;
- recording -> assessment submission -> result;
- pronunciation failure/retry paths;
- dialogue pronunciation practice;
- pronunciation history -> detail;
- theme/language settings.

Thin or placeholder learning/profile areas should be recorded as
`Inferred From Current Implementation` or `Unknown / Unresolved`, not expanded
into invented product flows.

Alternatives and edge cases should be applicability-based, not mechanically
attached to every flow.

### `docs/product/SCREEN_CONTRACTS.md`

Task-local screen contract and state matrix system.

Screen contracts usually belong inside each task's Superpowers spec. Permanent
feature documentation should be created only when feature complexity or
long-term product value justifies it.

Contract template:

```text
Screen:
Feature:
Evidence:
Purpose:
Entry points:
User goal:
Primary action:
Secondary actions:
Required data:
Optional data:
Navigation:
States considered:
Validation:
User feedback:
Accessibility:
Reusable components:
Unknown business decisions:
```

`Evidence` may include the evidence tier:

```text
Known / Verified
Inferred From Current Implementation
Unknown / Unresolved
```

Applicable state matrix:

```text
State | Applies? | Existing support | UX decision
Loading
Success
Empty
Error
Retry
Offline
Disabled
Long text
Small screen
Large text scale
Keyboard visible
Slow network
Submission in progress
Submission success
Submission failure
Permission denied
```

Unresolved decisions block implementation only when they materially affect
business behavior, navigation, permissions, required data/backend contracts,
persistence semantics, irreversible actions, or the user's final outcome.
Minor UX details that do not change product semantics may be resolved
proactively using `UX_PRINCIPLES.md` and `DESIGN.md`.

### `docs/product/COMPONENTS.md`

Small, scannable registry of meaningful reusable/shared components and design
primitives, not a catalog of every feature-local widget.

Include component families where useful:

- design-system primitives: `AppColors`, `AppColorScheme`, `AppTypography`,
  `AppSpacing`, `AppRadius`, `AppTheme`, `AppThemeExtensions`;
- responsive/layout helpers: `ResponsiveBuilder`, `ResponsiveInfo`,
  `DeviceClass`, `ContentConstraints`, shared constraints;
- shared state widgets: `AppEmptyState`, `AppErrorState`,
  `AppLoadingIndicator`, `AppSectionHeader`;
- auth feature-local reusable family: auth background/card/header/text
  field/primary button/navigation prompt;
- pronunciation feature-local reusable families: result/detail/history,
  recording controls, feedback chips/cards, upload/error panels.

The absence of a shared `AppCard`, `AppButton`, or `AppScaffold` is not
permission to create one during unrelated feature work. Add a shared abstraction
only when there is demonstrated reuse or a clear product-level pattern.

## Autonomy Boundary

Agents may complete UX behavior autonomously when it does not change product
semantics:

- loading presentation;
- empty presentation;
- understandable error presentation;
- retry UI when an existing operation can be retried;
- validation feedback;
- duplicate-submit prevention;
- layout/responsiveness;
- accessibility;
- localization-safe layout;
- keyboard/focus handling;
- SafeArea;
- long-text handling;
- interaction feedback;
- navigation clarity within an already-supported flow.

Agents may not invent product behavior:

- new capabilities;
- new business states;
- new backend contracts;
- new persistence/offline semantics;
- new roles/permissions;
- new learning/progress rules;
- new AI behavior;
- new analytics requirements;
- new destructive/irreversible actions;
- changes to established business outcomes.

If an unknown decision materially changes business behavior, navigation,
permissions, required data/backend contract, persistence semantics,
irreversible actions, or the user's final outcome, record it in the
Superpowers design/spec as unresolved and obtain approval before implementing
that behavior.

## UI/UX Specialist Governance

For meaningful UI work, use an available UI/UX specialist skill, such as UI UX
Pro Max, where relevant to analyze interaction design, information hierarchy,
visual hierarchy, accessibility, and rendered UI quality.

The UI/UX skill is an advisor and reviewer, not the source of product truth.
Its recommendations must be evaluated in this priority order:

```text
explicit requirements
-> Known / Verified product behavior
-> existing application behavior and architecture
-> PRODUCT / USER_FLOWS / UX_PRINCIPLES
-> DESIGN.md and implemented design system
-> UI/UX skill recommendations
```

UI/UX recommendations must be adapted to Flutter/mobile constraints. They must
not introduce unsupported business behavior, override established product
behavior, or blindly apply web/desktop patterns.

If no suitable UI/UX skill is available, continue using repository UX
principles, `DESIGN.md`, existing components, and Superpowers reasoning.

## Testing And Visual Review

Use the current project testing approach: unit tests, BLoC tests,
repository/DTO tests, widget tests, router tests, and responsive/layout tests
where relevant.

Test according to risk. Review states according to applicability. Do not invent
product behavior to satisfy a checklist.

For UI work, visual review must not be only a happy-path screenshot when other
states are applicable. Where practical, review representative rendered states:

- normal/success;
- loading;
- empty;
- error;
- long content;
- narrow device;
- keyboard/form state.

If the environment supports rendering, emulator, or screenshot inspection, use
it. If rendering is genuinely unavailable, record that limitation and use the
strongest available fallback, such as widget tests, responsive/layout tests,
code inspection against `DESIGN.md`, existing screenshot/reference comparison,
and analyzer/test evidence.

Do not claim visual correctness without rendered evidence when no rendered
evidence was inspected.

## UI/Feature Definition Of Done

Use this as a feature-scoped checklist. Only relevant items apply.

```text
[ ] Product goal is understood.
[ ] Existing related flows/screens/components were inspected.
[ ] User journey and affected screens were considered.
[ ] Screen contract/state matrix were included in the Superpowers spec.
[ ] Materially blocking unknown business decisions were recorded and approved before implementing the affected behavior.
[ ] Primary action and exits are clear.
[ ] Loading/empty/error/retry/validation/submission states are handled where applicable.
[ ] Duplicate submissions are prevented where needed.
[ ] Navigation does not create dead ends.
[ ] SafeArea, keyboard, long text, small screens, and large text scale are considered where applicable.
[ ] Accessibility and localization-safe layout are considered.
[ ] Existing design tokens/components are used.
[ ] No unsupported business capability was invented.
[ ] Formatter/analyzer/relevant tests pass.
[ ] Rendered UI review was performed where practical.
[ ] Visual/interaction issues found in review were fixed.
```

## Follow-Up Backlog

These are observations from repository inspection. They are recommendations for
later explicit plans, not work for this slice.

### Design Drift

- `docs/design.md` contains older audit notes that may not match current
  implemented blue-led `AppColors`.
- Some screens/widgets use raw visual constants for colors, font sizes, radii,
  shadows, and icon dimensions outside the design-system token layer.

### Localization

- Several feature screens contain hardcoded Vietnamese copy instead of ARB
  localization.
- Some older inspected text appeared mojibake in terminal output and should be
  checked in rendered UI and ARB/source encoding before copy cleanup.

### Component Reuse

- Shared components cover loading, empty, error, and section headers, but there
  is no shared app scaffold, card, button, input, status badge, skeleton, sheet,
  dialog, or offline component yet.
- New shared abstractions should be introduced only when real reuse or a clear
  product-level pattern is demonstrated.

### Architecture/Maintainability

- `PronunciationDialogueDetailScreen` is very large and may benefit from a
  focused decomposition plan later.
- Some feature-local presentation patterns are mature enough to document as
  reusable families before extracting code.

### Product Ambiguity

- Offline semantics are unconfirmed beyond network failure mapping/retry
  presentation. Do not add caching or offline persistence without requirements.
- The current login screen includes a temporary bypass path. Treat it as
  implementation state, not settled authentication product policy.
- Real learning progression, XP/streak rules, profile depth, subscriptions,
  analytics, and personalized recommendations remain unresolved.

### Testing/Visual Verification

- UI review should cover representative applicable states, not only successful
  rendering.
- No golden-test or Widgetbook infrastructure should be introduced until a
  later plan proves enough value for this repository.

## Non-Goals

- No Dart behavior changes.
- No design-system refactor.
- No package additions.
- No new testing infrastructure.
- No custom Codex skill.
- No permanent feature-specific docs unless justified by future feature scope.
