# Nexlingo User Flows

This file is a reasoning aid, not a rigid product specification.

## Evidence Tiers

### Known / Verified

Behavior directly supported by code, docs, tests, routes, BLoCs, repositories/services, or prior Superpowers specs. Known behavior may be relied on.

### Inferred From Current Implementation

Candidate behavior implied by current UI or demo surfaces. It may inform proposals, but future agents must not silently promote it into confirmed business requirements or extend it into new functionality without approval or stronger evidence.

### Unknown / Unresolved

Business decisions future agents must not invent. Unknown behavior must be recorded in the Superpowers spec when it materially affects business behavior, navigation, permissions, required data/backend contracts, persistence semantics, irreversible actions, or the user's final outcome.

## Known / Verified

### Onboarding / Auth / Session

Evidence: `lib/app/router/app_router.dart`, `lib/features/authentication/`, `lib/features/onboarding/`, `README.md`, `test/app/router/app_router_test.dart`, session/auth tests.

Flow:
App launch -> local App Onboarding when `hasSeenAppIntro` is missing/false -> Start persists the flag -> three slides -> Skip/finish -> local auth restoration. Restorable secure identity plus a known route hint opens the destination immediately, then background status reconciliation. Missing credentials or authoritative refresh rejection opens Login; a transient refresh failure does not revoke credentials.

Fresh Login -> one POST login -> atomic secure tokens/identity/routing snapshot -> central resolver -> destination. No immediate status or `/users/me` request for a known route. Unknown routing gets one recovery GET on Login/Splash, then the resolved step or existing read-only setup hub. This latest contract supersedes earlier status-before-navigation requirements.

Google Login -> system browser `/oauth2/authorization/google` -> backend callback
`englishapp://oauth2/redirect?code=UUID` -> one public POST
`/api/v1/auth/oauth2/exchange` -> same secure snapshot/resolver as password Login.
No separate user/session pipeline. Cancel is silent; expired/locked/network errors
remain inline on Login. Retrying starts a new browser flow, never replays the code.
Cold callbacks from a user-initiated flow resume Login rather than restoring an old
account. Native browser/device integration still requires manual QA.

Placement entry:
`nextStep = PLACEMENT_TEST` -> intro -> explicit Start -> backend placement start -> question flow. When status includes a valid positive `activePlacementSessionId`, the existing resume path instead calls start once when mounted and renders the returned question/session/progress. Rebuilds do not call start again; failures require explicit retry.

Verified backend status semantics:
September 26 contract supersedes earlier boolean inference: GOAL_SURVEY always opens Goal Survey. The seven official `nextStep` values are authoritative, while individual booleans support display only. `onboardingCompleted == true` or COMPLETED routes directly to Home, including on startup; COMPLETE requires explicit finalization. Cache acknowledgement alone cannot bypass status resolution.

Placement limitations:
Resume has no Skip and does not restore unsent local answers/audio. Backend session reuse remains backend-owned; Mobile follows the start response without inventing a question index. Placement Skip success on first-time entry re-resolves backend account setup status and does not render Placement Result. Unknown/inconsistent statuses remain recoverable unsupported states.

Setup recovery (September 26):
Unknown routing uses the read-only hub only after its recovery GET; it never
shows a technical sync page. ROADMAP_GENERATING remains a valid waiting state. One
status-only polling loop respects server retry metadata (2-second minimum/default),
pauses in background and continues after 30 seconds with long-wait copy and a
manual GET action. Resume queues one fresh GET behind any outstanding request.
Network failures retain valid content with friendly recovery. Back opens a read-only setup summary
with Check again and existing Logout. Unsaved Goal/Settings choices remain mounted
while this hub is open, not persisted across process death. Completed steps are
never reopened for editing. The previous deferred-setup policy is superseded.

Roadmap/settings/completion:
ROADMAP_FAILED -> explicit official POST roadmap/retry -> GET status -> central
resolver. SETTINGS -> GET roadmap summary -> supported daily XP/reminder choices
-> POST settings -> GET status. COMPLETE -> explicit Finish -> POST complete ->
GET status -> Home only when COMPLETED or onboardingCompleted is true. No automatic
mutation retries; accepted mutations followed by failed GET retry only that GET.

