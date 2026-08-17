# Honest Home Hub Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Redesign Home into a truthful practice-first launch hub for existing pronunciation capabilities.

**Architecture:** Keep Home presentation-only. `HomePage` reads the existing `SessionBloc` state for greeting text, uses existing route constants for navigation, and introduces no Home repository, BLoC, Cubit, use case, backend call, or API contract. Home-specific widgets stay private in `lib/features/home/presentation/home_page.dart`.

**Tech Stack:** Flutter, Dart, `flutter_bloc`, `go_router`, Flutter gen-l10n ARB, existing `AppColors`, `AppColorScheme`, `AppSpacing`, `AppRadius`, `ResponsiveBuilder`, and `ContentConstraints`.

## Global Constraints

- Approved source of truth: `docs/superpowers/specs/2026-08-17-honest-home-hub-design.md`.
- Do not re-brainstorm, redesign, or broaden the approved scope.
- Preserve the authenticated shell, shell indexes, mobile floating bottom navigation, tablet `NavigationRail`, route constants, and downstream pronunciation screens.
- Sentence pronunciation is the single primary Home CTA.
- Dialogue practice is the prominent secondary action.
- Pronunciation history is a smaller utility action.
- Do not promote Learning on Home.
- Do not invent XP, streak, vocabulary progress, course progress, levels, daily goals, achievements, recommendations, or other learning metrics.
- Do not add Home async data, Home repository, Home BLoC, Home Cubit, Home use case, backend call, API contract, auth/session model change, or pronunciation business-logic change.
- Greeting fallback uses only existing `AuthenticatedUser.fullName`, then `AuthenticatedUser.email`, then a localized generic greeting.
- All Home user-facing copy must come from ARB localization.
- Use existing design tokens and responsive helpers. Do not add packages, new design-system abstractions, new breakpoints, Widgetbook, golden infrastructure, or new tooling.
- Navigation tests must tap actual rendered Home controls instead of using direct router navigation as a substitute for interaction coverage.
- Every behavioral implementation must have a preceding real RED test. RED must be an assertion/test failure against compiling tests, not a missing generated getter or other compile error.

---

## Execution Preflight

- Do not implement on `main`.
- Use `superpowers:subagent-driven-development`; during execution, use `superpowers:using-git-worktrees` to create the isolated implementation workspace.
- Create the implementation workspace/branch from the corrected plan commit that descends from original approved plan commit `da0880d6860492bc6947fd6c1e8b4ffee86f9361`. Verify before implementation:

```bash
git merge-base --is-ancestor da0880d6860492bc6947fd6c1e8b4ffee86f9361 HEAD
```

- Confirm the approved spec commit and both plan commits are preserved in branch history.

## Current Implementation Notes

- `lib/features/home/presentation/home_page.dart` currently contains hardcoded Vietnamese text, a promo banner wired to `AppRoutes.pronunciationDialogues`, a quick-action grid, a Learning/vocabulary card, a fake daily progress card, and a mini feature strip.
- `AuthenticatedUser` currently exposes `id`, `fullName`, and `email`.
- `SessionState.authenticated` carries `AuthenticatedUser user`.
- Existing Home routes are:
  - `AppRoutes.pronunciationList` = `/practice/pronunciation`
  - `AppRoutes.pronunciationDialogues` = `/practice/pronunciation/dialogues`
  - `AppRoutes.pronunciationHistory` = `/practice/pronunciation/history`
- Existing responsive helpers are `ResponsiveBuilder`, `ResponsiveInfo`, `DeviceClass`, `AppBreakpoints`, and `ContentConstraints.pagePadding`.
- Existing router tests in `test/app/router/app_router_test.dart` already create authenticated router dependencies and fake pronunciation routes for exercise/dialogue navigation.
- Current mobile shell geometry is `76` bar height + `20` center overlap + `8` bottom margin = `104` logical pixels before the bottom system inset. Home content must keep bottom padding of `MediaQuery.paddingOf(context).bottom + 104` unless a later approved shell API replaces this local compatibility constant.

## File Structure

