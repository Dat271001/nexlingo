# Bootstrap, Session, Account Setup, App Onboarding, Placement, And Goal Survey Design

## Context / Problem

Nexlingo now has real backend authentication, secure token persistence,
session restoration, backend onboarding endpoints, and a placement test flow.
The previous stabilization made startup and authenticated onboarding routing
more deterministic. This refinement locks the final production feature
boundaries and setup flow without rebuilding authentication, token refresh,
router, placement, or goal survey from scratch.

Repository evidence:

- `lib/bootstrap.dart` starts the app, loads theme/locale preferences, creates
  `SessionBloc`, and dispatches `SessionRestorationRequested`.
- `lib/app/router/app_router.dart` redirects from `SessionState`; router
  redirects do not currently call APIs or read storage directly.
- `SessionBloc` reads `AppPreferences.hasSeenAppIntro()`, restores auth through
  the existing `RestoreSessionUseCase`, and invokes `OnboardingStatusResolver`
  after authentication.
- `AppIntroPage` is currently wired before authentication, but it is still a
  single intro page under `features/onboarding`, not the final mobile
  `app_onboarding` boundary with Welcome plus three slides.
- `OnboardingPage` consumes an already-resolved destination, but it still hosts
  placement intro/questions/result, goal survey, settings, and completion UI in
  one feature surface.
- `PlacementTestBloc` owns placement question, answer, recording, submit,
  completion, and result behavior under `features/onboarding`.
- `OnboardingStatusResolver` already preserves unknown/contradictory
  `nextStep` evidence as an unsupported state instead of guessing another
  destination.
- `TokenManager`, `TokenStorage`, `SecureTokenStorage`,
  `AuthInterceptor`, and `TokenRefreshCoordinator` already provide the secure
  token and refresh foundation.
- `StorageKeys.onboardingCompleted` still exists from an older local
  onboarding model, but backend onboarding status is now the source of truth.
- Latest OpenAPI fetched on 2026-08-30 includes
  `/api/v1/onboarding/status`, `/placement-test/start`,
  `/placement-test/skip`, `/placement-test/submit-answer`,
  `/placement-test/pronunciation/submit-answer`, `/placement-test/complete`,
  `/placement-test/result`, `/goal-survey`, `/settings`, and `/complete`.
- OpenAPI status exposes booleans and `nextStep`, but no explicit
  `NOT_STARTED` / `IN_PROGRESS` discriminator and no active placement session
  id.
- OpenAPI `GoalSurveyRequest` includes `learningPurpose`, `focusSkills`,
  `dailyStudyMinutes`, `preferredEnvironment`, and `previousExperience`; it
  does not expose a custom/free-text Other field.

This cycle is an architectural delta. It must preserve working production auth,
token refresh, router, placement, and goal-survey behavior while moving the app
toward clear final feature ownership and a truthful, production-ready setup
flow.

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
              AccountSetupResolver / PostAuthSetupResolver
                        |
                        v
                  typed setup destination
                        |
                        v
                     Router
