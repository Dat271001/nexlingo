# Nexlingo Full-App UI Modernization Phase 0 Audit

AUDIT DATE: 2026-07-27  
AUDIT MODE: DESIGN_REVIEW_REQUIRED BEFORE PRODUCTION UI CHANGES  
WORKTREE: `D:\Flutter_Projects\nexlingo_worktrees\phoneme-assessment-v1`  
STARTING HEAD: `9116c8fc50cb23a043bf286020b0e8aebbeef3ad`

## Scope and guardrails

This audit covers the Flutter app UI only. It does not modify production Dart files, routes, BLoC behavior, repositories, Backend contracts, AI Service contracts, generated DTOs, or pronunciation Freezed architecture.

Architecture constraints to preserve:

- Do not create `BaseBloc`, `BaseEvent`, `BaseState`, or `BasePage`.
- Do not repeat the pronunciation DTO/event/state Freezed migration.
- Keep feature-local Bloc/Cubit, current dependency injection, `GoRouter`, repositories, and Backend-only API calls.
- Do not invent fake learning progress, fake AI results, fake history, or unavailable product functionality.

## Evidence gathered

Preflight:

```text
ROOT: D:/Flutter_Projects/nexlingo_worktrees/phoneme-assessment-v1
BRANCH: feature/phoneme-assessment-v1
HEAD: 9116c8fc50cb23a043bf286020b0e8aebbeef3ad
FLUTTER: 3.44.2
DART: 3.12.2
SDK CONSTRAINT: ^3.12.2
```

Inspected:

- `lib/app`, `lib/core`, `lib/shared`, `lib/design_system`, `lib/features`, `lib/l10n`, `test`, `assets`, `pubspec.yaml`
- `MaterialApp.router`, `ThemeData`, `ColorScheme`, `ThemeExtension`
- `GoRouter`, `StatefulShellRoute`, `NavigationBar`, `NavigationRail`
- `Scaffold`, feature screens, shared widgets, auth widgets, pronunciation widgets
- Bloc/Cubit usage
- Loading/empty/error/retry states
- TODO/coming soon/placeholder/mock strings

Machine-readable inventory:

```text
artifacts/ui-modernization/screen-inventory.json
```

## Route and screen inventory

Verified summary:

- Routes found: 14
- User-facing screens/surfaces found: 16
- Authenticated shell tabs: 5
- Global surfaces: AppShell and NotFoundPage

| Route/surface | Path | File | Current quality | Priority |
|---|---|---|---|---|
| SplashPage | `/splash` | `lib/app/router/app_router.dart` | bare spinner | P0 |
| OnboardingPage | `/onboarding` | `lib/features/onboarding/presentation/onboarding_page.dart` | polished custom illustrations | P2 |
| LoginPage | `/login` | `lib/features/authentication/presentation/pages/login_page.dart` | polished auth design | P1 |
| RegisterPage | `/register` | `lib/features/authentication/presentation/pages/register_page.dart` | polished auth design | P1 |
| OtpVerificationPage | `/verify-otp` | `lib/features/authentication/presentation/pages/otp_verification_page.dart` | basic, inconsistent with auth | P0 |
| HomePage | `/home` | `lib/features/home/presentation/home_page.dart` | placeholder | P0 |
| LearningPage | `/learning` | `lib/features/learning/presentation/learning_page.dart` | placeholder | P0 |
| PracticePage | `/practice` | `lib/features/practice/presentation/practice_page.dart` | modern pronunciation entry | P1 |
| PronunciationExerciseListScreen | `/practice/pronunciation` | `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart` | functional, less polished | P1 |
| PronunciationPracticeScreen | `/practice/pronunciation/:exerciseId` | `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart` | modernized | P2 |
| PronunciationHistoryScreen | `/practice/pronunciation/history` | `lib/features/pronunciation/presentation/screens/pronunciation_history_screen.dart` | modernized | P2 |
| PronunciationAttemptDetailScreen | `/practice/pronunciation/attempts/:attemptId` | `lib/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart` | modernized | P2 |
| ProfilePage | `/profile` | `lib/features/profile/presentation/profile_page.dart` | basic centered email | P0 |
| SettingsPage | `/settings` | `lib/features/settings/presentation/settings_page.dart` | basic functional controls | P0 |
| AppShell | authenticated shell | `lib/app/router/app_router.dart` | functional Material 3 | P0 |
| NotFoundPage | router errorBuilder | `lib/app/router/app_router.dart` | shared empty state | P2 |

## Existing design foundations

APP_THEME_PATH: `lib/design_system/theme/app_theme.dart`

COLOR_SYSTEM:

- `AppColors` and `AppColorScheme` ThemeExtension.
- Current brand: primary violet `#5B5FEF`, secondary teal `#25B99A`, accent amber `#FFB547`, success/warning/error/info semantic colors.