- Modify: `lib/features/home/presentation/home_page.dart`
  - Replace hardcoded Home UI with localized, truthful, private Home widgets.
  - Consume `SessionBloc` only for greeting.
  - Use existing `AppRoutes` for three Home actions.
  - Use testable keys:
    - Task 1: `homeGreetingText`, `homePronunciationHero`, `homeSentencePronunciationCta`, `homeDialoguePracticeAction`, `homePronunciationHistoryAction`
    - Task 2: `homeContentContainer`
- Modify: `lib/l10n/arb/app_en.arb`
  - Add Home-specific keys listed below.
- Modify: `lib/l10n/arb/app_vi.arb`
  - Add Vietnamese translations for the same Home-specific keys.
- Modify through `fvm flutter gen-l10n`: `lib/l10n/generated/app_localizations.dart`
- Modify through `fvm flutter gen-l10n`: `lib/l10n/generated/app_localizations_en.dart`
- Modify through `fvm flutter gen-l10n`: `lib/l10n/generated/app_localizations_vi.dart`
- Create: `test/features/home/presentation/home_page_test.dart`
  - Focused Home widget tests for localized copy, greeting fallback, unsupported claims, layout, and semantics.
- Modify: `test/app/router/app_router_test.dart`
  - Add router tests that tap the actual Home controls and assert the resulting route.

## ARB Keys

Add these keys to both `app_en.arb` and `app_vi.arb`. Keep the `{name}` placeholder metadata in both files.

```json
{
  "homeGreetingWithName": "Hi, {name}",
  "@homeGreetingWithName": {
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  },
  "homeGenericGreeting": "Hi there",
  "homePracticePrompt": "What can you practice now?",
  "homeHeroEyebrow": "Pronunciation",
  "homeHeroTitle": "Practice a sentence",
  "homeHeroPromise": "Record a sentence and get feedback",
  "homeHeroDescription": "Choose a sentence exercise, record it, and review pronunciation feedback.",
  "homeSentencePronunciationCta": "Start sentence practice",
  "homeSentencePronunciationSemantics": "Start sentence pronunciation practice",
  "homeDialogueTitle": "Dialogue practice",
  "homeDialogueDescription": "Practice speaking turns in dialogue scenarios.",
  "homeDialogueAction": "Open dialogues",
  "homeDialogueSemantics": "Open dialogue pronunciation practice",
  "homeHistoryTitle": "Pronunciation history",
  "homeHistoryDescription": "Review your previous pronunciation assessments.",
  "homeHistoryAction": "View pronunciation history",
  "homeHistorySemantics": "View pronunciation history"
}
```

```json
{
  "homeGreetingWithName": "Xin chào, {name}",
  "@homeGreetingWithName": {
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  },
  "homeGenericGreeting": "Xin chào",
  "homePracticePrompt": "Bạn muốn luyện gì bây giờ?",
  "homeHeroEyebrow": "Phát âm",
  "homeHeroTitle": "Luyện phát âm theo câu",
  "homeHeroPromise": "Ghi âm một câu và nhận phản hồi",
  "homeHeroDescription": "Chọn một bài luyện câu, ghi âm và xem phản hồi phát âm.",
  "homeSentencePronunciationCta": "Luyện một câu",
  "homeSentencePronunciationSemantics": "Bắt đầu luyện phát âm theo câu",
  "homeDialogueTitle": "Luyện hội thoại",
  "homeDialogueDescription": "Luyện các lượt nói trong tình huống hội thoại.",
  "homeDialogueAction": "Mở hội thoại",
  "homeDialogueSemantics": "Mở luyện phát âm theo hội thoại",
  "homeHistoryTitle": "Lịch sử phát âm",
  "homeHistoryDescription": "Xem lại các lượt đánh giá phát âm trước đây.",
  "homeHistoryAction": "Xem lịch sử phát âm",
  "homeHistorySemantics": "Xem lịch sử phát âm"
}
```

---

### Task 1: Truthful Localized Home Content And Actual Navigation