```

`SessionBloc` remains the router-facing session/auth gate. Onboarding-status
interpretation belongs to a small application-level setup resolver/coordinator
so `SessionBloc` does not become a monolith.

`PlacementTestBloc` remains feature-specific and continues to own placement
question/answer/recording/submission/result behavior.

Final feature ownership must distinguish these concepts even though backend
paths still use the `/api/v1/onboarding/...` namespace:

- `lib/features/app_onboarding/`: local mobile introduction only; no backend
  onboarding, auth repository, token manager, or placement dependency.
- `lib/features/placement_test/`: independent backend English level
  assessment; owns intro, start, skip, resume, questions, audio/pronunciation
  submission, progress, completion, retry, and result.
- `lib/features/goal_survey/`: independent learning-goal survey; owns local
  option catalog, selection, validation, submission, retry, and state
  preservation. Other/custom text remains blocked until the backend exposes a
  verified custom-text field.
- `lib/features/authentication/`: existing auth/session/token architecture.
- Account setup resolver/coordinator: app-level orchestration only:
  `GET /api/v1/onboarding/status` -> typed setup destination. It must not
  contain placement question logic or goal survey form logic.

## Goals

- Add/reuse App Onboarding now, before authentication.
- Separate App Onboarding, Placement Test, Goal Survey, Authentication, and
  account setup coordination as distinct product concepts and code ownership
  targets.
- Persist only `hasSeenAppIntro` as non-sensitive installation-level state in
  `SharedPreferences`.
- Make first launch a minimal Welcome screen followed by exactly three App
  Intro slides after the user taps Start.
- Persist `hasSeenAppIntro = true` immediately when Start is tapped on the
  Welcome screen.
- Keep auth tokens in `FlutterSecureStorage` through the existing
  `TokenManager` / `TokenStorage` abstraction.
- Add an account-scoped local account setup cache only as a performance
  optimization after authentication; backend status remains authoritative.
- Resolve startup through one coherent bootstrap/session flow.
- Avoid Login flash during token refresh and avoid Home flash before account
  setup is resolved or an authenticated complete-cache fast path is eligible.
- Resolve backend onboarding status before entering the authenticated shell.
- Extract onboarding status interpretation from page widgets.
- Add an explicit placement intro/resume entry before placement questions.
- Ensure placement start is invoked only after an explicit user action.
- Support placement Start and Skip only when the latest verified backend
  contract provides trustworthy not-started evidence.
- Show a dedicated Placement Result screen using `GET /placement-test/result`
  before Goal Survey.
- Treat Goal Survey as its own setup feature and submit only fields supported
  by the verified backend schema.
- Show Congratulations only after backend confirms account setup complete.
- Keep onboarding status failures recoverable while the session is still valid.
- Improve placement question loading so content is not blanked unnecessarily
  between questions.
- Preserve current backend contracts and design system conventions.
- Update product docs narrowly so final terminology and verified flow stay
  clear.

## Non-Goals

- Do not rebuild auth, token refresh, Dio, or secure storage architecture from
  scratch.
- Do not introduce a second token manager, refresh coordinator, Dio contract,
  or auth repository.
- Do not store access tokens, refresh tokens, passwords, auth headers, or
  sensitive session data in `SharedPreferences`.
- Do not persist backend onboarding truth as authoritative local state.
  Account-scoped cached copies are allowed only under the AccountSetupCache
  policy and remain non-authoritative.
- Do not calculate placement results locally.
- Do not change backend endpoints or invent backend fields/status values.
- Do not let the backend `/api/v1/onboarding/...` namespace determine Flutter
  feature ownership.
- Do not add App Intro content beyond the approved Welcome plus exactly three
  slides in this cycle.
- Do not use account setup cache before a real authenticated session exists.
- Do not use cache to fabricate placement, goal, settings, CEFR, or completion
  state.
- Do not move placement question/answer/submission logic into `SessionBloc`.
- Do not move goal survey form state into `PlacementTestBloc`.
- Do not make router redirects perform storage reads, token refresh, `/me`,
  `/onboarding/status`, or placement start calls.
- Do not redesign Login, Register, OTP, Home, Settings, Profile, Learning, or
  pronunciation flows beyond what this startup/onboarding stabilization needs.
- Do not introduce Widgetbook, golden infrastructure, new packages, analytics,
  offline semantics, or new learning/progress rules.

## Product Concepts

App Onboarding and authenticated backend onboarding are different product
concepts.

App Onboarding:

- Installation-level local experience shown before authentication.
- Stored only as `hasSeenAppIntro` in `SharedPreferences`.
- Missing or false means show App Intro.
- The first visible App Onboarding screen is a minimal Welcome page.
- Tapping Start on Welcome immediately sets `hasSeenAppIntro = true`, then
  opens App Intro slide 1.
- After Start, the app shows exactly three localized intro slides. Skip is
  available on all slides. Skip or final completion continues session
  resolution and must not hardcode Login.
- Logout must not clear this flag.
- App Onboarding must never clear or overwrite secure auth credentials.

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
-> if false/missing: App Onboarding Welcome
-> Start persists hasSeenAppIntro = true
-> App Intro slide 1
-> slide 2
-> slide 3
-> Skip or finish
-> resolve persisted auth session
-> no usable credentials: Login
-> usable/refreshable credentials: restore authenticated session
-> authenticated: resolve backend onboarding status
-> route to placement test, goal survey, settings, setup completion, or main app
```

