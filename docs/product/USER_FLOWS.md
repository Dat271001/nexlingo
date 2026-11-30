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

### Student Classrooms

Practice -> Learning tools -> My classes -> Class detail -> Assignments / Syllabus / Materials.
The standalone Assignments shortcut is removed from Practice. Existing direct
assignment routes remain available. Class assignments share the compact status
dropdown and assignment cards; filtering preserves backend pagination and access.
Home provides a course discovery banner. Opening the catalog, not rendering
Home, requests its contents.
Class detail calls `GET /api/v1/student/courses/{courseId}`; membership,
inactive-class and plan errors remain distinct and hide protected content.
After authorized detail loads, online lessons appear below course information,
above the tabs, with a localized empty state when none exist. They share the
existing published-week read; the roadmap tab shows non-live activities only.
Each week starts expanded and can be collapsed without another request.
Explicit Join retains backend LIVE_NOW eligibility and the existing join-live
POST/external meeting URL handoff. See
[Course Live Sessions](../superpowers/specs/2026-11-16-course-live-sessions.md).
COURSE and MATERIAL notifications open class detail directly and preserve Back
to the inbox. Materials require an explicit authenticated open; temporary files
are passed to the native viewer without credentials and purged on session
teardown/restoration. No self-enrollment, teacher tooling or inferred syllabus
completion is added. See [Student Classrooms](../superpowers/specs/2026-10-31-classroom.md).

Courses uses one scrollable overview: active enrolled courses and real course
discovery. Requests/recent decisions open from the AppBar request-history icon;
its badge represents pending/waitlisted requests, not approved history.
The compact introduction and three navigable summary values remain visible.
Enrolled previews use a horizontal carousel; discovery uses horizontal tiles.
Each compact enrolled card opens its own existing detail when tapped. Multiple
active enrollments retain backend order; See all opens the paginated collection.
Large text switches these previews to a readable vertical layout.
See-all entries open paginated collections; accepted enrollment/cancellation
invalidate only related sections on return. Catalog actions remain server-owned.
The legacy explore entry opens the unified overview; `view=catalog` opens
the dedicated paginated discovery collection without tabs. See
[Courses Dashboard](../superpowers/specs/2026-11-15-courses-dashboard.md).

Courses has a draggable Messages control; Course Detail has a top-right header
action opening its exact responsible teacher directly, not the shared inbox.
This course entry checks the actual current plan inside its destination;
non-Pro-Max/9451 opens Premium, while unknown/network errors keep retry there.
The conversation header/composer appear immediately; pair resolution and history
load in that same route, without a second chat-page navigation.
See [Direct Course Teacher Chat](../superpowers/specs/2026-11-16-course-teacher-chat.md).
An identified Pro Max introduction uses the existing upgrade
flow when access is denied, without a red error banner. Courses also preserves
backend-returned read-only history independently of new-send access.
From Courses, authorized learners open a full-page teacher inbox, merging contacts and
existing conversations into one thread per teacher across all classes. Selecting
a row opens immediately; new pairs resolve inside the destination screen.
Messages entry also opens immediately, with access checks and retry there.
Returning updates cached inbox rows quietly in backend order, preserving scroll;
only loading another page displays a footer spinner. Incoming bubbles include
the teacher's avatar, name and timestamp. There is no contact-selection sheet.
  Outgoing bubbles omit name/avatar; only the latest outgoing bubble shows its
  timestamp and successful delivery/read status. Older pending/failed messages
  retain status and retry. The rounded outlined composer contains Send, which
  requires non-whitespace text and current permission, including with attachments.
Backend contact/send eligibility, CHAT push routes and permitted read-only history
remain authoritative. Unknown/network errors are not treated as upgrade needs. See
[Pro Max Chat](../superpowers/specs/2026-11-12-pro-max-chat.md).

The shared socket activates only while a course/messages route is visible, not
at app startup. Leaving the area/backgrounding disconnects without ending the
authenticated chat session; returning reconnects and backfills. Known inbox rows
open with their account-bound header immediately, while authorized REST loads
history. Inbox order comes from backend; recovery remains automatic or pull-to-
refresh, without a top-right refresh action.

### Learning Progress

