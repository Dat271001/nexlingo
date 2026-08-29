# Bootstrap, Session, Onboarding, And Placement Stabilization Design

## Context / Problem

Nexlingo now has real backend authentication, secure token persistence,
session restoration, backend onboarding endpoints, and a placement test flow.
The remaining problem is orchestration: startup, app-intro state,
authenticated onboarding resolution, and placement entry are not yet a single
deterministic product flow.

Repository evidence:

- `lib/bootstrap.dart` starts the app, loads theme/locale preferences, creates
  `SessionBloc`, and dispatches `SessionRestorationRequested`.
- `lib/app/router/app_router.dart` redirects from `SessionState`; router
  redirects do not currently call APIs or read storage directly.
- `SessionBloc` restores auth and calls `OnboardingRepository.getStatus()`,
  but collapses incomplete onboarding into a broad `onboardingRequired` state.
- `OnboardingPage` currently fetches `/api/v1/onboarding/status` again and
  dispatches `PlacementTestStarted()` immediately when placement is incomplete.
- `PlacementTestBloc` owns placement question, answer, recording, submit, and
  result behavior.
- `TokenManager`, `TokenStorage`, `SecureTokenStorage`,
  `AuthInterceptor`, and `TokenRefreshCoordinator` already provide the secure
  token and refresh foundation.
- `StorageKeys.onboardingCompleted` still exists from an older local
  onboarding model, but backend onboarding status is now the source of truth.
- Existing localization includes public intro-style copy
  (`onboardingPage1Title`, `onboardingSkip`, `onboardingGetStarted`), but no
  current public App Intro route/screen is wired before authentication.
- Cached OpenAPI from 2026-08-29 includes `/api/v1/onboarding/status`,
  `/placement-test/start`, `/submit-answer`, `/pronunciation/submit-answer`,
  `/complete`, and `/result`. It exposes status fields such as
  `placementTestCompleted`, `goalSurveyCompleted`, `settingsCompleted`,
  `onboardingCompleted`, `nextStep`, `stepNumber`, `totalSteps`,
  `placementCefrLevel`, `dailyGoalXp`, and `roadmapGenerated`.

This cycle refactors the current implementation. It must not rebuild
authentication or placement from scratch.

## Approved Architecture

Use **Approach 1.5**:

```text
SharedPreferences AppPreferences
        |
FlutterSecureStorage TokenStorage
        |
        v
SessionBloc
        |
        +-- auth/session resolution
        |
        +-- invokes focused onboarding resolver
                        |
                        v
              OnboardingStatusResolver
                        |
                        v
                  typed destination
                        |
                        v
                     Router
```

`SessionBloc` remains the router-facing session/auth gate. Onboarding-status
interpretation moves into a small focused resolver/coordinator so `SessionBloc`
does not become a monolith.

`PlacementTestBloc` remains feature-specific and continues to own placement
question/answer/recording/submission/result behavior.

## Goals

- Add/reuse a public App Intro flow now, before authentication.
- Persist only `hasSeenAppIntro` as non-sensitive installation-level state in
  `SharedPreferences`.
- Keep auth tokens in `FlutterSecureStorage` through the existing
  `TokenManager` / `TokenStorage` abstraction.
- Resolve startup through one coherent bootstrap/session flow.
- Avoid Login flash during token refresh and Home flash before onboarding
  status is known.
- Resolve backend onboarding status before entering the authenticated shell.
- Extract onboarding status interpretation from page widgets.
- Remove page-owned global onboarding resolution from `OnboardingPage`.
- Add an explicit placement intro/resume entry before placement questions.
- Ensure placement start is invoked only after an explicit user action.
- Keep onboarding status failures recoverable while the session is still valid.
- Improve placement question loading so content is not blanked unnecessarily
  between questions.
- Preserve current backend contracts and design system conventions.

## Non-Goals

- Do not rebuild auth, token refresh, Dio, or secure storage architecture from
  scratch.
