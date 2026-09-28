# Nexlingo Product Source Of Truth

## Product Summary

Nexlingo is a Flutter mobile English-learning app. Current repository evidence supports bilingual English/Vietnamese localization, onboarding, authentication/session routing, protected shell navigation, theme/language settings, and a developed pronunciation-practice vertical.

Evidence: `README.md`, `lib/app/router/app_router.dart`, `lib/features/authentication/`, `lib/features/onboarding/`, `lib/features/pronunciation/`, `lib/features/settings/`.

## Target Users

- English learners using a mobile app.
- Vietnamese-speaking learners are directly supported by current localization and copy.
- Additional user roles are not confirmed.

## Known Product Domains

- Auth/session: local App Onboarding, login/register, token-backed session restoration, logout, protected routes, and authenticated change password.
- Backend account setup: status-gated Placement Test, backend-scored result, Goal Survey, supported daily XP goal setting, and onboarding completion.
- Main navigation: Home, Learn, Practice, Progress, Profile shell destinations. Settings belongs under Profile; active learning/recording retains focused full-screen exits.
- Contextual Vocabulary: Learning opens the live topic/word catalog, contextual word detail, flashcards, due SRS review, progress, and four mini-games. Summary, XP, streak, status, and SRS scheduling come from the existing backend; only immediate mini-game correctness is evaluated locally.
- Pronunciation Learning: IPA-backed Pronunciation Home, IPA Library, IPA Detail, Listen/TTS fallback, Practice recording, server-scored Result, per-phoneme History, Rules, Minimal Pairs, Mastery, and Bookmarks.
- Dialogue Pronunciation Practice is temporarily unavailable in the migrated Pronunciation Learning module because the current IPA OpenAPI exposes no verified dialogue contract.
- Old global pronunciation history is no longer a production capability; pronunciation history is scoped to the selected IPA phoneme.
- Settings: theme mode and language selection.

## Product Principles

1. The user must always understand what to do next.
2. Every screen must have a clear purpose.
3. Primary actions must be visually obvious.
4. Avoid unnecessary screens and unnecessary user input.
5. Prefer existing user information instead of asking the user to re-enter data.
6. Never leave the user at a dead end.
7. Important operations must provide visible feedback.
8. Network-dependent features must have proper loading and recovery behavior.
9. Destructive actions require appropriate confirmation.
10. UX improvements may be proposed proactively.
11. Agents must not invent new business capabilities without explicit requirements or verified evidence.
12. Existing product behavior takes priority over generic UI trends.

## Terminology

- IPA Phoneme: a pronunciation sound target shown in IPA Library and IPA Detail.
- Example Word: an IPA-backed word target associated with a phoneme.
- Attempt: a submitted IPA Practice recording and its server-scored assessment result.
- Per-phoneme History: IPA Practice attempts scoped to one IPA phoneme.
- Dialogue Pronunciation Practice: a previously documented multi-turn speaking practice concept that is temporarily unavailable in the migrated Pronunciation Learning module because the current IPA OpenAPI exposes no verified dialogue contract.
- Assessment: backend-generated pronunciation evaluation for an attempt.
- Session: authenticated app state and route access state.
- App Onboarding: local installation-level introduction controlled by `hasSeenAppIntro`.
- Account Setup: backend-driven orchestration from the fresh login response, or status reconciliation for a restored session.
- Account Setup Cache: account-scoped, non-authoritative optimization for backend-confirmed setup evidence and local completion acknowledgement.

## Known Authentication Runtime