Home answers what to study today; Roadmap what comes next; Practice what to
practise; Progress what has changed. The Progress tab shows a compact summary,
then opens Activity, Skills or Milestones. Summary, profile and 7d history feed
compact previews on the tab; full milestone data loads on entry. Loaded data
snapshots passed to detail screens are account-bound. Skills lead to evidence
details and existing reports. Range changes request only history;
visible return/resume refreshes sections without polling. Failed sections keep
their previous in-memory data and provide banner/retry. No disk cache is added.
Skills open evidence details and existing vocabulary/IPA/speaking reports;
focus skills link into existing practice destinations. Placement-only scores
remain labeled; missing Speaking is unassessed. Backend 5017 offers the existing
session/account-setup resolver, not a guessed placement session or local score.

### Onboarding / Auth / Session

Evidence: `lib/app/router/app_router.dart`, `lib/features/authentication/`, `lib/features/onboarding/`, `README.md`, `test/app/router/app_router_test.dart`, session/auth tests.

Flow:
App launch -> local App Onboarding when `hasSeenAppIntro` is missing/false -> Start persists the flag -> three slides -> Skip/finish -> Login immediately. Intro completion does not restore a session or resolve account setup, and any remaining flag write does not block Login. Stored credentials are not cleared. On subsequent normal startup, restored secure identity uses the same aggregate/status resolver as Login; detailed route hints are ignored. Missing credentials or authoritative refresh rejection opens Login; a transient refresh failure does not revoke credentials.

Fresh Login -> one POST login -> atomic secure tokens/identity/aggregate snapshot -> central resolver. Auth aggregate true or explicit null needs no onboarding status or profile GET; false reads status once. Unknown status opens the recoverable setup hub. Login never parses nextStep.

Register -> validated form -> pending six-digit email OTP (not an account)
-> accepted verification -> AuthResponse -> existing session/onboarding resolver.
Resend uses the email-query endpoint and server timing. Failures retain the
current step. No polling, sensitive URL parameters or automatic POST replay.

Login -> Forgot Password (preserves typed email) -> public POST with query email
-> neutral six-digit OTP verification -> backend resetToken -> new password and
local confirmation -> accepted reset -> Login. Recovery never authenticates.
Resend reuses forgot-password. Forms lock during requests and honor Retry-After;
OTP expiry is ten minutes per user, registration timing and reset-grant expiry
come from backend metadata. No sensitive data persistence or automatic POST retry.
See [Email OTP auth](../superpowers/specs/2026-10-28-auth-email-otp.md).

Login entry requests notification permission after the first frame without
blocking navigation or form input. Intro/Register do not trigger this prompt;
late Firebase initialization must not prompt after leaving Login. Permission
denial/failure does not block authentication, and device-token registration
remains authenticated/account-scoped. The installed permission flag prevents
repeated OS prompts.

Google Login -> system browser `/oauth2/authorization/google` -> backend callback
`englishapp://oauth2/redirect?code=UUID` -> one public POST
`/api/v1/auth/oauth2/exchange` -> same secure snapshot/resolver as password Login.
No separate user/session pipeline. Cancel is silent; expired/locked/network errors
use the shared transient banner on Login. Retrying starts a new browser flow,
never replays the code.
Cold callbacks from a user-initiated flow resume Login rather than restoring an old
account. Native browser/device integration still requires manual QA.

Placement entry:
`nextStep = PLACEMENT_TEST` -> intro -> explicit Start -> backend placement start -> question flow. When status includes a valid positive `activePlacementSessionId`, the existing resume path instead calls start once when mounted and renders the returned question/session/progress. Rebuilds do not call start again; failures require explicit retry.

Verified backend status semantics:
October 3 contract: the seven official status nextStep values are authoritative, while individual completion booleans support display only. Auth aggregate true goes Home without a status read. Within a status response, only COMPLETED routes Home; COMPLETE requires explicit finalization.

Placement limitations:
Resume has no Skip and does not restore unsent local answers/audio. Backend session reuse remains backend-owned; Mobile follows the start response without inventing a question index. Placement Skip success on first-time entry re-resolves backend account setup status and does not render Placement Result. Unknown/inconsistent statuses remain recoverable unsupported states.

Setup recovery (October 3):
Unknown routing uses the recovery hub with retry/logout, never a guessed destination.
ROADMAP_GENERATING uses screen-scoped GET roadmap/status polling, paused while hidden
or backgrounded. Positive retryAfterMs is respected; otherwise backoff grows from
2 seconds to 10 seconds. READY fetches roadmap then status; FAILED stops polling.
Back never opens committed steps. Unsaved Goal/Settings substeps may be revisited
inside the current form only. No local detailed step is persisted for routing.