- Do not introduce a second token manager, refresh coordinator, Dio contract,
  or auth repository.
- Do not store access tokens, refresh tokens, passwords, auth headers, or
  sensitive session data in `SharedPreferences`.
- Do not persist backend onboarding truth locally.
- Do not calculate placement results locally.
- Do not change backend endpoints or invent backend fields/status values.
- Do not add a new carousel after the public App Intro unless an existing
  public intro surface already supports it.
- Do not move placement question/answer/submission logic into `SessionBloc`.
- Do not make router redirects perform storage reads, token refresh, `/me`,
  `/onboarding/status`, or placement start calls.
- Do not redesign Login, Register, OTP, Home, Settings, Profile, Learning, or
  pronunciation flows beyond what this startup/onboarding stabilization needs.
- Do not introduce Widgetbook, golden infrastructure, new packages, analytics,
  offline semantics, or new learning/progress rules.

## Product Concepts

Public App Intro and authenticated backend onboarding are different product
concepts.

Public App Intro:

- Installation-level local experience shown before authentication.
- Stored only as `hasSeenAppIntro` in `SharedPreferences`.
- Missing or false means show App Intro.
- Set true only after explicit completion, such as Get Started/Continue or an
  existing Skip action if that UI supports skip.
- Logout must not clear this flag.

Authenticated backend onboarding:

- Account-level flow after authentication.
- Source of truth is `GET /api/v1/onboarding/status`.
- Includes placement test, goal survey, settings, and onboarding complete.
- Must not be represented by `hasSeenAppIntro`.

## Startup State Machine

Target startup flow:

```text
App launch
-> bootstrap resolving
-> read hasSeenAppIntro
-> if false/missing: Public App Intro
-> App Intro completion persists true
-> resolve persisted auth session
-> no usable credentials: Login
-> usable/refreshable credentials: restore authenticated session
-> authenticated: resolve backend onboarding status
-> route to placement intro/resume, goal survey, settings, or main app
```

Expired access token flow:

```text
expired access token
-> existing single-flight refresh
-> refresh success persists rotated/new tokens
-> restore authenticated session
-> resolve onboarding status
```

Refresh failure flow:

```text
refresh failure
-> clear secure auth state
-> unauthenticated session state
-> router displays Login
```

The user must not see Login while refresh is still resolving, and must not see
Home before backend onboarding status is resolved.

## Persistence

Introduce or reuse a focused `AppPreferences` abstraction backed by
`SharedPreferences`.

Required responsibility:

- read `hasSeenAppIntro`;
- persist `hasSeenAppIntro = true` after explicit App Intro completion.

Forbidden responsibilities:

- tokens;
- passwords;
- auth/session data;
- backend onboarding completion;
- placement status;
- placement CEFR level;
- backend `nextStep`;
- goal/settings completion.

Widgets and router redirects must not read `SharedPreferences` directly.
Load app-intro state during bootstrap/session resolution and expose the result
through application/session state.

`FlutterSecureStorage` remains token persistence only through the existing
`TokenStorage` and `TokenManager`. Do not read secure storage from widgets,
router redirects, or normal builds. Runtime token/session state remains owned
by the existing auth/session layer.

## Onboarding Status Resolver

Add a focused resolver/coordinator with a responsibility equivalent to:

```text
fetch /api/v1/onboarding/status
-> map backend response
-> return typed onboarding destination/state
```

The resolver:

- depends on the existing `OnboardingRepository`;
- returns a typed destination/state to `SessionBloc`;
- interprets actual backend fields such as `onboardingCompleted`,
  `placementTestCompleted`, `goalSurveyCompleted`, `settingsCompleted`, and
  `nextStep`;
- keeps raw `nextStep` evidence where useful for diagnostics/tests;
- treats status failures as recoverable onboarding-resolution failures while
  authentication remains valid;