**Files:**
- Create: `test/features/home/presentation/home_page_test.dart`
- Modify: `test/app/router/app_router_test.dart`
- Modify: `lib/features/home/presentation/home_page.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Generated: `lib/l10n/generated/app_localizations.dart`
- Generated: `lib/l10n/generated/app_localizations_en.dart`
- Generated: `lib/l10n/generated/app_localizations_vi.dart`

**Interfaces:**
- Consumes: `SessionBloc`, `SessionState.authenticated`, `AuthenticatedUser.fullName`, `AuthenticatedUser.email`, `BuildContext.l10n`, `AppRoutes.pronunciationList`, `AppRoutes.pronunciationDialogues`, `AppRoutes.pronunciationHistory`, existing design tokens.
- Produces: localized Home strings, truthful vertical Home content, actual route callbacks for the three rendered Home controls, and keys `homeGreetingText`, `homePronunciationHero`, `homeSentencePronunciationCta`, `homeDialoguePracticeAction`, `homePronunciationHistoryAction`.

- [ ] **Step 1: Write compiling failing Home widget tests for behavioral RED**

Create `test/features/home/presentation/home_page_test.dart`. These tests intentionally use exact string literals rather than future Home localization getters so they compile against the current codebase and fail by assertion.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('HomePage', () {
    testWidgets('renders truthful practice-first English copy', (
      tester,
    ) async {
      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(
          id: 'u1',
          fullName: 'Mina Tran',
          email: 'mina@nexlingo.test',
        ),
      );

      expect(find.text('Hi, Mina Tran'), findsOneWidget);
      expect(find.text('What can you practice now?'), findsOneWidget);
      expect(find.text('Record a sentence and get feedback'), findsOneWidget);
      expect(find.text('Start sentence practice'), findsOneWidget);
      expect(find.text('Dialogue practice'), findsOneWidget);
      expect(find.text('View pronunciation history'), findsOneWidget);
    });

    testWidgets('uses fullName before email before generic greeting', (
      tester,
    ) async {
      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(
          id: 'u1',
          fullName: 'Mina Tran',
          email: 'mina@nexlingo.test',
        ),
      );
      expect(find.text('Hi, Mina Tran'), findsOneWidget);

      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(
          id: 'u2',
          fullName: '   ',
          email: 'learner@nexlingo.test',
        ),
      );
      expect(find.text('Hi, learner@nexlingo.test'), findsOneWidget);

      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(id: 'u3', fullName: '', email: ''),
      );
      expect(find.text('Hi there'), findsOneWidget);
    });

    testWidgets('removes Vietnamese legacy unsupported Home claims', (
      tester,
    ) async {
      await _pumpHome(tester, locale: const Locale('vi'));

      for (final legacyText in <String>[
        'Tá»« vá»±ng',
        'Ã”n nhanh 10 tá»« hÃ´m nay',
        'Má»¥c tiÃªu hÃ´m nay',
        '4/6',
        'HoÃ n thÃ nh thÃªm 2 lÆ°á»£t há»™i thoáº¡i Ä‘á»ƒ giá»¯ streak 7 ngÃ y.',
        '2 phÃºt/lÆ°á»£t',
        'AI Pronunciation Coach',
      ]) {
        expect(find.text(legacyText), findsNothing);
      }
      expect(find.byIcon(Icons.school_rounded), findsNothing);
      expect(find.text('Learning'), findsNothing);
    });
  });
}

Future<void> _pumpHome(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  AuthenticatedUser user = const AuthenticatedUser(
    id: 'u1',
    fullName: 'Mina Tran',
    email: 'mina@nexlingo.test',
  ),
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final repository = AuthenticationRepositoryImpl.demo(FakeTokenStorage());
  final sessionBloc = SessionBloc(
    restoreSession: RestoreSessionUseCase(repository),
    logout: LogoutUseCase(repository),
    onboardingRepository: FakeOnboardingRepository(),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  )..add(SessionAuthenticatedDetected(user));
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  await localeCubit.setLocale(locale);
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: textScaler),
        child: const HomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
}
```

- [ ] **Step 2: Add compiling failing router tests that tap actual rendered Home controls**

In `test/app/router/app_router_test.dart`, add tests near the existing shell/router tests. `router.go(AppRoutes.home)` is allowed only as setup; after setup, each assertion must come from tapping a rendered Home control.