Roadmap/settings/completion:
ROADMAP_FAILED -> explicit official POST roadmap/retry -> GET status -> central
resolver. SETTINGS -> GET roadmap summary -> supported daily XP/reminder choices
-> POST settings -> GET status. COMPLETE -> explicit Finish -> POST complete ->
GET status -> Home only when nextStep is COMPLETED. No automatic
mutation retries; accepted mutations followed by failed GET retry only that GET.

Goal Survey flow:
Authenticated account setup -> backend resolves Goal Survey destination -> feature-owned Goal Survey renders the product-approved local mobile catalog -> user selects supported predefined options -> local validation -> `GoalSurveyRepository.submitGoalSurvey` with backend-supported fields only -> success requests backend account setup status re-resolution. Goal Survey success does not locally guess Settings, Congratulations, or Home.

Goal Survey limitations:
The typed catalog submits learningGoal and 1-3 focusSkills using backend enum codes. Optional dailyStudyMinutes is 5-120 and otherGoalText supports at most 200 characters; no new free-text editor is introduced. Locked survey responses trigger status resolution, not another mutation.

Register flow:
Unauthenticated Register -> local validation -> `RegisterBloc` / `RegisterUseCase`
request -> pending OTP -> Registration successful -> explicit Login -> credential
login -> authenticated session/setup resolver. Registration verification does not
persist or activate its returned credentials on Mobile.
Only verify creates the account; sending a code does not. The app starts its
session only after the user signs in from Login.
The October 4 presentation removes the local terms checkbox/gate. A notice below
the Register and Login buttons links to the same public Terms and Privacy pages
as Profile. Backend registration fields and other validation remain unchanged.

Session flow:
Secure token envelope with identity -> aggregate/status resolver -> destination. Profile /me remains feature-owned. Legacy snapshots without authoritative aggregate metadata use credential refresh recovery; explicit null is not incomplete. Session generations discard late account results. Transient refresh failures retain credentials; rejected credentials clear them.

Change Password flow:
Authenticated Settings -> Change Password -> local validation -> backend submission -> success returns to Settings with localized feedback. The authenticated session remains active.

Applicable alternatives: session restoring, onboarding status loading/failure, placement question loading/failure, unanswered placement question, placement submission in progress/failure, Goal Survey local validation failure, Goal Survey backend failure with selected options preserved, goal/settings validation or backend failure, explicit onboarding completion in progress, session expired, unknown route, local Login validation failure, Login loading/submission, Login authentication failure, stale Login authentication failure cleared by credential edit, Register local validation failure, Register backend failure, Change Password local validation failure, Change Password authentication failure, logout remote failure with mandatory local cleanup, App Onboarding already seen, existing valid secure session with App Onboarding not yet seen, refresh success without Login flash, refresh failure with secure cleanup, COMPLETED startup without setup forms, null/future nextStep with friendly Retry/Logout and no raw diagnostics, placement start failure, placement skip success followed by backend-derived status re-resolution, placement submit failure with current question preserved, blocked Goal Survey Other/custom free text, logout from placement intro preserving App Onboarding state.

### Shell / Main Navigation

Evidence: `StatefulShellRoute.indexedStack` in `lib/app/router/app_router.dart`, localized tab labels, `test/app/router/app_router_test.dart`.

Flow:
Authenticated shell -> Home, Roadmap, Practice, Progress, or Profile tab -> branch keeps its own navigation stack. Re-selecting the active tab does not reset that stack. Settings is under Profile.

In-app child screens and Home shortcuts use push so AppBar/system Back returns to the actual caller, including cross-area links. Tab selection and explicit Home/Profile root switches remain root transitions. Direct URLs retain canonical ancestors; IPA history is nested under its detail without changing the URL. Practice groups vocabulary overview/words/topics/flashcards/review, games, IPA and AI Speaking. Existing /learning URLs belong to the Practice branch; the vocabulary overview retains a Back action to the hub. Progress reads existing vocabulary stats/summary and links to vocabulary progress, IPA mastery and game history. Only the five tab roots show shell navigation; vocabulary overview, catalog/detail/selection and Settings screens hide it. The searchable word catalog is labeled Dictionary; topic-specific lists retain their topic names. Active learning/recording keeps its existing exit confirmation. Legacy Speaking and Settings URLs redirect to the same supported destinations.