Restart-after-Start flow:

```text
Welcome
-> Start persists hasSeenAppIntro = true
-> slide 1
-> app killed
-> next launch reads true
-> do not show Welcome or slides again
-> continue normal session restoration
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

The user must not see Login while refresh is still resolving. The user must not
see Home before backend setup is resolved unless an authenticated
account-specific complete cache makes the Home fast path eligible.

## Persistence

Introduce or reuse a focused `AppPreferences` abstraction backed by
`SharedPreferences`.

Required responsibility:

- read `hasSeenAppIntro`;
- persist `hasSeenAppIntro = true` immediately after explicit Start on the
  App Onboarding Welcome screen.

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

### Account Setup Cache

Add a lightweight account-specific cache only for account setup performance.
It must never become the source of product truth.

Conceptual owner: `AccountSetupCache` or an equivalent focused abstraction.
Suggested cached values:

- stable non-secret account key from the authenticated user domain, preferably
  user id when available;
- `onboardingCompleted`;
- `placementCompleted`;
- `goalCompleted`;
- `settingsCompleted`;
- `cachedAt`.

For routing, cached `onboardingCompleted = true` means the authenticated
account has already acknowledged backend-confirmed setup completion in the
mobile app. It is still cache evidence, not permanent backend truth.

Cache rules:

- no cache -> fetch backend status;
- incomplete cache -> fetch backend status;
- unknown/stale cache -> fetch backend status;
- complete cache -> after authenticated session restoration, may fast-path to
  Main App for perceived performance;
- complete cache must be revalidated in the background or at an appropriate
  lifecycle point;
- account setup mutations invalidate/update cache, then backend status remains
  authoritative;
- logout/account switch must not allow User A's cache to route User B.

The cache must never bypass authentication:

```text
restore authenticated session
-> use account-specific setup cache if eligible
-> revalidate backend setup state safely
```

Forbidden:

```text
cache says complete
-> Home without restoring authentication
```

## Post-Auth Account Setup Resolver

Add a focused resolver/coordinator with a responsibility equivalent to:

```text
fetch /api/v1/onboarding/status
-> map backend response
-> return typed account setup destination/state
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
- does not read or write app-intro preferences;
- does not decide whether authentication is valid;
- does not own account setup cache persistence, though it may consume verified
  status data used to update cache through an app-level owner;
- does not own placement question behavior;
- does not start placement tests.

Destination concepts:

- placement test;
- goal survey;
- settings/preferences if backend still requires them;
- setup complete / congratulations;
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

- missing/false `hasSeenAppIntro` -> App Onboarding;
- unauthenticated after intro -> Login/Register auth flow;
- resolving auth/session/onboarding -> one bootstrap resolving surface;
- authenticated incomplete placement -> placement test entry flow;
- authenticated goal/settings step -> goal survey/settings flow;
- backend setup complete but not yet acknowledged -> Congratulations/setup
  complete flow;
- authenticated account setup cache already complete -> authenticated
  shell/Home, with safe backend revalidation;
- onboarding status recoverable failure -> onboarding retry state, not Login;
- session expiration/refresh failure -> Login after secure cleanup.

There must be no redirect loop, no Login flash during refresh, and no Home
flash before account setup is resolved or an authenticated complete-cache fast
path is eligible.

## App Onboarding

Inspect existing onboarding/carousel UI before implementation. Current main
has `AppIntroPage` wired before authentication, but it is a single local intro
page under `features/onboarding`. The final product boundary is a dedicated
local `app_onboarding` feature.

Implementation should reuse existing copy, tokens, and auth/onboarding visual
language where suitable. Create/refine a focused App Onboarding surface rather
than reusing authenticated setup pages.