- The current runtime uses real backend endpoints for Login, Register, refresh-token, profile `/me` refresh, Change Password, and logout. Session restoration uses the identity bound to tokens in secure storage; `/me` is not a boot dependency.
- Login submits through `LoginBloc` -> `LoginUseCase` -> repository -> token/session pipeline. Successful Login establishes the authenticated session, and router/session redirect moves the user into the protected shell.
- Register success is a non-authenticating `Result<void>` flow: localized success feedback, then Login. Production Register has no OTP transition.
- App Onboarding is local installation-level state. The app stores only `hasSeenAppIntro` in SharedPreferences and shows the public intro before authentication when the flag is missing or false.
- Fresh login routes from AuthResponse `onboardingCompleted`/`nextStep`, without status or profile GET. Returning sessions route from the user-scoped stored hint, then reconcile `/api/v1/onboarding/status` after the destination's first frame. Hints are navigation optimizations, not offline authorization for backend operations.
- Account Setup Cache is account-scoped and non-authoritative. It is an authenticated performance optimization and must not fabricate backend placement, goal, settings, CEFR, or completion facts.
- Flutter setup ownership is split across local App Onboarding, Placement Test, Goal Survey, and app-level account setup orchestration. `app/account_setup` coordinates destinations only.
- First-time Placement Test entry is explicit. The app shows a placement intro before calling the backend start endpoint.
- September 26 authoritative contract: `nextStep` determines the required screen, independently of supporting completion booleans. Official values are GOAL_SURVEY, PLACEMENT_TEST, ROADMAP_GENERATING, ROADMAP_FAILED, SETTINGS, COMPLETE, and COMPLETED. `onboardingCompleted == true` or COMPLETED has priority and grants Home; cached acknowledgement cannot grant access by itself.
- GOAL_SURVEY always opens Goal Survey. PLACEMENT_TEST shows Intro unless a valid positive `activePlacementSessionId` exists; that active-session path calls the existing start endpoint once per new view. Backend-returned question/session/progress is authoritative; rebuilds do not restart it and errors require explicit retry. Skip is unavailable on resume.
- ROADMAP_GENERATING uses one lifecycle-paused status polling loop. ROADMAP_FAILED offers explicit POST `/api/v1/onboarding/roadmap/retry`, then GET status. SETTINGS loads GET `/api/v1/onboarding/roadmap` and saves supported daily XP/reminder fields. COMPLETE requires an explicit POST `/api/v1/onboarding/complete`, then GET status; it is not COMPLETED.
- Placement Skip re-resolves backend account setup status and does not render Placement Result. Placement Result is shown only after actual Placement Test completion using backend result data.
- Resume does not restore unsent local answers/audio or independently guarantee server session reuse; it implements the user-requested start-based continuation.
- Goal Survey is an independent setup feature with a product-approved local mobile catalog. The catalog was approved during the final setup-flow cycle; it was not recovered as legacy implementation evidence.
- Goal Survey Other/custom free text remains blocked because `GoalSurveyRequest` has no verified custom/free-text field.
- Missing/unknown login routing uses one recovery status GET on the current lightweight transition, then the existing read-only setup hub if unresolved. There is no standalone technical sync page. Background failures retain valid UI; accepted mutations retry only their status GET. The latest fast-boot spec supersedes older sync-screen requirements.
- Timeout/network/server refresh errors retain credentials. Only rejected refresh credentials expire the session. Legacy tokens without securely bound identity require one refresh recovery before local routing is possible.
- Placement-test results are backend-scored. The client renders server-returned questions, submits answers, and displays the server-returned CEFR/result data; it does not calculate placement locally.
- Logout attempts the verified remote logout when applicable, and local token/session cleanup is mandatory regardless of the remote outcome.
- Demo authentication remains isolated test/development fixture behavior only, not production runtime or permanent product policy.
- Google login uses the approved backend browser/code-exchange contract, then the
  same secure session snapshot and routing as password login. Password recovery,
  other social providers, and production OTP/email verification remain unsupported.

## Unknown / Unresolved Business Decisions

- Real lesson progression rules.
- XP, streak, and progress rules beyond the existing vocabulary gamification/SRS response fields and onboarding daily-goal setting. The client must not invent award formulas or level thresholds.
- Production profile data model.
- Subscription, payment, or premium behavior.
- Analytics/audit requirements.
- Offline cache or persistence semantics.
- Additional roles or permissions.
- New AI behavior beyond current pronunciation assessment flows.
- Verified dialogue contract for migrated IPA Pronunciation Learning.
- Production authentication policy beyond the verified backend auth behavior remains unresolved.

## Follow-Up Backlog

### Design Drift

- Align older `docs/design.md` notes with current implemented color/token state through a dedicated future plan.
- Audit raw visual constants outside the design-system token layer.

### Localization

- Move hardcoded Vietnamese UI copy into ARB files when touching affected flows.
- Check suspected encoding issues in rendered UI and source files before copy cleanup.

### Component Reuse

- Shared state widgets exist, but broader shared app scaffold/card/button/input/status/skeleton patterns are not confirmed.
- Add shared abstractions only after demonstrated reuse or clear product-level patterns.

### Architecture/Maintainability

- Mature feature-local pronunciation widgets may be documented as families before extraction.

### Product Ambiguity

- Do not add offline persistence, learning progression, XP/streak rules, subscriptions, analytics, password recovery, social login, OTP/email verification, or new auth behavior without approved requirements.
- Keep Dialogue Pronunciation Practice blocked until a verified migrated IPA dialogue contract exists.
- Treat demo authentication code as test/development fixture behavior, not production runtime or permanent product policy.

### Testing/Visual Verification

- UI review should cover applicable states, not only successful rendering.
- Do not add golden-test or Widgetbook infrastructure until a future plan proves value.
