# Honest Home Hub Design

Date: 2026-08-17

## Context / Problem

Home should be the authenticated user's truthful launch hub into product
capabilities that exist today.

Current Home already routes to pronunciation, dialogue practice, learning, and
history, but it also contains hardcoded Vietnamese copy and unsupported claims
about vocabulary practice, daily goals, streaks, and progress. Repository
product docs mark learning progression, XP, streaks, daily goals, vocabulary
progress, course progress, levels, and achievements as unknown or unresolved.
Home must not present those concepts as available product behavior.

Evidence:

- `docs/product/PRODUCT.md` and `docs/product/USER_FLOWS.md`
- `lib/app/router/app_router.dart`
- `lib/features/home/presentation/home_page.dart`
- `lib/features/authentication/domain/entities/authenticated_user.dart`
- `lib/features/pronunciation/`
- `test/app/router/app_router_test.dart`

## Goals

- Make Home answer: "What can I practice now?"
- Present sentence pronunciation as the single primary Home call to action.
- Present dialogue practice as a prominent secondary action.
- Present pronunciation history as a smaller utility action.
- Remove or reframe unsupported Home claims.
- Localize all Home user-facing copy through the existing ARB system.
- Preserve existing authenticated shell navigation and existing pronunciation
  routes.
- Keep the increment focused enough for one implementation plan.

## Non-goals

- Do not implement production code before this spec is approved.
- Do not create the implementation plan during the design phase.
- Do not create a feature implementation branch during the design phase.
- Do not add Home async data, a Home repository, Home BLoC, Home Cubit, Home
  use case, backend call, or API contract.
- Do not change pronunciation business logic.
- Do not redesign Learning, Profile, Settings, onboarding, login, register, or
  OTP in this increment.
- Do not solve the temporary login-bypass or real-auth policy issue.
- Do not promote Learning on Home.
- Do not invent XP, streak, vocabulary progress, course progress, levels, daily
  goals, achievements, recommendations, or other learning metrics.
- Do not create shared `AppCard`, `AppFeatureCard`, `AppButton`, or
  `AppScaffold` abstractions in this slice unless a later approved plan proves
  reuse.

## UX Hierarchy

Home uses a practice-first hierarchy:

1. Personalized greeting/header outside the hero.
2. Primary hero for sentence pronunciation practice.
3. Prominent secondary dialogue practice card.
4. Smaller pronunciation history utility action.

The greeting uses existing authenticated session data only. The fallback order
is:

1. `AuthenticatedUser.fullName` when non-empty.
2. `AuthenticatedUser.email` when non-empty.
3. A localized generic greeting.

The current `AuthenticatedUser` model exposes `id`, `fullName`, and `email`.
Do not add profile fields, display-name fields, or auth/session model changes
for Home.

## UI/Component Structure

Keep Home widgets private to `lib/features/home/presentation/home_page.dart`
unless implementation proves reuse and a later plan approves extraction.

The greeting/header is separate from the hero card. It may include the
personalized greeting and a concise page prompt, but it must not include fake
progress or account/profile claims.

The primary hero focuses on:

- a short pronunciation value proposition;
- the promise "Record a sentence and get feedback";
- one primary pronunciation CTA;
- a supporting pronunciation or microphone visual using existing Material
  icons and design tokens.

The dialogue card is visually quieter than the primary hero while remaining a
prominent secondary action. It includes an icon, title, concise description,
and clear tap affordance.

The history action is a compact row or list-tile style utility action. It links
to pronunciation history but does not display recent scores, counts, or last
attempt data because Home does not fetch data in this increment.

Use existing `ThemeData`, `AppColors`, `AppColorScheme`, `AppSpacing`,
`AppRadius`, Material icons, and current button/card conventions. Inspect
`docs/product/COMPONENTS.md`, `DESIGN.md`, and existing pronunciation/auth UI
families before implementation.

## Responsive Behavior

Use the project's existing responsive helpers, breakpoints, and conventions.
Do not introduce Home-specific breakpoints or a second responsive framework.

Phone layout is vertical:

```text
header
-> sentence-pronunciation hero
-> dialogue practice card
-> history utility action
```

Tablet-width layout remains a centered, constrained single column. Do not add a
two-column Home composition in this increment unless a later implementation
plan demonstrates that it is necessary and receives approval.

Use `SafeArea`, scrollable content, and bottom padding that keeps Home content
clear of the floating bottom navigation. Important labels must wrap or adapt
instead of being ellipsized:

- primary CTA label;
- dialogue title;
- history action label.

Ellipsis is acceptable only for genuinely secondary text where wrapping would
harm the layout.

Support narrow phone widths, long localized text, and large text scale. Avoid
fixed card heights for text-heavy Home content.

## Architecture/State/Data Flow

This is a presentation-only Home redesign.

Home consumes:

- existing `SessionBloc` state from the widget tree;
- `AuthenticatedUser.fullName` and `AuthenticatedUser.email` when the state is
  authenticated;
- existing `AppRoutes` route constants.

Home does not own or introduce:

- repository;
- BLoC;
- Cubit;
- use case;
- async data fetch;
- backend or API contract;
- pronunciation domain behavior.

No Home loading, empty, error, retry, or offline state is required because Home
does not fetch data.

## Navigation

Use existing routes only:

- primary sentence pronunciation CTA -> `AppRoutes.pronunciationList`;
- dialogue practice card -> `AppRoutes.pronunciationDialogues`;
- history utility action -> `AppRoutes.pronunciationHistory`.

Preserve the authenticated shell, shell indexes, mobile floating bottom
navigation, tablet `NavigationRail`, route constants, and downstream
pronunciation screens.

Do not link from Home to Learning in this increment.

## Localization

Move all Home user-facing copy into the existing localization system:

- `lib/l10n/arb/app_en.arb`;
- `lib/l10n/arb/app_vi.arb`;
- generated `AppLocalizations` files.

Home copy must be truthful and grounded in verified behavior. It may describe
sentence pronunciation, dialogue practice, and pronunciation history. It must
not claim unfinished learning, progress, streak, XP, vocabulary, course,
achievement, level, recommendation, subscription, or analytics behavior.

Vietnamese and English strings must be layout-safe for wrapping and large text.

## Accessibility

- Tappable Home actions require clear semantic labels that describe their
  destination or action.
- The primary pronunciation CTA must be discoverable as the main Home action.
- Reading and focus order follows the visual order: header, primary hero CTA,
  dialogue action, history action.
- Icon-only controls, if any are used, require tooltips or semantic labels.
- Do not communicate important meaning by color alone.
- Maintain platform-appropriate interactive target sizing by relying on
  existing Material controls and theme constraints.

## Testing Strategy

Use focused widget and router tests.

Required coverage:

- Home renders localized copy instead of hardcoded Vietnamese strings.
- Greeting fallback uses `AuthenticatedUser.fullName`, then
  `AuthenticatedUser.email`, then localized generic greeting.
- Tapping the actual rendered sentence pronunciation CTA navigates to
  `AppRoutes.pronunciationList`.
- Tapping the actual rendered dialogue card navigates to
  `AppRoutes.pronunciationDialogues`.
- Tapping the actual rendered history action navigates to
  `AppRoutes.pronunciationHistory`.
- Home does not render a Learning card or Learning Home link.
- Unsupported XP, streak, vocabulary, daily-goal, course-progress, level, and
  achievement claims are absent.
- Narrow phone widths and large text scale do not produce blocking overflow.
- Tablet-width layout remains centered and constrained in a single column.
- Semantics identify the primary practice action, dialogue action, and history
  action.

Navigation tests must tap the rendered Home controls. Do not replace Home
interaction coverage with direct `router.go(...)` calls.

Verification for implementation should include formatter, analyzer, focused
Home/router tests, the full Flutter test suite, and rendered UI review where
practical for normal, narrow, large-text, and tablet-width states.

## Risks / Constraints

- The current login screen can authenticate a temporary local user. Home must
  use only the current session user fields and must not change auth policy.
- Home must remove unsupported claims without expanding the increment into a
  real learning/progress system.
- Existing Home uses raw visual constants and hardcoded Vietnamese copy; the
  implementation should align touched Home code with existing tokens and ARB
  localization without creating broad design-system abstractions.
- Because Home will not fetch history data, history must be represented as a
  route action only, not as a recent-results preview.
- Rendered UI review should not claim visual correctness for states that were
  not actually inspected.

## Acceptance Criteria

- Home presents a truthful practice-first launch hub.
- Greeting/header sits outside the hero.
- Greeting uses only existing `AuthenticatedUser.fullName` and `email` fields
  with a localized generic fallback.
- Sentence pronunciation is the single primary CTA and routes to
  `AppRoutes.pronunciationList`.
- Dialogue practice is a prominent secondary action and routes to
  `AppRoutes.pronunciationDialogues`.
- Pronunciation history is a smaller utility action and routes to
  `AppRoutes.pronunciationHistory`.
- Home does not promote Learning.
- Home contains no fake XP, streak, vocabulary, course-progress, level,
  achievement, recommendation, or daily-goal claims.
- Home introduces no async data dependency, repository, BLoC, Cubit, use case,
  backend call, or API contract.
- All Home user-facing copy is localized through ARB files.
- Mobile and tablet layouts use existing responsive conventions with a
  centered/constrained single-column tablet layout.
- Important labels wrap or adapt instead of being ellipsized.
- Accessibility semantics are present for all Home actions.
- Tests tap actual rendered Home controls for navigation assertions.
- Formatter, analyzer, focused tests, full tests, and practical rendered UI
  review pass during implementation.