Requirements:

- show before authentication only when `hasSeenAppIntro` is missing/false;
- render a minimal Welcome page first, with the real app logo/assets centered
  and a single localized Start action;
- tapping Start immediately persists `hasSeenAppIntro = true` and opens App
  Intro slide 1;
- after Start, show exactly three simple localized intro slides;
- every slide has localized Skip;
- Skip and final completion continue session resolution;
- do not hardcode navigation to Login from App Onboarding;
- use existing localized onboarding intro copy where truthful, or replace it
  with truthful localized copy;
- remove/reword any unsupported progress/streak claims if reused copy implies
  unverified learning metrics;
- after completion/skip, continue auth/session resolution without clearing
  tokens or backend onboarding status;
- if the app is killed after Start but before slide completion, next launch
  must skip App Onboarding and continue session resolution;
- support small phones, large text, localization, and tablet max-width.

## Authenticated Onboarding Page

Current `OnboardingPage` renders an already-resolved destination, but it still
hosts placement, goal, settings, result, and completion concerns in one page.
Final implementation should move toward the approved feature boundaries
without rebuilding working flows from scratch.

Do not reintroduce the older page-owned behavior:

```text
OnboardingPage initState
-> getStatus()
-> if placement incomplete, dispatch PlacementTestStarted()
```

After this cycle:

- one clear owner fetches `/onboarding/status`;
- pages consume resolved status/destination;
- App Onboarding is no longer conceptually owned by backend onboarding;
- Placement Test and Goal Survey own their feature-specific state and UI;
- status is refreshed only after meaningful completion events such as
  placement completed, goal survey submitted, settings submitted, onboarding
  completed, or manual retry;
- status failure while authenticated renders a recoverable retry state;
- placement questions remain in `PlacementTestBloc`.

## Placement Intro And Resume

Placement must have an explicit entry screen before questions.

Placement is an independent backend assessment feature. It may consume
`/api/v1/onboarding/placement-test/...` endpoints, but it is not part of the
Flutter App Onboarding feature.

For placement not started:

- render a compact placement intro;
- primary CTA: localized "Start placement test" or equivalent;
- render Start and Skip only when the latest verified backend contract provides
  trustworthy not-started evidence;
- do not display fake metadata such as minutes, question count, or CEFR range
  unless backend/product evidence provides it;
- tapping CTA is the first time `/placement-test/start` may be called;
- the CTA shows button loading immediately;
- success transitions to question UI without a separate full-screen loading
  page.

For placement in progress:

- do not show Skip;
- render a compact resume intro only when resume is verified safe;
- primary CTA: localized "Continue placement test" or equivalent;
- do not create another placement session.

Material API constraint:

- Current 2026-08-30 OpenAPI status schema exposes booleans and `nextStep`, but
  does not expose a placement session id or explicit placement
  `NOT_STARTED` / `IN_PROGRESS` discriminator.
- `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` alone
  must not be treated as verified `NOT_STARTED`.
- Implementation must re-fetch the latest OpenAPI and inspect runtime contract
  evidence before coding resume behavior.
- If the backend cannot distinguish not-started from in-progress, resolve to a
  recoverable unsupported/ambiguous placement state instead of showing Skip,
  assuming Start is safe, automatically calling `/start`, inventing a session
  id, calling deprecated `/next-question` without verified state, or creating
  a duplicate session.
- If `POST /placement-test/start` is verified by backend contract/tests to be
  idempotent/resume-safe, it may be used behind the resume CTA; this must be
  documented in tests and product docs as verified behavior, not assumed.

Current 2026-08-30 OpenAPI status evidence does not expose an active placement
session id or explicit in-progress discriminator. If implementation cannot
verify not-started or resume-safe semantics, placement must resolve to a
recoverable unsupported state instead of guessing.

## Placement Skip

Skip is available only for a verified not-started placement state. Start and
Skip are both unavailable when placement state is ambiguous.

Flow:

```text
Placement Intro
-> Skip
-> contextual loading feedback
-> POST /api/v1/onboarding/placement-test/skip
-> invalidate/update account setup cache
-> re-resolve backend onboarding/status
-> follow backend-derived next destination
```

Mobile must not locally assign beginner placement, CEFR, completion flags, or
next destination. The backend owns the placement outcome.

On skip failure:

- keep Placement Intro visible;
- restore Skip action;
- show contextual recoverable error;
- allow retry;
- prevent rapid-tap duplicate skip calls.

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

## Placement Completion And Result

Placement completion must follow the verified backend contract.

Conceptual flow:

```text
last answer
-> complete placement if required
-> GET /api/v1/onboarding/placement-test/result
-> dedicated Placement Result page
-> Result CTA enters Goal Survey
```

Do not jump directly into Goal Survey before showing the result. Result data
must come from `GET /placement-test/result`; do not calculate CEFR, score,
skill breakdown, recommendations, or roadmap data locally.

Render only actual backend result fields. The 2026-08-30 OpenAPI result schema
includes nullable fields such as CEFR level, total/correct questions, skill
scores, message, CEFR description, strengths, weaknesses, roadmap flag,
suggested modules, and diagnostic tips. Keep the page compact and do not build
a dashboard or radar chart unless the product/design/backend later explicitly
requires it.

The Result CTA must not perform another Placement mutation. It transitions to
the Goal Survey feature.

## Goal Survey

Goal Survey is an independent setup/profile feature. It may submit to
`/api/v1/onboarding/goal-survey`, but it is not owned by App Onboarding or
Placement Test.

Responsibilities:

- predefined local answer catalog;
- stable local option keys/codes and localized labels;
- selection state;
- validation;
- backend submission;
- failure/retry with form state preserved.

Reuse the existing local Goal Survey options and backend mapping. Do not send
localized display labels if the backend expects stable codes.

OpenAPI evidence from 2026-08-30 shows no custom/free-text field on
`GoalSurveyRequest`. Until the backend exposes a verified custom-text field:

- do not expose a functional Other/custom-text option in production;
- do not display a TextField that the app cannot truthfully submit;
- do not place custom text into an unrelated backend field;
- keep the existing predefined local Goal Survey options working;
- document Other/custom text as blocked by backend contract.

Once a verified backend field exists, implementation may enable Other +
custom text with proper mapping and tests.

On submission:

```text
Goal Survey
-> local validation
-> CTA loading
-> POST /api/v1/onboarding/goal-survey
-> invalidate/update account setup cache
-> re-resolve backend onboarding/status
-> Settings if backend requires it, otherwise setup-complete destination
```

On failure, keep selected predefined values, show contextual error, and allow
retry. Do not reset the form.

## Settings And Congratulations

Settings/preference setup remains backend-driven. If backend status returns
`nextStep = SETTINGS`, the app must perform the Settings step before setup
completion. Do not silently remove an existing required Settings step.

Congratulations/setup-complete is shown only when backend confirms account
setup is complete, such as `onboardingCompleted == true`. Do not infer
completion solely from Goal Survey success.

If backend status confirms completion but the authenticated account has no
local complete/acknowledged cache, route to Congratulations. If the
authenticated account cache already marks setup complete and backend
revalidation remains compatible, the app may route directly to Home.

Congratulations CTA:

```text
Congratulations
-> user taps Start learning
-> mark/update account setup cache complete for the authenticated account
-> enter Main App / Home
```

Do not clear auth credentials or App Onboarding preference.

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
- `/api/v1/onboarding/placement-test/skip`;
- `/api/v1/onboarding/placement-test/submit-answer`;
- `/api/v1/onboarding/placement-test/pronunciation/submit-answer`;
- `/api/v1/onboarding/placement-test/complete`;
- `/api/v1/onboarding/placement-test/result`;
- `/api/v1/onboarding/goal-survey`;
- `/api/v1/onboarding/settings`;
- `/api/v1/onboarding/complete`;
- any verified resume-safe contract.

OpenAPI evidence from 2026-08-30:

- `OnboardingStatusResponse` exposes `goalSurveyCompleted`,
  `placementTestCompleted`, `settingsCompleted`, `onboardingCompleted`,
  `nextStep`, `stepNumber`, `totalSteps`, `userName`, `placementCefrLevel`,
  `dailyGoalXp`, and `roadmapGenerated`.
- Status does not expose an active placement session id or explicit
  placement `NOT_STARTED` / `IN_PROGRESS` discriminator.
- `PlacementQuestionResponse` exposes `sessionId`, `questionId`,
  `questionIndex`, `totalQuestions`, question metadata, optional
  `placementResult`, previous-answer evidence, and `testCompleted`.
- `PlacementResultResponse` exposes nullable backend result fields; the
  client must render those fields rather than calculate them.
- `GoalSurveyRequest` requires `learningPurpose`, `focusSkills`,
  `preferredEnvironment`, and `previousExperience`, and optionally accepts
  `dailyStudyMinutes`. It has no custom Other/free-text field.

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

Keep refined setup pages compact, clear, and production-ready:

- App Onboarding Welcome;
- App Onboarding slides;
- Placement Intro;
- Placement Result;
- Goal Survey;
- Settings if backend requires it;
- Congratulations;
- account setup retry/error.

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
- no expensive JSON parsing, DTO mapping, backend status interpretation,
  sorting, scoring, or large data transformation inside widget build methods.
- no unnecessary `BackdropFilter`, `ImageFilter.blur`, `ShaderMask`, large
  `Opacity` subtrees, `ClipPath`, saveLayer-heavy effects, animated gradients,
  or complex `CustomPainter` usage.

Prefer existing Freezed state, `BlocSelector`, `BlocBuilder(buildWhen:)`,
`BlocListener`, and `const` widgets where they improve focused rebuilds without
creating unnecessary abstraction.

Optimize first through small widget boundaries, targeted BLoC rebuilds, const
widgets, stable keys, and simple rendering. Use `RepaintBoundary` only when an
expensive independently repainting subtree is proven or clearly expected.

File quality matters. Avoid giant 700-1000 line pages. Pages should compose
focused feature-local widgets such as intro content, result content, goal
option tiles, question headers, progress, CTA regions, and recoverable error
states when that improves readability. Do not over-fragment trivial widgets or
create shared design-system abstractions without demonstrated reuse.

## Security

- Tokens remain only in secure storage through `TokenStorage`.
- Passwords are never persisted.
- Auth headers and tokens are not logged.
- Existing redaction and query stripping must not be weakened.
- Logout must clear local secure credentials even if remote logout fails.
- App Onboarding persistence must not leak account/session information.

## Product Source-Of-Truth Updates

Implementation should update product docs only where behavior becomes newly
verified or current statements become stale:

- `docs/product/PRODUCT.md`: record App Onboarding as a local mobile
  installation-level feature; record backend account setup as account-level
  source of truth; record Account Setup Cache as optimization only; keep
  unresolved boundaries around unsupported learning metrics, blocked Goal
  Survey Other/custom text, placement Start/Skip ambiguity, and placement
  resume semantics if not verified.
- `docs/product/USER_FLOWS.md`: update Auth/Session/App Onboarding/Account
  Setup flow with the final path: App Onboarding -> Auth -> Placement Intro ->
  Placement -> Result -> Goal Survey -> Settings if backend requires ->
  Congratulations -> Home.
- Use terminology consistently:
  App Onboarding = local mobile feature;
  Placement Test = independent backend assessment;
  Goal Survey = independent setup/profile feature;
  Account Setup Resolver = coordinator only;
  Account Setup Cache = non-authoritative optimization;
  backend status = authoritative account setup truth.

Do not broadly rewrite unrelated pronunciation, Home, Learning, Profile, or
Settings documentation.

## Testing Strategy

Use TDD during implementation. RED states must be behavioral failures, not
missing-symbol compile errors used as a substitute for behavior.

Persistence tests:

- missing/false `hasSeenAppIntro` leads to App Onboarding Welcome;
- Welcome Start persists `hasSeenAppIntro = true` immediately and opens slide
  1;