```dart
testWidgets('Home sentence pronunciation CTA opens pronunciation exercises', (
  tester,
) async {
  await _registerPronunciationRouteFakes();
  addTearDown(_unregisterPronunciationRouteFakes);
  final dependencies = await _createDependencies();
  addTearDown(() => _closeDependencies(dependencies));
  dependencies.sessionBloc.add(
    const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
  );
  final router = createAppRouter(dependencies);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  router.go(AppRoutes.home);
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const Key('homeSentencePronunciationCta')));
  await tester.pumpAndSettle();

  expect(
    router.routeInformationProvider.value.uri.path,
    AppRoutes.pronunciationList,
  );
});

testWidgets('Home dialogue card opens dialogue practice', (tester) async {
  await _registerPronunciationRouteFakes();
  addTearDown(_unregisterPronunciationRouteFakes);
  final dependencies = await _createDependencies();
  addTearDown(() => _closeDependencies(dependencies));
  dependencies.sessionBloc.add(
    const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
  );
  final router = createAppRouter(dependencies);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  router.go(AppRoutes.home);
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const Key('homeDialoguePracticeAction')));
  await tester.pumpAndSettle();

  expect(
    router.routeInformationProvider.value.uri.path,
    AppRoutes.pronunciationDialogues,
  );
});

testWidgets('Home history utility opens pronunciation history', (tester) async {
  await _registerPronunciationRouteFakes();
  addTearDown(_unregisterPronunciationRouteFakes);
  final dependencies = await _createDependencies();
  addTearDown(() => _closeDependencies(dependencies));
  dependencies.sessionBloc.add(
    const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
  );
  final router = createAppRouter(dependencies);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  router.go(AppRoutes.home);
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const Key('homePronunciationHistoryAction')));
  await tester.pumpAndSettle();

  expect(
    router.routeInformationProvider.value.uri.path,
    AppRoutes.pronunciationHistory,
  );
});
```

Extend `_registerPronunciationRouteFakes` and `_unregisterPronunciationRouteFakes` in the same test file for history:

```dart
if (getIt.isRegistered<PronunciationHistoryBloc>()) {
  await getIt.unregister<PronunciationHistoryBloc>();
}
getIt.registerFactory<PronunciationHistoryBloc>(
  () => PronunciationHistoryBloc(
    repository: const _FakePronunciationAttemptRepository(),
  ),
);
```

Add imports required by the fake:

```dart
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart';
```

Add the fake repository:

```dart
final class _FakePronunciationAttemptRepository
    implements PronunciationAttemptRepository {
  const _FakePronunciationAttemptRepository();

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId) {
    return const Result<PronunciationAttemptDetail>.failure(
      AppFailure(
        code: AppErrorCode.notFound,
        message: 'Attempt not found.',
      ),
    );
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) async {
    return const Result<PronunciationAttemptPage>.success(
      PronunciationAttemptPage(
        items: <PronunciationAttemptSummary>[],
        page: 1,
        pageSize: 20,
        totalItems: 0,
        totalPages: 0,
      ),
    );
  }
}
```

- [ ] **Step 3: Run widget and router tests to verify real RED**

Run:

```bash
fvm flutter test test/features/home/presentation/home_page_test.dart
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home sentence pronunciation CTA opens pronunciation exercises"
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home dialogue card opens dialogue practice"
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home history utility opens pronunciation history"
```

Expected: FAIL with assertion/test failures. Acceptable RED examples are expected English copy not found, legacy Vietnamese strings found, Home control keys not found, or route remaining unchanged after a rendered-control tap. Compile errors are not acceptable RED for this task.

- [ ] **Step 4: Add ARB keys and regenerate localization**

Add the exact keys from the ARB section to `app_en.arb` and `app_vi.arb`, near the existing `homeTitle` keys.

Run:

```bash
fvm flutter gen-l10n
```

Inspect:

```bash
git diff -- lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart
```

Expected: generated localization getters/methods appear for the Home keys. No unrelated generated files change.

- [ ] **Step 5: Implement the minimal functional vertical Home layout**

Modify `lib/features/home/presentation/home_page.dart`:

- import `flutter_bloc`, `SessionBloc`, `SessionState`, `BuildContext.l10n`, and `AppLocalizations`;
- remove `_DailyProgressCard`, `_FeatureStrip`, Learning/vocabulary card content, hardcoded Home strings, and fake metric copy;
- keep private widgets in the same file;
- add a private greeting helper with this behavior:

```dart
String _homeGreeting(AppLocalizations l10n, SessionState state) {
  if (state is! SessionAuthenticated) {
    return l10n.homeGenericGreeting;
  }
  final fullName = state.user.fullName.trim();
  if (fullName.isNotEmpty) {
    return l10n.homeGreetingWithName(fullName);
  }
  final email = state.user.email.trim();
  if (email.isNotEmpty) {
    return l10n.homeGreetingWithName(email);
  }
  return l10n.homeGenericGreeting;
}
```