- does not perform navigation;
- does not own placement question behavior;
- does not start placement tests.

Destination concepts:

- public app intro required;
- unauthenticated;
- resolving auth/session;
- resolving onboarding;
- placement intro;
- placement resume intro;
- goal survey;
- settings;
- main app;
- recoverable onboarding status failure.

The exact Dart names may differ, but tests and state names must preserve these
business distinctions.

## SessionBloc Responsibility

`SessionBloc` remains the single router-facing state owner for startup/auth
gating.

It coordinates:

- app-intro preference resolution;
- auth/session restoration;
- refresh-result outcome through the existing auth stack;
- authenticated user state;
- onboarding destination resolution through the focused resolver;
- logout/session expiration transitions.

It must not:

- directly parse placement questions;
- submit placement answers;
- own recording state;
- calculate placement results;
- call placement start as part of entering onboarding;
- become a large onboarding form BLoC.

After Login success, existing Login presentation still hands the authenticated
user to `SessionBloc`. `SessionBloc` then resolves onboarding before router
allows the protected shell. LoginPage must not directly navigate to Home.

Logout uses the existing `LogoutUseCase`. Local secure token/session cleanup is
mandatory regardless of remote logout outcome. Logout must not clear
`hasSeenAppIntro`.

## Router

Router redirects remain state-driven.

Router may consume:

- resolved `SessionBloc`/application state;
- route path;
- static route metadata.

Router must not:

- read `SharedPreferences`;
- read `FlutterSecureStorage`;
- refresh tokens;
- call `/auth/me`;
- call `/onboarding/status`;
- call placement start;
- infer backend onboarding truth from local flags.

Required routing outcomes:

- missing/false `hasSeenAppIntro` -> public App Intro;
- unauthenticated after intro -> Login/Register auth flow;
- resolving auth/session/onboarding -> one bootstrap resolving surface;
- authenticated incomplete placement -> authenticated onboarding route showing
  placement intro/resume;
- authenticated goal/settings step -> authenticated onboarding route showing
  that step;
- onboarding complete -> authenticated shell/Home;
- onboarding status recoverable failure -> onboarding retry state, not Login;
- session expiration/refresh failure -> Login after secure cleanup.

There must be no redirect loop, no Login flash during refresh, and no Home
flash before onboarding status is known.

## Public App Intro

Inspect existing onboarding/carousel UI before implementation. Current
evidence shows localization strings for a public-style intro but no production
public App Intro screen currently wired before authentication.

Implementation should reuse existing copy, tokens, and auth/onboarding visual
language where suitable. If no suitable public intro screen exists, create a
small focused public intro surface rather than reusing authenticated
`OnboardingPage`.

Requirements:

- show before authentication only when `hasSeenAppIntro` is missing/false;
- use existing localized onboarding intro copy where truthful;
- remove/reword any unsupported progress/streak claims if reused copy implies
  unverified learning metrics;
- offer explicit completion action;
- optional skip only if existing product copy/UX already supports it;
- persist `hasSeenAppIntro = true` only after explicit completion/skip;
- after completion, continue to auth resolution/Login without clearing tokens
  or backend onboarding status;
- support small phones, large text, localization, and tablet max-width.

## Authenticated Onboarding Page

`OnboardingPage` should render already-resolved onboarding destination rather
than fetch global status independently on initial entry.

Remove/refactor current page-owned behavior:

```text
OnboardingPage initState
-> getStatus()
-> if placement incomplete, dispatch PlacementTestStarted()
```

After this cycle:

- one clear owner fetches `/onboarding/status`;
- pages consume resolved status/destination;
- status is refreshed only after meaningful completion events such as
  placement completed, goal survey submitted, settings submitted, onboarding
  completed, or manual retry;
- status failure while authenticated renders a recoverable retry state;
- placement questions remain in `PlacementTestBloc`.

## Placement Intro And Resume

Placement must have an explicit entry screen before questions.