- after Start, restart does not show Welcome or slides again;
- exactly three App Intro slides render after Start;
- Skip on each slide continues session resolution;
- slide 3 completion continues session resolution;
- true `hasSeenAppIntro` continues to auth resolution;
- false `hasSeenAppIntro` plus an existing valid persisted secure session
  shows App Onboarding first, then Start/slide completion preserves secure
  tokens and continues to session restoration and authenticated account setup
  resolution;
- App Onboarding does not call backend;
- App Onboarding does not manipulate token storage;
- logout does not clear App Intro flag;
- tokens are not written to `SharedPreferences`;
- backend onboarding truth is not persisted as authoritative local state;
- account setup cache entries remain account-scoped and non-authoritative.

Session/router/bootstrap tests:

- first install -> App Onboarding Welcome;
- intro completed + no credentials -> Login;
- valid stored token/session -> onboarding resolution;
- expired access + refresh success -> no Login flash -> onboarding resolution;
- expired access + refresh failure -> secure cleanup -> Login;
- authenticated + backend setup complete + no complete account cache ->
  Congratulations;
- authenticated + complete account setup cache -> Home shell, with safe
  backend revalidation;
- authenticated + onboarding status failure -> retry state, not Login;
- no Home flash before account setup resolution unless an authenticated
  complete-cache fast path is eligible;
- no redirect loop.

Account setup cache tests:

- no account setup cache -> backend status called;
- incomplete cache -> backend status called;
- unknown/stale cache -> backend status called;
- complete cache after authenticated session -> eligible fast path;
- complete cache never bypasses authentication;
- cache from User A is never used for User B;
- setup mutations invalidate/update cache;
- backend revalidation can reconcile stale complete cache without route churn.
- backend completion without complete/acknowledged cache shows
  Congratulations before Home.

Account setup resolver tests:

- backend complete + no complete account cache -> setup-complete/
  Congratulations destination;
- backend complete + authenticated account cache complete -> main app fast
  path destination with revalidation;
- placement incomplete with verified not-started evidence -> placement intro;
- placement incomplete with only `placementTestCompleted == false` plus
  `nextStep == PLACEMENT_TEST` -> recoverable unsupported/ambiguous placement
  state;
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
- verified not-started placement shows Start and Skip;
- ambiguous placement shows neither Start nor Skip;
- in-progress placement does not show Skip;
- skip CTA calls skip exactly once;
- rapid skip does not duplicate the request;
- skip success re-resolves backend status instead of locally choosing Goal;
- skip failure keeps intro and allows retry;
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
- completion fetches dedicated Placement Result data from
  `GET /placement-test/result`;
- Placement Result renders backend fields only;
- Result CTA enters Goal Survey without another placement mutation.

Goal Survey tests:

- existing local options render;
- selection is immediate;
- backend mapping uses stable codes/fields;
- production UI does not expose a functional Other/custom-text option while no
  verified backend custom field exists;
- production UI does not display an Other TextField that cannot be submitted;
- custom text is never submitted into an unrelated backend field;
- Other/custom-text blocker is documented as a backend contract gap;
- submission failure preserves form state;
- success re-resolves backend setup status;
- Settings required by backend routes to Settings;
- setup complete routes to Congratulations.

Congratulations tests:

- backend setup incomplete does not show Congratulations;
- backend setup complete shows Congratulations;
- CTA enters Home only after user acknowledgement;
- completion cache is updated for the authenticated account.

Rendered-state review:

- App Onboarding Welcome normal/narrow/large text/tablet;
- App Onboarding slides 1-3 normal/narrow/large text/tablet;
- placement intro normal/narrow/large text/tablet;
- placement resume intro if supported by verified backend contract;
- placement question submitting/failure/long content;
- placement result normal/narrow/large text/tablet;
- goal survey normal/failure/narrow/large text/tablet;
- settings if backend requires;
- congratulations normal/narrow/large text/tablet;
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
- App Onboarding, Placement Test, Goal Survey, Authentication, and account
  setup coordination have clear ownership boundaries.