Use this Task 1 widget hierarchy:

```text
Scaffold
-> SafeArea(bottom: false)
-> ListView
   -> header greeting + prompt
   -> pronunciation hero
   -> dialogue action card
   -> history utility action
```

In Task 1, do not use `ResponsiveBuilder`, `ContentConstraints`, `ConstrainedBox`, `homeContentContainer`, or a tablet `maxWidth`. Those are driven by Task 2 tests.

Use the exact bottom padding compatibility behavior:

```dart
const bottomNavigationClearance = 104.0; // 76 bar + 20 overlap + 8 margin.
final bottom = MediaQuery.paddingOf(context).bottom;
final padding = EdgeInsets.fromLTRB(
  AppSpacing.screenPadding,
  AppSpacing.space4,
  AppSpacing.screenPadding,
  bottom + bottomNavigationClearance,
);
```

Wire the three route callbacks only after the failing router tests exist:

```dart
FilledButton.icon(
  key: const Key('homeSentencePronunciationCta'),
  onPressed: () => context.go(AppRoutes.pronunciationList),
  icon: const Icon(Icons.mic_rounded),
  label: Text(l10n.homeSentencePronunciationCta),
)
```

```dart
key: const Key('homeDialoguePracticeAction'),
onTap: () => context.go(AppRoutes.pronunciationDialogues),
```

```dart
key: const Key('homePronunciationHistoryAction'),
onTap: () => context.go(AppRoutes.pronunciationHistory),
```

Use `Theme.of(context)`, `theme.extension<AppColorScheme>()`, `AppColors`, `AppSpacing.space*`, `AppRadius.*`, Material `IconData`, `FilledButton.icon`, `Material`, `InkWell`, `Ink`, `Flexible`, and `Wrap` where needed. Do not create shared widgets.

- [ ] **Step 6: Run widget and router tests to verify GREEN**

Run:

```bash
fvm flutter test test/features/home/presentation/home_page_test.dart
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home sentence pronunciation CTA opens pronunciation exercises"
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home dialogue card opens dialogue practice"
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home history utility opens pronunciation history"
```

Expected: PASS.

- [ ] **Step 7: Format and commit Task 1**

Run:

```bash
fvm dart format lib/features/home/presentation/home_page.dart test/features/home/presentation/home_page_test.dart test/app/router/app_router_test.dart
fvm flutter test test/features/home/presentation/home_page_test.dart
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home sentence pronunciation CTA opens pronunciation exercises"
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home dialogue card opens dialogue practice"
fvm flutter test test/app/router/app_router_test.dart --plain-name "Home history utility opens pronunciation history"
git diff --check
git status --short
```

Expected changed files for this task:

```text
lib/features/home/presentation/home_page.dart
lib/l10n/arb/app_en.arb
lib/l10n/arb/app_vi.arb
lib/l10n/generated/app_localizations.dart
lib/l10n/generated/app_localizations_en.dart
lib/l10n/generated/app_localizations_vi.dart
test/features/home/presentation/home_page_test.dart
test/app/router/app_router_test.dart
```

Commit:

```bash
git add lib/features/home/presentation/home_page.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/home/presentation/home_page_test.dart test/app/router/app_router_test.dart
git commit -m "feat: build truthful home practice hub"
```

---

### Task 2: Responsive Layout And Accessibility

**Files:**
- Modify: `test/features/home/presentation/home_page_test.dart`
- Modify: `lib/features/home/presentation/home_page.dart`

**Interfaces:**
- Consumes: Home widget keys and localized labels from Task 1.
- Produces: centered/constrained single-column tablet layout, narrow-phone and large-text resilience, action semantics, and deterministic natural order.

- [ ] **Step 1: Add failing responsive, semantics, and order tests**

Append these tests to `test/features/home/presentation/home_page_test.dart`. Add the `AppLocalizations` import if it is not already present.

```dart
import 'package:nexlingo/l10n/generated/app_localizations.dart';
```