TYPOGRAPHY_SYSTEM:

- `AppTypography.textTheme(AppColorScheme)`.
- No custom font in `pubspec.yaml`.

SPACING_SYSTEM:

- `AppSpacing`: 4px-based scale.
- Duplicate naming exists: `space1..space20` and `xs/sm/md/lg/xl/xxl`.

RADIUS_SYSTEM:

- `AppRadius`: 8, 12, 16, 20, 24, 28, pill.
- Duplicate naming exists: `small/medium/large` and `sm/md/lg`.

SHADOW_SYSTEM:

- No central shadow token; shadows are ad hoc in auth/practice.

ICON_SYSTEM:

- Material Icons only.

SCREENUTIL_USAGE:

- `flutter_screenutil`, `ScreenUtil`, `.sp`, `.w`, `.h`, `.r`, and `Dimens` were not found in app source.

SHARED_COMPONENTS:

- `AppEmptyState`, `AppErrorState`, `AppLoadingIndicator`, `AppSectionHeader`
- Auth widgets: `AuthBackground`, `AuthCard`, `AuthHeader`, `AuthTextField`, `AuthPrimaryButton`, `AuthNavigationPrompt`
- Pronunciation-specific feedback/history/detail/recording widgets

NAVIGATION_SHELL:

- `GoRouter`
- `StatefulShellRoute.indexedStack`
- Material 3 `NavigationBar` on compact screens
- `NavigationRail` at width `>= 600`

LOCALIZATION_SYSTEM:

- ARB files with generated `AppLocalizations`.
- `app_vi.arb` contains older mojibake strings while newer pronunciation strings are correctly escaped Unicode. This is a visual/copy quality issue to fix after approval.

## Current visual language

Most polished areas:

1. Login/register: violet gradient, rounded white auth card, clear header, 52px primary button, subtle motion.
2. Onboarding: friendly custom illustrations and simple step flow.
3. Pronunciation result/history/detail: modern cards, status chips, fail-safe states, technical details.
4. Practice entry: strong gradient pronunciation card.

The product already has a friendly modern learning identity. The modernization should evolve that identity rather than replace it.

## Main inconsistencies

- Home, Learning, Profile, and Settings are placeholder/basic while Practice/Pronunciation are modern.
- OTP verification visually breaks from login/register.
- Splash is a bare spinner and does not use existing `splashTitle`.
- Exercise list uses raw difficulty colors and `AppSpacing.md` as radius.
- Settings segmented controls may overflow in Vietnamese/large text.
- Profile lacks a real profile header or grouped account surface.
- There is no shared `AppCard`, `AppPageHeader`, `AppFeatureCard`, `AppListTile`, or `AppStatusBadge`.
- Shadows/elevation are not centralized.
- App state widgets are useful but visually minimal.
- Several Vietnamese strings need encoding/copy cleanup.

## Design directions

### Direction A — Evolved existing design

Visual characteristics:

- Keep the violet/teal brand and Material 3 shell.
- Promote existing auth/pronunciation patterns into shared components.
- Modernize placeholders into honest module surfaces without fake data.
- Standardize cards, page headers, state views, list tiles, status badges, spacing, radius, and shadows.

Advantages:

- Lowest behavior risk.
- Best fit with current polished screens.
- Preserves the pronunciation demo UI.
- Easy to ship in vertical slices.

Risks:

- Less visually dramatic than a complete redesign.
- Requires discipline to avoid one-off decoration.

Estimated code impact: medium.  
Compatibility with current base code: highest.

### Direction B — Friendly learning experience

Visual characteristics:

- Softer cards, more illustrations/icons, more coaching-style empty states.
- Warmer hierarchy and friendlier interaction copy.

Advantages:

- Strong learning-product personality.
- Can make unavailable modules feel more intentional.

Risks:

- Easy to become childish.
- Higher risk of accidentally inventing fake progress or recommendations.

Estimated code impact: medium-high.  
Compatibility with current base code: good.

### Direction C — Minimal professional experience

Visual characteristics:

- More restrained surfaces, fewer gradients, stronger typography, minimal decoration.

Advantages:

- Clean and stable.
- Good for future production hardening.

Risks:

- Fights the existing auth/onboarding/practice language.
- Could make Nexlingo look generic.

Estimated code impact: high.  
Compatibility with current base code: medium.

## Recommended direction

Recommended: Direction A — Evolved existing design.

Reason:

The repository already has enough brand structure to build on: violet/teal identity, Material 3, rounded cards, friendly auth/onboarding, and modernized pronunciation feedback. Direction A makes the whole app consistent without changing business behavior or replacing screens that already work.

## Proposed design system

### Color

Use existing palette:

