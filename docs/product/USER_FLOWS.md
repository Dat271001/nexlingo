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
App launch -> bootstrap resolving -> local App Onboarding Welcome when `hasSeenAppIntro` is missing/false -> explicit Start persists the intro flag -> three intro slides -> Skip or finish -> auth session restoration -> Login when unauthenticated or refresh fails -> backend account setup resolution when authenticated -> supported setup destination, recoverable unsupported state, or authenticated shell.

Placement entry:
Authenticated incomplete placement -> resolved backend onboarding destination -> placement intro -> explicit Start -> backend placement start -> question flow. The page does not start placement merely by being opened.

Verified backend status semantics:
`placementTestCompleted == false`, `goalSurveyCompleted == false`, and `nextStep == GOAL_SURVEY` resolves to Placement Intro because the backend is indicating Goal Survey as the next step after Placement Test completion, not the current screen before placement.

Placement limitations:
Placement Start/Skip are not shown for ambiguous `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` without trustworthy not-started evidence. Placement Skip success re-resolves backend account setup status and does not render Placement Result. Placement resume remains blocked until a verified resume-safe contract exists.

Goal Survey flow:
Authenticated account setup -> backend resolves Goal Survey destination -> feature-owned Goal Survey renders the product-approved local mobile catalog -> user selects supported predefined options -> local validation -> `GoalSurveyRepository.submitGoalSurvey` with backend-supported fields only -> success requests backend account setup status re-resolution. Goal Survey success does not locally guess Settings, Congratulations, or Home.

Goal Survey limitations:
Goal Survey Other/custom free text remains blocked because the verified backend request contract has no custom/free-text field. The mobile option catalog is product-approved in the setup-flow cycle, not recovered legacy evidence.

Register flow:
Unauthenticated Register -> local validation -> `RegisterBloc` / `RegisterUseCase` submission -> Register success -> localized feedback -> Login. Register success does not authenticate the session and does not navigate to OTP.

Session flow:
Stored token state -> `/me` session restoration -> authenticated shell when valid, or local session cleanup and Login when invalid/expired. Access-token refresh is coordinator-owned and hidden from ordinary feature flows.

Change Password flow:
Authenticated Settings -> Change Password -> local validation -> backend submission -> success returns to Settings with localized feedback. The authenticated session remains active.

Applicable alternatives: session restoring, onboarding status loading/failure, placement question loading/failure, unanswered placement question, placement submission in progress/failure, Goal Survey local validation failure, Goal Survey backend failure with selected options preserved, goal/settings validation or backend failure, onboarding completion in progress, session expired, unknown route, local Login validation failure, Login loading/submission, Login authentication failure, stale Login authentication failure cleared by credential edit, Register local validation failure, Register backend failure, Change Password local validation failure, Change Password authentication failure, logout remote failure with mandatory local cleanup, App Onboarding already seen, existing valid secure session with App Onboarding not yet seen, refresh success without Login flash, refresh failure with secure cleanup, backend-complete status without account cache showing Congratulations, backend-confirmed complete status plus local completion acknowledgement using the Home fast path with safe revalidation, recoverable unsupported/ambiguous onboarding status with preserved and displayed raw backend evidence and Retry, ambiguous placement state with no Start/Skip, placement start failure, placement skip success followed by backend-derived status re-resolution, placement submit failure with current question preserved, blocked Goal Survey Other/custom free text, logout from placement intro preserving App Onboarding state.

### Shell / Main Navigation

Evidence: `StatefulShellRoute.indexedStack` in `lib/app/router/app_router.dart`, localized tab labels, `test/app/router/app_router_test.dart`.

Flow:
Authenticated shell -> Home, Learning, Practice, Profile, or Settings tab -> branch keeps its own navigation stack.

Applicable alternatives: compact bottom bar, medium/expanded navigation rail.

### Pronunciation Exercise Selection

Evidence: `AppRoutes.pronunciationList`, `PronunciationExerciseListScreen`, `PronunciationExerciseRepository`, exercise list widget tests.

Flow:
Practice -> pronunciation exercise list -> optional difficulty filter -> exercise card -> pronunciation practice screen.

Applicable alternatives: loading exercises, empty exercises, load failure with retry.

### Recording -> Assessment Submission -> Result

Evidence: `PronunciationPracticeScreen`, `PronunciationPracticeBloc`, recording/playback repositories, assessment repository, practice BLoC/widget tests.

Flow:
Practice target loads -> user records -> recording is available for playback/retake/discard -> submit assessment -> upload progress -> assessment result -> continue/back path.

Applicable alternatives: microphone permission denied, upload cancellation, submission failure, retake, missing target.

### Pronunciation Failure / Retry Paths

Evidence: `PronunciationPracticeStatus`, `RecoverableErrorPanel`, `UploadProgressPanel`, `test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart`.

Flow:
Submission or load operation fails -> user sees understandable failure -> retry same operation when supported or retake/reload when needed -> returns to recording or result flow.

Applicable alternatives: network unavailable, model not ready, request in progress, terminal failure, preserved recording availability.

### Dialogue Pronunciation Practice

Evidence: `AppRoutes.pronunciationDialogues`, `PronunciationDialogueListScreen`, `PronunciationDialogueDetailScreen`, `PronunciationDialogueSessionBloc`, dialogue widget/BLoC tests.

Flow:
Practice -> dialogue list -> dialogue detail/lesson intro -> optional phrase bank -> start session -> partner turn -> learner turn recording/assessment -> quick feedback -> continue/retry -> completion.

Applicable alternatives: dialogue list loading/empty/failure, permission denied, retry current turn, completion summary.

### Pronunciation History -> Detail

Evidence: `PronunciationHistoryScreen`, `PronunciationAttemptDetailScreen`, history/detail BLoCs, attempt repository, widget tests.

Flow:
Practice or pronunciation routes -> history list -> attempt item -> attempt detail -> review result/feedback.

Applicable alternatives: history loading, empty history, paginated load more, detail not found, load failure with retry.

### Theme / Language Settings

Evidence: `SettingsPage`, `ThemeCubit`, `LocaleCubit`, storage tests, `lib/l10n/arb/`.

Flow:
Settings -> choose theme mode or language -> preference persists -> app rebuilds with selected mode/locale.

Applicable alternatives: system theme, system locale, logout action.

## Inferred From Current Implementation

- Home quick actions suggest pronunciation and dialogue practice are currently the strongest product entry points.
- Home intentionally avoids XP/streak/course-progress claims; backend onboarding supports a daily XP goal setting, but real progress semantics are not confirmed.
- Profile currently exposes minimal authenticated-user information and does not confirm a full profile product model.
- Learning currently exists as a shell destination, but real lesson progression is not confirmed.
- Demo authentication remains available as test/development fixture behavior only; it is not production runtime behavior.

## Unknown / Unresolved

- Real lesson map, curriculum, or progression logic.
- XP, streak, achievement, and progress rules beyond the backend-supported onboarding daily XP goal setting.
- Profile editing, avatar, learner level, or account management depth.
- Subscription/payment/premium behavior.
- Offline learning or cache semantics.
- Analytics/audit events.
- Production password recovery, social login, and OTP/email verification policy.
- New AI capabilities beyond current pronunciation assessment behavior.