The same five-item bottom bar is used in portrait and landscape.

### Seasonal Home Personalization

Home -> translucent palette action at the bottom-right of its full-bleed scenic header ->
`/home/personalization` on the root navigator, without bottom tabs -> swipe or
tap Spring/Summer/Autumn/Winter -> Apply -> Home at the previous scroll offset.
Preview uses the shared scenic header without Today Plan or API reads. Back discards
the draft; Apply stores a device-local account-scoped preference. Theme changes
do not refresh learning data. Invalid/missing preferences fall back to Summer.
Home itself has no horizontal theme-switch gesture.
The saved season shows an Already applied state. Other seasons enable Apply; Back exits without saving. Four visual thumbnails and finite swipes
control the same local draft. No confirmation dialog is required.

### Adaptive Today Plan

October 7: Authenticated Home reads `GET /recommendations/today` and opens a
dedicated Today Plan page from the compact floating plan card or its CTA. Both screens share one
account-scoped in-memory state. The backend owns the date, timezone, order,
minutes, progress and completion. Returning from an activity refreshes once;
pull-to-refresh is explicit. Refresh errors retain the last good plan. Logout
or account replacement discards it; there is no polling or persistent cache.

Typed destinations reuse SRS review, vocabulary topics, IPA detail, speaking
scenario entry and the exact roadmap version/module. Invalid or unsupported
targets show transient feedback without starting other content. Assignment
cards remain visible but cannot open, as explicitly approved while the app has
no Assignment feature. Learner Profile has a separate read API/model and does
not block Today Plan. No local completion mutation, invented reward or derived
activity completion count is introduced.

### Personalized Roadmap

Roadmap tab -> GET /api/v1/onboarding/roadmap/progress -> ordered milestone weeks and backend module states. Current week comes only from currentWeek; percentages come directly from the response. Vocabulary modules open an existing topic when topicId is positive, otherwise the catalog; Pronunciation and Speaking open their existing entry flows. Locked/unknown modules cannot open learning. Returning from a module or pulling to refresh reloads the read model, retaining previous data during refresh.

No target CEFR, week completion, unlock condition, estimated minutes or current-module badge is inferred. nextSuggestedModule identity semantics and contentItemIds destination semantics remain undocumented. See [Roadmap contract](../superpowers/specs/2026-10-03-roadmap-tab-practice-hub.md).

### Contextual Vocabulary

Evidence: `lib/features/vocabulary/`, vocabulary contract/domain/state/widget tests, and Learning-shell router coverage. Declared contracts were inspected against the production Azure OpenAPI on 2026-09-11. Authenticated vocabulary writes and media playback have not been verified on a physical device for this increment.

Practice -> Vocabulary Home -> topics or searchable A1-C2 word catalog -> word detail -> explicit flashcard reveal. Detail exposes available US/UK audio and typed example/collocation/nuance/dialogue content. Missing optional media/content is not invented.

Due review -> bounded server queue -> optional tap/Check reveal -> AGAIN/HARD/FAIR/GOOD/EASY -> server acknowledgement -> short feedback -> automatic next card -> batch result. Ratings are visible on both faces. Check requires nonblank input and compares it with the provided meaning (case and whitespace normalized), showing only a green/red input border. It never submits a rating or writes progress. Learning flashcards use the existing word/topic/catalog source with the same rating flow, as explicitly approved on October 4. Completing a batch does not claim mastery or that all daily review is complete. Failed submissions retain the card, clear selection styling, and show an actionless transient banner; re-tapping the rating retries the frozen payload. Different ratings cannot replace an ambiguous pending write. Explicit missing-progress rejection (8005) permits a fresh rating attempt but does not create local progress. Both per-card time and automatic advancement pause while hidden/backgrounded. Overview summary counts and progress filters remain server-owned.

Mini-games -> topic -> playable words in server order -> start/resume one word -> Match the meaning, Listen & Choose, Word Scramble, Fill in Context -> server feedback after each answer -> Continue -> server completion/result. Each answer sends only answer + UUID; an ambiguous failure retains the exact payload for explicit retry. Cross-device conflicts reload the round snapshot. No locally generated questions, scoring, best-effort dropping, or calls to removed game endpoints occur in live routes. Returning refreshes the word list. Matching chooses one meaning; Fill uses text input; multi-word Scramble preserves server grouping.