```dart
testWidgets('does not emit Flutter errors on narrow phone', (tester) async {
  final errors = <FlutterErrorDetails>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = previousOnError);

  await _pumpHome(tester, size: const Size(320, 568));

  expect(find.byKey(const Key('homeSentencePronunciationCta')), findsOneWidget);
  expect(errors, isEmpty);
});

testWidgets('remains usable with large text scale', (tester) async {
  final errors = <FlutterErrorDetails>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = previousOnError);

  await _pumpHome(
    tester,
    size: const Size(390, 844),
    textScaler: const TextScaler.linear(1.6),
  );

  expect(find.byKey(const Key('homeSentencePronunciationCta')), findsOneWidget);
  expect(find.byKey(const Key('homeDialoguePracticeAction')), findsOneWidget);
  expect(find.byKey(const Key('homePronunciationHistoryAction')), findsOneWidget);
  expect(errors, isEmpty);
});

testWidgets('uses centered constrained single column on tablet width', (
  tester,
) async {
  await _pumpHome(tester, size: const Size(1024, 768));

  final contentFinder = find.byKey(const Key('homeContentContainer'));
  expect(contentFinder, findsOneWidget);
  final contentSize = tester.getSize(contentFinder);
  final left = tester.getTopLeft(contentFinder).dx;
  final right = 1024 - tester.getTopRight(contentFinder).dx;

  expect(contentSize.width, lessThanOrEqualTo(560));
  expect((left - right).abs(), lessThanOrEqualTo(1));
});

testWidgets('exposes clear semantics for Home actions', (tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await _pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomePage)));

    expect(
      find.bySemanticsLabel(l10n.homeSentencePronunciationSemantics),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(l10n.homeDialogueSemantics), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.homeHistorySemantics), findsOneWidget);
  } finally {
    semantics.dispose();
  }
});

testWidgets('keeps Home action order header then sentence then dialogue then history', (
  tester,
) async {
  await _pumpHome(tester);

  final orderedKeys = <Key>[
    const Key('homeGreetingText'),
    const Key('homeSentencePronunciationCta'),
    const Key('homeDialoguePracticeAction'),
    const Key('homePronunciationHistoryAction'),
  ];

  for (var index = 1; index < orderedKeys.length; index++) {
    final previousY = tester.getTopLeft(find.byKey(orderedKeys[index - 1])).dy;
    final currentY = tester.getTopLeft(find.byKey(orderedKeys[index])).dy;
    expect(currentY, greaterThan(previousY));
  }
});
```

- [ ] **Step 2: Run responsive and accessibility tests to verify real RED**

Run:

```bash
fvm flutter test test/features/home/presentation/home_page_test.dart --plain-name "does not emit Flutter errors on narrow phone"
fvm flutter test test/features/home/presentation/home_page_test.dart --plain-name "remains usable with large text scale"
fvm flutter test test/features/home/presentation/home_page_test.dart --plain-name "uses centered constrained single column on tablet width"
fvm flutter test test/features/home/presentation/home_page_test.dart --plain-name "exposes clear semantics for Home actions"
fvm flutter test test/features/home/presentation/home_page_test.dart --plain-name "keeps Home action order header then sentence then dialogue then history"
```

Expected: FAIL with assertion/test failures such as missing `homeContentContainer`, missing explicit semantic labels, layout overflow, or unexpected Flutter errors. Compile errors are not acceptable RED. Task 1 must not already have implemented `ResponsiveBuilder`, `ContentConstraints`, `ConstrainedBox`, `homeContentContainer`, or a tablet `maxWidth`.

- [ ] **Step 3: Implement minimal responsive and accessibility hardening**

In `home_page.dart`:

- Wrap content with `ResponsiveBuilder`.
- Use `ContentConstraints.pagePadding(info.width)` for page padding.
- Use `Align(alignment: Alignment.topCenter)`.
- Add `ConstrainedBox(key: const Key('homeContentContainer'), constraints: const BoxConstraints(maxWidth: 560))`.
- Keep phone and tablet order the same:

```text
header
-> pronunciation hero
-> dialogue action
-> history utility action
```

- Keep the primary CTA label, dialogue title, and history action label wrapping or adapting. Do not set `overflow: TextOverflow.ellipsis` on those labels.
- Use `Flexible`, `Expanded`, and `Wrap` for icon/text/button rows where long localized text can wrap.
- Preserve bottom padding as `MediaQuery.paddingOf(context).bottom + 104`.
- Add `Semantics` labels to the three tappable Home actions:

```dart
Semantics(
  button: true,
  label: l10n.homeSentencePronunciationSemantics,
  child: FilledButton.icon(
    key: const Key('homeSentencePronunciationCta'),
    onPressed: () => context.go(AppRoutes.pronunciationList),
    icon: const Icon(Icons.mic_rounded),
    label: Text(l10n.homeSentencePronunciationCta),
  ),
)
```

For the dialogue `InkWell`, wrap the tappable widget in `Semantics(button: true, label: l10n.homeDialogueSemantics, child: dialogueInkWell)`, where `dialogueInkWell` is the existing dialogue tappable widget from Task 1. For the history `InkWell`, wrap the tappable widget in `Semantics(button: true, label: l10n.homeHistorySemantics, child: historyInkWell)`, where `historyInkWell` is the existing history tappable widget from Task 1. Keep the visual text inside each child. Do not add `FocusTraversalOrder` or `OrdinalSortKey` unless the natural vertical widget structure fails to provide deterministic order under test.

- [ ] **Step 4: Run responsive and accessibility tests to verify GREEN**

Run:

```bash
fvm flutter test test/features/home/presentation/home_page_test.dart
```

Expected: PASS.

- [ ] **Step 5: Confirm shell navigation behavior remains unchanged**

Run:

```bash
fvm flutter test test/app/router/app_router_test.dart --plain-name "mobile AppShell uses a center circular practice tab without selected pill"
fvm flutter test test/app/router/app_router_test.dart --plain-name "mobile AppShell exposes navigation traversal order by shell index"
```

Expected: PASS. Do not modify shell code or expose a shared bottom-navigation clearance API in this slice.

- [ ] **Step 6: Format and commit Task 2**

Run:

```bash
fvm dart format lib/features/home/presentation/home_page.dart test/features/home/presentation/home_page_test.dart
fvm flutter test test/features/home/presentation/home_page_test.dart
fvm flutter test test/app/router/app_router_test.dart
git diff --check
git status --short
```

Expected changed files for this task:

```text
lib/features/home/presentation/home_page.dart
test/features/home/presentation/home_page_test.dart
```

Commit:

```bash
git add lib/features/home/presentation/home_page.dart test/features/home/presentation/home_page_test.dart
git commit -m "feat: harden home hub layout and semantics"
```

---

### Task 3: Rendered UI Review And Final Verification

**Files:**
- Modify only if verification reveals an issue in an already approved file:
  - `lib/features/home/presentation/home_page.dart`
  - `lib/l10n/arb/app_en.arb`
  - `lib/l10n/arb/app_vi.arb`
  - `lib/l10n/generated/app_localizations.dart`
  - `lib/l10n/generated/app_localizations_en.dart`
  - `lib/l10n/generated/app_localizations_vi.dart`
  - `test/features/home/presentation/home_page_test.dart`
  - `test/app/router/app_router_test.dart`

**Interfaces:**
- Consumes: completed Home UI, tests, localization output, and route behavior.
- Produces: final verified branch ready for review.

- [ ] **Step 1: Run generated localization freshness**

Run:

```bash
fvm flutter gen-l10n
git diff --exit-code -- lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart
```

Expected: PASS. If generated files change, inspect the diff, keep only generated localization files caused by Home ARB keys, and rerun.

- [ ] **Step 2: Run formatter**

Run:

```bash
fvm dart format --output=none --set-exit-if-changed lib test android ios linux macos web windows
```

Expected: PASS. If it fails on files changed in this increment, run `fvm dart format` on those files, inspect the diff, rerun the formatter check, and commit the formatting fix.

- [ ] **Step 3: Run analyzer**

Run:

```bash
fvm flutter analyze
```

Expected: PASS.

- [ ] **Step 4: Run focused tests**

Run:

```bash
fvm flutter test test/features/home/presentation/home_page_test.dart
fvm flutter test test/app/router/app_router_test.dart
```

Expected: PASS.

- [ ] **Step 5: Run the full Flutter test suite**

Run:

```bash
fvm flutter test
```

Expected: PASS.

- [ ] **Step 6: Run Android profile build where the machine has sufficient disk**

Run:

```bash
fvm flutter build apk --profile --flavor development -t lib/main_development.dart
```