Goal Survey flow:
Authenticated account setup -> backend resolves Goal Survey destination -> feature-owned Goal Survey renders the product-approved local mobile catalog -> user selects supported predefined options -> local validation -> `GoalSurveyRepository.submitGoalSurvey` with backend-supported fields only -> success requests backend account setup status re-resolution. Goal Survey success does not locally guess Settings, Congratulations, or Home.

Goal Survey limitations:
Goal Survey Other/custom free text remains blocked because the verified backend request contract has no custom/free-text field. The mobile option catalog is product-approved in the setup-flow cycle, not recovered legacy evidence.

Register flow:
Unauthenticated Register -> local validation -> `RegisterBloc` / `RegisterUseCase` submission -> Register success -> localized feedback -> Login. Register success does not authenticate the session and does not navigate to OTP.

Session flow:
Secure token envelope with identity -> latest user-keyed routing hint -> destination -> background status. Profile `/me` remains feature-owned. Legacy tokens without identity use refresh recovery, never a preferences-only identity. Account switches isolate caches and discard late results. Refresh is coordinator-owned; transient failures retain credentials, rejected credentials clear them. Mutations persist their subsequent authoritative status for the next launch.

Change Password flow:
Authenticated Settings -> Change Password -> local validation -> backend submission -> success returns to Settings with localized feedback. The authenticated session remains active.

Applicable alternatives: session restoring, onboarding status loading/failure, placement question loading/failure, unanswered placement question, placement submission in progress/failure, Goal Survey local validation failure, Goal Survey backend failure with selected options preserved, goal/settings validation or backend failure, explicit onboarding completion in progress, session expired, unknown route, local Login validation failure, Login loading/submission, Login authentication failure, stale Login authentication failure cleared by credential edit, Register local validation failure, Register backend failure, Change Password local validation failure, Change Password authentication failure, logout remote failure with mandatory local cleanup, App Onboarding already seen, existing valid secure session with App Onboarding not yet seen, refresh success without Login flash, refresh failure with secure cleanup, COMPLETED startup without setup forms, null/future nextStep with friendly Retry/Back and no raw diagnostics, placement start failure, placement skip success followed by backend-derived status re-resolution, placement submit failure with current question preserved, blocked Goal Survey Other/custom free text, logout from placement intro preserving App Onboarding state.

### Shell / Main Navigation

Evidence: `StatefulShellRoute.indexedStack` in `lib/app/router/app_router.dart`, localized tab labels, `test/app/router/app_router_test.dart`.

Flow:
Authenticated shell -> Home, Learn, Practice, Progress, or Profile tab -> branch keeps its own navigation stack. Re-selecting the active tab does not reset that stack. Settings is under Profile.

In-app child screens and Home shortcuts use push so AppBar/system Back returns to the actual caller, including cross-area links. Tab selection and explicit Home/Profile root switches remain root transitions. Direct URLs retain canonical ancestors; IPA history is nested under its detail without changing the URL. Practice groups IPA and AI Speaking. Progress reads existing vocabulary stats/summary and links to vocabulary progress, IPA mastery and game history. Only the five tab-root screens show shell navigation; catalog/detail/selection and Settings screens hide it. Active learning/recording keeps its existing exit confirmation. Legacy Speaking and Settings URLs redirect to the same supported destinations.

Applicable alternatives: compact bottom bar, medium/expanded navigation rail.

### Contextual Vocabulary

Evidence: `lib/features/vocabulary/`, vocabulary contract/domain/state/widget tests, and Learning-shell router coverage. Declared contracts were inspected against the production Azure OpenAPI on 2026-09-11. Authenticated vocabulary writes and media playback have not been verified on a physical device for this increment.

Learning -> Vocabulary Home -> topics or searchable A1-C2 word catalog -> word detail -> explicit flashcard reveal. Detail exposes available US/UK audio and typed example/collocation/nuance/dialogue content. Missing optional media/content is not invented.

Due review -> bounded server queue -> reveal -> AGAIN/HARD/FAIR/GOOD/EASY -> server acknowledgement -> next card -> batch result. Flashcard exploration alone never writes SRS progress. Completing a batch does not claim that all daily review is complete.