For placement not started:

- render a compact placement intro;
- primary CTA: localized "Start survey" / "Bắt đầu khảo sát";
- tapping CTA is the first time `/placement-test/start` may be called;
- the CTA shows button loading immediately;
- success transitions to question UI without a separate full-screen loading
  page.

For placement in progress:

- render the same compact entry surface or an equivalent resume intro;
- primary CTA: localized "Continue placement test" /
  "Tiếp tục bài kiểm tra";
- do not create another placement session.

Material API constraint:

- Current cached OpenAPI status schema exposes booleans and `nextStep`, but
  does not clearly expose a placement session id or explicit placement
  `NOT_STARTED` / `IN_PROGRESS` enum.
- Implementation must re-fetch the latest OpenAPI and inspect runtime contract
  evidence before coding resume behavior.
- If the backend does not provide a resume-safe contract, implementation must
  stop and record the blocker instead of guessing, calling deprecated
  `/next-question` without a session id, or creating a duplicate session.
- If `POST /placement-test/start` is verified by backend contract/tests to be
  idempotent/resume-safe, it may be used behind the resume CTA; this must be
  documented in tests and product docs as verified behavior, not assumed.

## Placement Intro Back / Logout

Back on authenticated placement intro/resume does not perform normal back
navigation.

Flow:

```text
Back
-> logout confirmation dialog
-> Cancel: dismiss, remain on placement intro/resume
-> Confirm: existing LogoutUseCase
-> remote logout when applicable
-> mandatory local secure credential cleanup
-> reset authenticated/onboarding/placement transient state
-> SessionBloc unauthenticated
-> router displays Login
```

Do not manually navigate to Login before session state is cleared.
`hasSeenAppIntro` remains true after logout.

## Placement Question UX

Preserve the existing placement question structure:

- header;
- progress;
- question prompt/content;
- answer options or input/recording controls;
- contextual failure;
- bottom/primary CTA.

Improve interaction behavior where current implementation blanks or replaces
usable content unnecessarily:

- selecting an answer is instant and local;
- submitting keeps the current question visible;
- Continue/Submit button shows loading immediately;
- duplicate submit is prevented;
- submit failure keeps the current question and selected answer when
  applicable;
- retry repeats the failed action without forcing a full placement restart;
- success transitions to next question with lightweight motion.

Use simple animation only:

- answer selection: about 120-180 ms;
- question transition: about 160-220 ms;
- progress transition: about 180-250 ms.

Avoid raster-heavy effects such as blur, shader masks, animated gradients,
large opacity trees, or large shadows.

## Loading And Error Policy

Full-screen loading is for true bootstrap only, where there is no stable
content available yet.

Once a stable page is visible, use contextual loading:

- Login/Register/Change Password: existing button loading;
- App Intro completion: button/action feedback if asynchronous persistence is
  visible to the user;
- Placement start/resume: CTA loading;
- Placement submit: CTA loading while question remains visible;
- Goal/settings submit: CTA loading;
- Logout confirmation: dialog action loading if needed;
- onboarding status refresh failure: compact retry state.

Onboarding status failure while session remains authenticated is not an auth
failure. It must not log out the user. Show a recoverable error with Retry.
Only real authentication/refresh failure sends the user to Login.

## Data And Backend Contracts

Use the production OpenAPI as source of truth:

`https://english-app-backend-production.onrender.com/v3/api-docs`

Before implementation, re-fetch it and compare current Flutter DTO/API models
against current schemas for:

- `/api/v1/onboarding/status`;
- `/api/v1/onboarding/placement-test/start`;
- `/api/v1/onboarding/placement-test/submit-answer`;
- `/api/v1/onboarding/placement-test/pronunciation/submit-answer`;
- `/api/v1/onboarding/placement-test/complete`;
- `/api/v1/onboarding/placement-test/result`;
- any verified resume-safe contract.