Expected: PASS. If disk exhaustion or unavailable Android tooling makes this unreliable, record the exact constraint and do not claim the build passed.

- [ ] **Step 7: Perform rendered UI review**

Use a real rendered target if available:

```bash
fvm flutter run --flavor development -t lib/main_development.dart
```

Inspect Home after authenticated entry or temporary login flow at:

- normal phone around `390 x 844`;
- narrow phone around `320 x 568`;
- large text around `1.6x`;
- tablet width around `1024 x 768`.

Confirm:

- greeting/header is outside the hero;
- sentence pronunciation is the single primary CTA;
- dialogue is the prominent secondary action;
- history is a smaller utility action;
- no Learning promotion or unsupported metrics appear;
- long localized text wraps without blocking controls;
- bottom content is clear of the floating bottom navigation using `bottom + 104`;
- tablet layout is centered and constrained in one column.

If rendered UI is unavailable, record the limitation and cite the strongest fallback evidence from Home widget tests, router tests, formatter, analyzer, and full tests. Do not claim visual correctness without rendered evidence.

- [ ] **Step 8: Whole-branch review against the spec**

Review the final diff:

```bash
git diff --stat origin/main..HEAD
git diff --name-only origin/main..HEAD
```

Confirm the branch does not include:

- Learning/Profile/Settings redesign;
- auth/session model changes;
- Home repository/BLoC/Cubit/use case;
- backend/API changes;
- pronunciation business-logic changes;
- packages or tooling changes;
- unsupported XP, streak, vocabulary, course-progress, level, daily-goal, achievement, recommendation, or fake history preview behavior;
- SSE, attempt-event API, response metadata, or local configuration changes.

- [ ] **Step 9: Final clean status**

Run:

```bash
git status --short
```

Expected: no output after all task commits.

## Implementation Risks

- `app_vi.arb` currently displays mixed escaped Unicode and mojibake in PowerShell output. Edit through the existing file encoding and verify generated Vietnamese strings render through tests.
- Home route tests for pronunciation destinations require get_it fakes. Exercise and dialogue fakes already exist in `app_router_test.dart`; history needs a fake `PronunciationHistoryBloc` or attempt repository registration.
- The local `maxWidth: 560` cap is a Home-private layout value used to satisfy the approved centered/constrained single-column tablet design. It is not a new shared token or breakpoint.
- Home duplicates current shell clearance geometry with a local `104` logical-pixel compatibility constant. Do not modify the shell or expose a shared navigation API in this slice.
- Generated localization files are expected because this app checks them in. No Freezed, Retrofit, Injectable, dependency, or workflow generation should change for this increment.

## Plan Self-Review Checklist

- Spec coverage: Tasks 1-3 cover truthful content, greeting fallback, localized ARB copy, single primary pronunciation CTA, dialogue secondary action, history utility action, no Learning promotion, no fake metrics, no Home async data, existing routes, responsive behavior, accessibility semantics, rendered review, and final verification.
- Test coverage: Home widget tests cover exact localized copy, greeting fallback, Vietnamese legacy unsupported-claim removal, absence of a Learning action/icon, narrow phone, large text, tablet constraint, action semantics, and natural action order. Router tests cover actual taps for sentence pronunciation, dialogue, and history actions.
- TDD ordering: Task 1 writes compiling behavioral and navigation tests before ARB or Home implementation. Task 2 writes responsive/accessibility tests before `ResponsiveBuilder`, `ContentConstraints`, `ConstrainedBox`, `homeContentContainer`, semantics labels, or tablet `maxWidth` are introduced.
- Scope: Expected production changes are limited to `home_page.dart` and localization files. Expected test changes are limited to the new Home widget test and router tests.
- Product boundary: The plan does not introduce new business capabilities, backend contracts, progress data, history preview data, Learning flow changes, auth/session model changes, pronunciation behavior changes, unsupported marketing claims, packages, tooling, or shell changes.
- File assumptions: The plan uses existing `AuthenticatedUser.fullName`, `AuthenticatedUser.email`, `SessionBloc`, `AppRoutes`, `l10n.yaml`, `ResponsiveBuilder`, `ContentConstraints.pagePadding`, `AppSpacing`, `AppRadius`, and existing router test helpers verified in the current repository.
