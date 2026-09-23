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
- Account Setup: authenticated backend-driven setup orchestration from `/api/v1/onboarding/status`.
- Account Setup Cache: account-scoped, non-authoritative optimization for backend-confirmed setup evidence and local completion acknowledgement.

## Known Authentication Runtime

- The current runtime uses real backend auth endpoints for Login, Register, refresh-token, `/me` session restoration, Change Password, and logout.
- Login submits through `LoginBloc` -> `LoginUseCase` -> repository -> token/session pipeline. Successful Login establishes the authenticated session, and router/session redirect moves the user into the protected shell.
- Register success is a non-authenticating `Result<void>` flow: localized success feedback, then Login. Production Register has no OTP transition.
- App Onboarding is local installation-level state. The app stores only `hasSeenAppIntro` in SharedPreferences and shows the public intro before authentication when the flag is missing or false.
- Authenticated account setup is account-level backend state. The app resolves `/api/v1/onboarding/status` after authentication and before entering the protected shell.
- Account Setup Cache is account-scoped and non-authoritative. It is an authenticated performance optimization and must not fabricate backend placement, goal, settings, CEFR, or completion facts.
- Flutter setup ownership is split across local App Onboarding, Placement Test, Goal Survey, and app-level account setup orchestration. `app/account_setup` coordinates destinations only.
- First-time Placement Test entry is explicit. The app shows a placement intro before calling the backend start endpoint.
- Verified backend status semantics: `placementTestCompleted == false`, `goalSurveyCompleted == false`, and `nextStep == GOAL_SURVEY` means Placement Test is the current required setup step; Goal Survey is the next backend step after placement completion.
- User-approved September 22 policy: consistent `placementTestCompleted == false` plus `nextStep == PLACEMENT_TEST` enters resume and calls the existing start endpoint once per new view. Backend-returned question/session/progress is authoritative; rebuilds do not restart it and errors require explicit retry. Skip is unavailable on resume.
- Placement Skip re-resolves backend account setup status and does not render Placement Result. Placement Result is shown only after actual Placement Test completion using backend result data.
- Resume does not restore unsent local answers/audio or independently guarantee server session reuse; it implements the user-requested start-based continuation.
- Goal Survey is an independent setup feature with a product-approved local mobile catalog. The catalog was approved during the final setup-flow cycle; it was not recovered as legacy implementation evidence.
- Goal Survey Other/custom free text remains blocked because `GoalSurveyRequest` has no verified custom/free-text field.
- Unknown or internally inconsistent backend onboarding status enters a recoverable unsupported/ambiguous state. The app preserves and displays raw backend evidence, offers Retry, and must not guess another destination.
- Placement-test results are backend-scored. The client renders server-returned questions, submits answers, and displays the server-returned CEFR/result data; it does not calculate placement locally.
- Logout attempts the verified remote logout when applicable, and local token/session cleanup is mandatory regardless of the remote outcome.
- Demo authentication remains isolated test/development fixture behavior only, not production runtime or permanent product policy.
- Password recovery, social login, and production OTP/email verification are unsupported in the current product.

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