Do not invent enum/status names, session identifiers, request fields, or
business rules that are not present in code/docs/API evidence.

The existing `/placement-test/next-question` endpoint is marked deprecated in
cached OpenAPI. Do not introduce new dependency on it unless the latest
verified backend contract leaves it as the only supported resume-safe path and
the required `sessionId` is available from verified state.

## UI / Responsive / Accessibility

Use existing `DESIGN.md`, implemented tokens, and local component patterns:

- `ThemeData` / `ColorScheme`;
- `AppSpacing`;
- `AppRadius`;
- existing shared loading/error widgets where appropriate;
- existing Material buttons, cards, dialogs, text fields, and route patterns.

Keep App Intro and Placement Intro compact, clear, and production-ready.
Avoid giant illustrations, oversized titles, excessive empty space, heavy
gradients, blur/glass, and unrelated visual styles.

Required responsive review:

- small Android phone;
- normal phone;
- iPhone-sized viewport;
- large phone;
- tablet width with constrained reading width;
- large text scale;
- long localized text.

Accessibility requirements:

- clear primary action labels;
- no dead-end onboarding surfaces;
- focus order follows visible reading/action order;
- buttons and input controls remain reachable with large text;
- dialogs have clear cancel/confirm actions;
- recoverable errors are visually and semantically distinct from field errors;
- no important copy is clipped.

## Performance

Avoid excessive startup and placement work:

- no repeated `SharedPreferences` reads from router builds;
- no repeated secure-storage reads from widgets/router/normal API calls;
- no duplicate `/auth/me` calls during one restore;
- no duplicate `/onboarding/status` calls for one destination resolution;
- no duplicate placement start call on entering onboarding;
- no duplicate submit on rapid taps;
- no broad page rebuilds for answer selection when smaller rebuild scopes fit.

Prefer existing Freezed state, `BlocSelector`, `BlocBuilder(buildWhen:)`,
`BlocListener`, and `const` widgets where they improve focused rebuilds without
creating unnecessary abstraction.

## Security

- Tokens remain only in secure storage through `TokenStorage`.
- Passwords are never persisted.
- Auth headers and tokens are not logged.
- Existing redaction and query stripping must not be weakened.
- Logout must clear local secure credentials even if remote logout fails.
- Public App Intro persistence must not leak account/session information.

## Product Source-Of-Truth Updates

Implementation should update product docs only where behavior becomes newly
verified or current statements become stale:

- `docs/product/PRODUCT.md`: record public App Intro as local
  installation-level state; record backend onboarding as account-level source
  of truth; keep unresolved boundaries around unsupported learning metrics and
  resume semantics if not verified.
- `docs/product/USER_FLOWS.md`: update Auth/Session/Onboarding flow with the
  resolved startup path, placement intro/resume behavior, recoverable status
  failure, and logout preserving App Intro state.

Do not broadly rewrite unrelated pronunciation, Home, Learning, Profile, or
Settings documentation.

## Testing Strategy

Use TDD during implementation. RED states must be behavioral failures, not
missing-symbol compile errors used as a substitute for behavior.

Persistence tests:

- missing/false `hasSeenAppIntro` leads to App Intro;
- true `hasSeenAppIntro` continues to auth resolution;
- false `hasSeenAppIntro` plus an existing valid persisted secure session
  shows App Intro first, then explicit App Intro completion preserves secure
  tokens and continues to session restoration and authenticated onboarding
  resolution;
- completing App Intro persists true;
- logout does not clear App Intro flag;
- tokens are not written to `SharedPreferences`;
- backend onboarding truth is not written to `SharedPreferences`.

Session/router/bootstrap tests:

- first install -> App Intro;
- intro completed + no credentials -> Login;
- valid stored token/session -> onboarding resolution;
- expired access + refresh success -> no Login flash -> onboarding resolution;
- expired access + refresh failure -> secure cleanup -> Login;
- authenticated + onboarding complete -> Home shell;
- authenticated + onboarding status failure -> retry state, not Login;
- no Home flash before onboarding resolution;
- no redirect loop.