Mini-games -> Listen & Choose, Word Scramble, Fill in Context, or Matching -> local answer feedback and current-answer lock -> automatic next question after 300ms (immediate with reduced motion) -> local in-session result. Matching retains unmatched pairs after a wrong attempt. Questions use only real vocabulary records. A separate feature-owned FIFO silently saves answers through the existing repository, retrying transient failures at 1s/3s with the same answer, duration and UUID, then dropping failures. Completion and exit never await sync. Remaining queued work is discarded on disposal/account change. No local XP/SRS rules; backend refresh remains authoritative.

Completed game -> Back to games -> existing game picker with its topic context.
Picker Back -> actual caller (Home, Learn or topic). Completed flashcard/review
-> Back -> source detail/catalog/Home; standalone fallback remains Learn.
Again/replay does not change the stack. Game history opened from the picker
returns to that same picker, not the Progress root.

Applicable alternatives: section-level load/retry, empty queue/catalog, missing audio, paginated footer retry, stale-search suppression, protected routes, explicit exit confirmation, account-owned state reset, and stopping audio on navigation/background. A 401 submission recovers credentials through the existing refresh coordinator but still requires explicit Retry; it never automatically replays the POST. AI Camera and admin endpoints are excluded.

### Pronunciation Learning IPA Runtime

Evidence: migrated pronunciation screens, BLoCs, repositories, and automated pronunciation implementation/widget/BLoC tests. Task 18 physical-device E2E did not run because the only Android serial was offline, so live device media playback, recording, upload acceptance, backend runtime fields, bookmark persistence, result fields, and visible history refresh remain unverified by physical-device evidence.

Flow:
Pronunciation Home -> IPA Library -> IPA Detail -> Practice -> Result -> Done -> IPA Detail -> per-phoneme History.

Related IPA surfaces:
Rules, Minimal Pairs, Mastery, and Bookmarks are part of the migrated Pronunciation Learning runtime.

Listen behavior:
IPA Detail and related example-word surfaces use available reference media when present and TTS fallback when prepared media is unavailable.

History boundary:
Old global pronunciation history is no longer a production capability; History is scoped per phoneme from IPA Detail.

Dialogue boundary:
Dialogue Pronunciation Practice is temporarily unavailable in the migrated Pronunciation Learning module because the current IPA OpenAPI exposes no verified dialogue contract.

Applicable alternatives: loading, empty, blocking error, optional media unavailable, TTS unavailable, permission denied, recording discarded, upload failure with recording preserved, result missing optional metrics, bookmark failure, unknown backend enum, invalid route ID.

### Theme / Language Settings

Evidence: `SettingsPage`, `ThemeCubit`, `LocaleCubit`, storage tests, `lib/l10n/arb/`.

Flow:
Profile -> Settings -> choose theme mode or language -> preference persists -> app rebuilds with selected mode/locale.

Applicable alternatives: system theme, system locale, logout action.

## Inferred From Current Implementation

- Home quick actions suggest pronunciation practice is currently one of the strongest product entry points.
- Home and Progress display available backend-provided XP/streak/vocabulary metrics; they do not establish app-wide course progression rules.
- Profile exposes authenticated identity, Settings, password change and logout; profile editing and entitlement are not invented.
- Learning opens Contextual Vocabulary; a curriculum or lesson-map progression is still not confirmed.
- Demo authentication remains available as test/development fixture behavior only; it is not production runtime behavior.

## Unknown / Unresolved

- Real lesson map, curriculum, or progression logic.
- XP, streak, achievement, and progress rules beyond the verified vocabulary response fields and onboarding daily XP goal setting.
- Profile editing, avatar, learner level, or account management depth.
- Subscription/payment/premium behavior.
- Offline learning or cache semantics.
- Analytics/audit events.
- Production password recovery, social providers other than Google, and OTP/email verification policy.
- New AI capabilities beyond current pronunciation assessment behavior.
- Dialogue Pronunciation Practice is temporarily unavailable in the migrated Pronunciation Learning module because the current IPA OpenAPI exposes no verified dialogue contract.