- Primary: `AppColors.primary` `#5B5FEF`
- Primary dark: `AppColors.primaryDark` `#4549C8`
- Primary surface: `AppColors.primaryLight` `#EEF0FF`
- Secondary: `AppColors.secondary` `#25B99A`
- Secondary surface: `AppColors.secondaryLight` `#E7F8F3`
- Accent: `AppColors.accent` `#FFB547`
- Background: `AppColorScheme.background`
- Surface: `AppColorScheme.surface`
- Raised surface: `AppColorScheme.surfaceRaised`
- Success: `AppColors.success`
- Warning: `AppColors.warning`
- Error: `AppColors.error`
- Info: `AppColors.information`

Pronunciation status colors should remain semantic:

- Correct: success green
- Nearly correct: warning/olive family
- Wrong: error red
- Unassessed: neutral muted

### Typography

Use the existing `AppTypography` / Material `TextTheme`:

- Display/hero: `displaySmall` or `headlineLarge`
- Page title: `headlineSmall` or `titleLarge`
- Section title: `titleMedium`
- Card title: `titleMedium` / `titleSmall`
- Body: `bodyLarge` / `bodyMedium`
- Secondary body: muted `bodyMedium` / `bodySmall`
- Caption: `bodySmall` / `labelSmall`
- Button: `labelLarge`
- Status label: `labelSmall` / `labelMedium`

Do not add a new font.

### Spacing, radius, elevation, controls

- Keep 4px spacing scale.
- Prefer `spaceN` names for new shared components.
- Page padding: 16–20 on compact phone, 24–28 on medium, 32–40 on expanded.
- Cards: 16–20 radius.
- Hero cards/sheets: 24 radius.
- Pills: `AppRadius.pill`.
- Add a small shadow/elevation scale only after approval: border-only, subtle card shadow, dialog/hero shadow.
- Icon-only tap target: approximately 48x48.
- Standard icon: 20–24.
- Hero icon box: 48–56.
- Primary button height: 52.
- Secondary button height: 44–48.
- Text field min height: 54.

## Implementation roadmap after approval

### Phase A — Design foundation and application shell

Screens/surfaces:

- AppTheme
- AppShell
- SplashPage
- NotFoundPage
- Shared state widgets

Likely shared components:

- `AppCard`
- `AppPageHeader`
- `AppListTile`
- `AppStatusBadge`
- `AppFeatureCard`
- Optional composed `AppScaffold`; no inheritance-heavy base page.

Risk: medium.

### Phase B — Authentication and onboarding

Screens:

- LoginPage
- RegisterPage
- OtpVerificationPage
- OnboardingPage

Primary work:

- Bring OTP into auth visual system.
- Keep login/register callbacks and BLoC behavior.
- Verify keyboard, 320px, Vietnamese, and large text.

Risk: medium.

### Phase C — Home and primary navigation tabs

Screens:

- HomePage
- LearningPage
- PracticePage
- ProfilePage
- SettingsPage

Primary work:

- Replace placeholder/plain centered content with honest modern surfaces.
- Do not invent progress or fake dashboard data.
- Use authenticated user data only where already available.

Risk: low-medium.

### Phase D — Pronunciation vertical slice alignment

Screens:

- PronunciationExerciseListScreen
- PronunciationPracticeScreen
- PronunciationHistoryScreen
- PronunciationAttemptDetailScreen

Primary work:

- Preserve recording retry fix and all current BLoC/API behavior.
- Align exercise list with shared cards/badges.
- Only lightly align already-modern result/history/detail components.

Risk: medium because this is demo-critical.

### Phase E — Dialogs, overlays, state views, and accessibility

Surfaces:

- SnackBars
- Permission panels
- Recoverable error panels
- Technical details
- Loading/empty/error views

Primary work:

- Standardize copy, semantics, tap targets, and status not communicated by color alone.

Risk: medium.

### Phase F — Android visual QA and final review

Deliverables:

- `artifacts/ui-review/full-app-v1/`
- `artifacts/ui-modernization/visual-review-matrix.json`
- Width review: 320, 360, 390, 430
- Text scale review: 1.0, 1.3, 1.5 where practical
- Final verification commands and clean git status

Risk: medium due device/emulator availability and large-text/Vietnamese coverage.

## Testing strategy after approval

Use TDD for production UI or behavior changes.

Minimum tests:

- Shared component widget tests: card, page header, list tile, status badge, loading/empty/error, button states.
- Screen tests for changed screens: initial/data/empty/error/long text/large text where applicable.
- Existing router, auth, pronunciation, responsive, and shared widget tests must remain green.

Final verification after implementation:

```powershell
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm dart format lib test
fvm flutter analyze
fvm flutter test
fvm flutter build apk --debug
git diff --check
git status --short
```

## Approval gate

Do not implement production Dart UI changes until the user replies:

```text
APPROVE DESIGN. Continue implementation.
```

DESIGN_REVIEW_REQUIRED