Onboarding resolver tests:

- status complete -> main app destination;
- placement incomplete with verified not-started evidence -> placement intro;
- placement in progress with verified resume evidence -> placement resume intro;
- placement complete + goal incomplete -> goal survey;
- goal complete + settings incomplete -> settings;
- unknown `nextStep` or internally inconsistent onboarding status ->
  recoverable unsupported/ambiguous onboarding state with raw backend evidence
  preserved and Retry available. Do not guess another onboarding destination.

Placement intro/resume tests:

- placement intro renders without calling start;
- start CTA calls start exactly once;
- start failure keeps intro and shows retry/failure;
- resume CTA uses only verified resume-safe contract;
- resume does not create duplicate session;
- Back opens logout confirmation;
- cancel remains on intro;
- confirm uses existing logout flow and preserves `hasSeenAppIntro`.

Placement question tests:

- answer selection is instant;
- submit keeps current question visible while loading;
- duplicate submit is prevented;
- submit failure keeps current question and selected answer where applicable;
- retry repeats failed action;
- question transition renders next question;
- existing listening/pronunciation/result tests remain covered.

Rendered-state review:

- App Intro normal/narrow/large text/tablet;
- placement intro normal/narrow/large text/tablet;
- placement resume intro if supported by verified backend contract;
- placement question submitting/failure/long content;
- onboarding status recoverable failure;
- logout dialog.

Verification:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test <focused auth/session/onboarding/placement/router tests>
fvm flutter test
git diff --check
```

Run generation commands only when related generated inputs changed, but final
verification must prove generated files are current.

## Acceptance Criteria

- App launch uses one deterministic bootstrap/session flow.
- Missing/false `hasSeenAppIntro` shows public App Intro before auth.
- Explicit App Intro completion persists true.
- Logout preserves `hasSeenAppIntro`.
- Tokens remain in secure storage only through existing abstractions.
- Router performs no storage/API/business logic.
- No Login flash during successful refresh.
- No Home flash before onboarding status is resolved.
- `/onboarding/status` has one clear owner.
- Onboarding status failure while authenticated shows Retry, not Login.
- `OnboardingPage` no longer auto-fetches status on entry or auto-starts
  placement.
- Placement not-started state shows intro and starts only on CTA.
- Placement in-progress resume is implemented only if verified backend
  contract supports it.
- Placement start/resume does not create duplicate sessions.
- Placement submit keeps current question visible and prevents duplicate
  submit.
- Product docs reflect final verified startup/onboarding behavior.
- Formatter, analyzer, focused tests, full tests, and diff checks pass.

## Risks / Constraints

- Latest backend OpenAPI may be temporarily unavailable or may not expose an
  explicit resume-safe placement contract. If so, resume behavior is a
  material blocker and must not be guessed.
- Existing public intro copy includes progress/streak language. If reused, it
  must be made truthful before shipping.
- `SessionBloc` is already the router-facing gate; expanding it must stay
  focused and delegate onboarding interpretation to the resolver.
- Existing onboarding tests assume placement starts immediately. They must be
  rewritten around explicit placement intro behavior rather than preserved as
  product truth.
- `StorageKeys.onboardingCompleted` is stale-looking. Removing or retaining it
  must be decided by reference analysis during implementation; do not delete it
  casually if tests/compatibility still require it.

## Spec Self-Review

- No incomplete markers remain.
- Scope is limited to startup, public App Intro, session/onboarding
  orchestration, placement entry/UX stabilization, focused docs, and tests.
- Auth/token architecture is reused, not rebuilt.
- Backend onboarding remains source of truth.
- Router remains state-driven.
- Placement resume has an explicit API-contract guard and cannot be invented.
- Product docs are updated only where final verified behavior changes.