Practice -> Learning tools -> My classes -> Class detail -> Assignments (All/To do/Submitted/Graded) -> vocabulary assignment word list -> complete all required words -> Submit/Resubmit with an empty body -> immutable submitted snapshot and teacher feedback when graded. The existing `/learning/assignments` direct route remains supported; old nested game links redirect there. Server available/canSubmit/status control actions without requiring a local round ID; 9014 refreshes and highlights missing words. Speaking and Pronunciation details open the existing practice routes and submit their server result reference. Unknown modules remain unavailable. Pro Max access classification is deferred. No class-management or teacher authoring surface is introduced.

Completed round -> Done -> retained word list, or Play again -> a new server round.
Word list/catalog Back -> actual caller (Home, Learn or topic). Completed flashcard/review
-> Back -> source detail/catalog/Home; standalone fallback remains Learn.
Flashcard submission shows a circular loader only inside the selected rating,
locking all five actions. No loading or receipt block is appended below the card.
Batch completion replaces the study screen with the mascot result page, real
reviewed count and returned XP when available; Done returns to the caller.
Empty due review centers its icon/message without Learn New or Check More
buttons; pull-to-refresh remains. Review completion also omits Check More.
Review uses AppBar Back rather than Close, retaining active-session confirmation.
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
Profile -> Settings -> Appearance or Language -> select an option -> preference
persists and app rebuilds -> Back returns to Settings with the current selection.
The Settings index uses Account, System settings, Support and Account management
sections with navigation rows, not inline preference controls.

Profile itself is a compact learner capability overview. Gear -> Settings also
owns personal information, learning plan, password, legal/support and confirmed
logout/deletion. Pushed account details return to Settings, then Back to Profile.
Skills open existing Progress details and return to Profile without changing tabs.

Applicable alternatives: system theme, system locale, logout action.

### Android Subscription Upgrade

Evidence: `features/premium/`, `app/billing_scope.dart`, and the
[approved billing contract](../superpowers/specs/2026-10-16-google-play-billing.md).

Home/Profile Settings/AI quota prompt -> existing Premium route -> backend products and
current plan -> Google price -> explicit purchase -> backend verify -> complete
eligible purchase -> refresh ai-usage. Back keeps the account-owned listener alive.
Login starts one listener and restores; logout discards account-specific state.

PREMIUM only offers PRO_MAX, with a verified Google replacement purchase when
applicable. PRO_MAX has no buy CTA. Pending/unverified purchases never grant local
access or get completed. Restore re-verifies; manage opens Google subscriptions.
Missing products, package mismatch, unavailable store, verification errors and
empty restore have localized feedback and recovery without duplicate purchases.

## Inferred From Current Implementation

### End-of-Roadmap Assessment

Backend eligibility exposes a shared Home/Roadmap entry. Explicit Start opens the
final assessment using the shared Placement controls; an active server session
resumes with its current unanswered question. Completion opens the server report,
including pending feedback. Creating the next roadmap requires another explicit
action and confirmed generation/version before navigation. Logout disposes the
account-owned state. See [assessment spec](../superpowers/specs/2026-11-02-final-assessment.md)
for recovery boundaries and nullable/dynamic response handling.

- Home quick actions suggest pronunciation practice is currently one of the strongest product entry points.
- Home and Progress display available backend-provided XP/streak/vocabulary metrics; they do not establish app-wide course progression rules.
- Profile exposes authenticated identity and a compact capability summary; its Settings gear owns account actions. Profile editing and entitlement are not invented.
- Roadmap displays backend progression; Mobile does not infer curriculum or unlock rules.
- Demo authentication remains available as test/development fixture behavior only; it is not production runtime behavior.

## Unknown / Unresolved

- Backend curriculum/unlock rules and the identity semantics of nextSuggestedModule.
- XP, streak, achievement, and progress rules beyond the verified vocabulary response fields and onboarding daily XP goal setting.
- Profile editing, avatar, learner level, or account management depth.
- Payment channels outside the verified Android Google Play flow, promotional
  offers/multiple base plans and PRO_MAX teacher/class placement.
- Offline learning or cache semantics.
- Analytics/audit events.
- Social providers other than Google and native email-link callback behavior.
- New AI capabilities beyond current pronunciation assessment behavior.
- Dialogue Pronunciation Practice is temporarily unavailable in the migrated Pronunciation Learning module because the current IPA OpenAPI exposes no verified dialogue contract.