- Missing/false `hasSeenAppIntro` shows App Onboarding Welcome before auth.
- Welcome Start persists `hasSeenAppIntro = true` immediately and opens slide
  1.
- App Onboarding has exactly three localized slides with Skip on each slide.
- Restart after Welcome Start skips App Onboarding and continues session
  restoration.
- App Onboarding never calls backend APIs and never clears/overwrites tokens.
- Logout preserves `hasSeenAppIntro`.
- Tokens remain in secure storage only through existing abstractions.
- Router performs no storage/API/business logic.
- No Login flash during successful refresh.
- No Home flash before account setup status is resolved unless an authenticated
  complete-cache fast path is eligible.
- `/onboarding/status` has one clear account setup owner.
- Account setup cache is account-scoped, non-authoritative, never bypasses
  authentication, and is invalidated/updated after setup mutations.
- Onboarding status failure while authenticated shows Retry, not Login.
- Placement Test is independent from App Onboarding and Goal Survey.
- Placement not-started UI with Start and Skip appears only when the latest
  verified backend contract provides trustworthy not-started evidence.
- `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` alone
  resolves to a recoverable unsupported/ambiguous placement state, not Start,
  Skip, automatic `/start`, invented session id, or deprecated
  `/next-question`.
- Placement Skip is only available for verified not-started placement and
  re-resolves backend status after success.
- Placement in-progress resume is implemented only if verified backend
  contract supports it.
- Placement start/resume does not create duplicate sessions.
- Placement submit keeps current question visible and prevents duplicate
  submit.
- Placement completion shows a dedicated backend-backed Result screen before
  Goal Survey.
- Goal Survey is independent, reuses current predefined local options, and does
  not expose a functional Other/custom-text production option until the
  backend exposes a verified field.
- Settings remains respected when backend returns it as the next setup step.
- Congratulations is shown only after backend confirms setup complete, and CTA
  enters Home without clearing auth or App Onboarding state.
- Product docs reflect final verified startup, App Onboarding, account setup,
  Placement, Goal Survey, Settings, Congratulations, and Home flow.
- Formatter, analyzer, focused tests, full tests, and diff checks pass.

## Risks / Constraints

- Latest backend OpenAPI may be temporarily unavailable or may not expose an
  explicit resume-safe placement contract. If so, resume behavior is a
  material blocker and must not be guessed.
- Latest 2026-08-30 OpenAPI does not expose an active placement session id,
  explicit in-progress placement enum, or Goal Survey custom Other text field.
  Implementation must treat those as contract gaps unless additional verified
  backend evidence appears.
- Existing intro copy includes progress/streak language. If reused, it
  must be made truthful before shipping.
- `SessionBloc` is already the router-facing gate; expanding it must stay
  focused and delegate onboarding interpretation to the resolver.
- Existing onboarding tests assume placement starts immediately. They must be
  rewritten around explicit placement intro behavior rather than preserved as
  product truth.
- `StorageKeys.onboardingCompleted` is stale-looking. Removing or retaining it
  must be decided by reference analysis during implementation; do not delete it
  casually if tests/compatibility still require it.
- Current code keeps App Intro, Placement, Goal Survey, Settings, and
  completion UI in `features/onboarding`. Refactor incrementally toward the
  approved boundaries without deleting working code before reference analysis.

## Spec Self-Review

- No incomplete markers remain.
- Scope is limited to startup, App Onboarding, session/account setup
  orchestration, placement entry/UX stabilization, focused docs, and tests.
- Auth/token architecture is reused, not rebuilt.
- Backend onboarding remains source of truth.
- Router remains state-driven.
- Placement resume has an explicit API-contract guard and cannot be invented.
- App Onboarding Start persistence now matches the approved immediate-persist
  semantics.
- Account setup cache is explicitly non-authoritative and authentication-gated.
- Placement Result, Goal Survey, Settings, and Congratulations flows are
  described as independent/backend-driven setup steps.
- Product docs are updated only where final verified behavior changes.
