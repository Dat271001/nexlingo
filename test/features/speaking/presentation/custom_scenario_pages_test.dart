import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/features/speaking/domain/entities/custom_scenario.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/custom_scenario_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_home_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/pages/custom_scenario_pages.dart';
import 'package:nexlingo/features/speaking/presentation/pages/scenario_editor_page.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_discovery.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import '../../../helpers/flutter_sdk_fonts.dart';
import '../custom_scenario_fakes.dart';
import '../speaking_fakes.dart';

const _captureEnabled = bool.fromEnvironment('SPEAKING_CAPTURE');
const _offline = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'Private details',
);

class _Profile extends Fake implements AdaptiveLearningRepository {
  int reads = 0;
  String? level = 'B1';
  @override
  Future<Result<LearnerProfile>> getLearnerProfile() async {
    reads++;
    return Result.success(
      LearnerProfile(
        cefr: level,
        cefrSource: LearnerEvidenceSource.placement,
        skills: const [],
      ),
    );
  }
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (!_captureEnabled) return;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/speaking-v2-captures/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<GoRouter> _open(
  WidgetTester tester,
  CustomScenarioFakeRepository repo,
  String path, {
  double width = 390,
  double scale = 1,
  String locale = 'vi',
  bool dark = false,
  GlobalKey? capture,
  AdaptiveLearningRepository? profile,
  SpeakingSessionState session = const SpeakingSessionState(),
  ValueChanged<int>? onResume,
  Future<void> Function()? onRefreshActive,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final speaking = SpeakingFakeRepository();
  final home = SpeakingHomeCubit(speaking);
  final owned = CustomScenarioCubit(repo);
  addTearDown(() async {
    await home.close();
    await owned.close();
    await speaking.dispose();
  });
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('Caller')),
      ),
      GoRoute(
        path: AppRoutes.speakingScenarioCreate,
        builder: (_, _) =>
            ScenarioEditorPage(repository: repo, profileRepository: profile),
      ),
      GoRoute(
        path: AppRoutes.speakingScenarios,
        builder: (context, _) => Scaffold(
          body: SpeakingDiscovery(
            home: home,
            owned: owned,
            initialMine: true,
            session: session,
            onCreate: () => context.push(AppRoutes.speakingScenarioCreate),
            onDetail: (id) => context.push(AppRoutes.speakingScenario(id)),
            onResume: onResume ?? (_) {},
            onRefreshActive: onRefreshActive,
            onReport: (_) {},
            onScenario: (_) {},
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.premium,
        builder: (_, _) => const Scaffold(body: Text('Premium destination')),
      ),
      GoRoute(
        path: '${AppRoutes.speakingScenarios}/:id/edit',
        builder: (_, s) => ScenarioEditorPage(
          repository: repo,
          id: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '${AppRoutes.speakingScenarios}/:id',
        builder: (_, s) => CustomScenarioDetailPage(
          repository: repo,
          id: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.speaking,
        builder: (_, s) => Scaffold(
          body: Text(
            'Practice ${s.uri.queryParameters['scenarioId']} ${s.uri.queryParameters['custom']}',
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  var theme = dark ? AppTheme.dark() : AppTheme.light();
  if (_captureEnabled) {
    final label = WidgetStatePropertyAll(
      theme.textTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
    );
    theme = theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
          fontFamily: 'Roboto',
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style?.copyWith(textStyle: label),
      ),
      textButtonTheme: TextButtonThemeData(
        style: theme.textButtonTheme.style?.copyWith(textStyle: label),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: theme.outlinedButtonTheme.style?.copyWith(textStyle: label),
      ),
      listTileTheme: theme.listTileTheme.copyWith(
        titleTextStyle: theme.listTileTheme.titleTextStyle?.copyWith(
          fontFamily: 'Roboto',
        ),
        subtitleTextStyle: theme.listTileTheme.subtitleTextStyle?.copyWith(
          fontFamily: 'Roboto',
        ),
      ),
      chipTheme: theme.chipTheme.copyWith(
        labelStyle: theme.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto'),
        secondaryLabelStyle: theme.chipTheme.secondaryLabelStyle?.copyWith(
          fontFamily: 'Roboto',
        ),
      ),
    );
  }
  await tester.pumpWidget(
    RepaintBoundary(
      key: capture,
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: _captureEnabled
            ? theme.copyWith(
                textTheme: theme.textTheme.apply(fontFamily: 'Roboto'),
                primaryTextTheme: theme.primaryTextTheme.apply(
                  fontFamily: 'Roboto',
                ),
              )
            : theme,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: AppNotificationHost(child: child!),
        ),
      ),
    ),
  );
  unawaited(router.push(path));
  await tester.pumpAndSettle();
  return router;
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: scrollable,
      maxScrolls: 40,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _enter(WidgetTester tester, String field, String value) async {
  final finder = find.byKey(Key('scenarioField-$field'));
  await _reveal(tester, finder);
  await tester.enterText(finder, value);
  await tester.pump();
}

void main() {
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'fresh saved metadata renders without GET and refresh updates it',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CustomScenarioDetailPage(
            repository: repo,
            id: customScenario.id,
            initialScenario: customScenario,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(scenarioDraft.title), findsOneWidget);
      expect(repo.detailRequests, isEmpty);
      repo.detailResult = const Result.success(
        CustomScenario(
          id: 131,
          draft: ScenarioDraft(
            title: 'Updated by the server',
            goals: ['New goal'],
          ),
        ),
      );
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(repo.detailRequests, [131]);
      expect(find.text('Updated by the server'), findsOneWidget);
      expect(find.text(scenarioDraft.title), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
  setUpAll(() async {
    if (!_captureEnabled) return;
    final configFile = File('.dart_tool/package_config.json');
    final config =
        jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    final fonts = flutterMaterialFontsUri(
      configFile.absolute.uri,
      packages.firstWhere((p) => p['name'] == 'flutter')['rootUri'] as String,
    );
    final roboto = FontLoader('Roboto');
    for (final name in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      roboto.addFont(
        File.fromUri(
          fonts.resolve(name),
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          File.fromUri(
            fonts.resolve('MaterialIcons-Regular.otf'),
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });

  testWidgets(
    'manual create validates, blocks double save, retains draft on failure',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      await _open(tester, repo, AppRoutes.speakingScenarioCreate);
      await _tap(tester, 'scenarioSave');
      expect(repo.saves, isEmpty);
      await _enter(tester, 'title', scenarioDraft.title);
      await _enter(tester, 'situation', scenarioDraft.situation);
      await _enter(tester, 'aiRole', scenarioDraft.aiRole);
      await _enter(tester, 'goals.0', scenarioDraft.goals.first);
      repo.savePending = Completer();
      await _tap(tester, 'scenarioSave');
      expect(repo.saves, hasLength(1));
      expect(
        find.descendant(
          of: find.byKey(const Key('scenarioSave')),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('scenarioSave')));
      expect(repo.saves, hasLength(1));
      repo.savePending!.complete(const Result.failure(_offline));
      await tester.pumpAndSettle();
      expect(
        AppNotification.listenable.value?.message,
        isNot('Private details'),
      );
      await _reveal(tester, find.byKey(const Key('scenarioField-title')));
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('scenarioField-title')))
            .controller!
            .text,
        scenarioDraft.title,
      );
      repo.savePending = null;
      await _tap(tester, 'scenarioSave');
      await tester.pumpAndSettle();
      expect(repo.saves, hasLength(2));
      expect(find.text('Caller'), findsOneWidget);
      expect(tester.takeException(), isNull);
      AppNotification.removeCurrent();
    },
  );

  testWidgets('suggest fills editable form without preview or autosave', (
    tester,
  ) async {
    final repo = CustomScenarioFakeRepository()..suggestPending = Completer();
    await _open(tester, repo, AppRoutes.speakingScenarioCreate);
    await _enter(tester, 'description', 'Dinner with a patient waiter');
    await _tap(tester, 'scenarioSuggest');
    expect(repo.suggestions, hasLength(1));
    expect(repo.saves, isEmpty);
    await tester.tap(find.byKey(const Key('scenarioSuggest')));
    repo.suggestPending!.complete(repo.suggestionResult);
    await tester.pumpAndSettle();
    expect(repo.saves, isEmpty);
    expect(find.byKey(const Key('scenarioApply')), findsNothing);
    expect(find.byKey(const Key('scenarioEditSuggestion')), findsNothing);
    expect(repo.usageReads, 0);
    await _reveal(tester, find.byKey(const Key('scenarioField-title')));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('scenarioField-title')))
          .controller!
          .text,
      scenarioDraft.title,
    );
    await _tap(tester, 'scenarioSave');
    await tester.pumpAndSettle();
    expect(repo.saves.single.$1, isNull);
    expect(repo.saves.single.$2, scenarioDraft);
    expect(find.text('Caller'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'edit persists full payload with original ID and delete requires confirmation',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      final router = await _open(
        tester,
        repo,
        AppRoutes.speakingScenarioEdit(131),
      );
      await _enter(tester, 'title', 'A different dinner');
      await _tap(tester, 'scenarioSave');
      await tester.pumpAndSettle();
      expect(repo.saves.single.$1, 131);
      expect(repo.saves.single.$2.hints, scenarioDraft.hints);
      unawaited(router.push(AppRoutes.speakingScenario(131)));
      await tester.pumpAndSettle();
      await _tap(tester, 'scenarioDelete');
      await tester.pumpAndSettle();
      expect(repo.deletions, isEmpty);
      await _tap(tester, 'scenarioCancelDelete');
      await tester.pumpAndSettle();
      expect(repo.deletions, isEmpty);
      await _tap(tester, 'scenarioDelete');
      await tester.pumpAndSettle();
      await _tap(tester, 'scenarioConfirmDelete');
      await tester.pumpAndSettle();
      expect(repo.deletions, [131]);
      expect(find.text('Caller'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'My scenarios opens detail and uses existing practice destination',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      await _open(tester, repo, AppRoutes.speakingScenarios);
      await _tap(tester, 'customScenario-131');
      await tester.pumpAndSettle();
      await _tap(tester, 'customScenarioPractice');
      await tester.pumpAndSettle();
      expect(find.text('Practice 131 true'), findsOneWidget);
      expect(repo.saves, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final code in [6001, 8117]) {
    testWidgets(
      'quota $code offers upgrade and preserves draft without usage reads',
      (tester) async {
        final repo = CustomScenarioFakeRepository();
        final failure = AppFailure(
          code: AppErrorCode.unknown,
          message: 'Quota',
          cause: SpeakingError(code: code),
        );
        repo.suggestionResult = Result.failure(failure);
        repo.saveResult = Result.failure(failure);
        final router = await _open(
          tester,
          repo,
          AppRoutes.speakingScenarioCreate,
        );
        await _enter(tester, 'title', scenarioDraft.title);
        await _enter(tester, 'situation', scenarioDraft.situation);
        await _enter(tester, 'aiRole', scenarioDraft.aiRole);
        await _enter(tester, 'goals.0', scenarioDraft.goals.first);
        await _enter(tester, 'description', 'Dinner');
        await _tap(tester, code == 6001 ? 'scenarioSuggest' : 'scenarioSave');
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('scenarioQuotaDialog')), findsOneWidget);
        expect(repo.usageReads, 0);
        await _tap(tester, 'scenarioLater');
        await tester.pumpAndSettle();
        await _reveal(tester, find.byKey(const Key('scenarioField-title')));
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('scenarioField-title')))
              .controller!
              .text,
          scenarioDraft.title,
        );
        await _tap(tester, code == 6001 ? 'scenarioSuggest' : 'scenarioSave');
        await tester.pumpAndSettle();
        await _tap(tester, 'scenarioUpgrade');
        await tester.pumpAndSettle();
        expect(find.text('Premium destination'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(repo.usageReads, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'unsaved exit requires discard and rejected AI preserves the form',
    (tester) async {
      final repo = CustomScenarioFakeRepository()
        ..suggestionResult = const Result.success(
          ScenarioSuggestion(
            rejected: true,
            rejectReason: 'Please choose a learning situation.',
          ),
        );
      await _open(tester, repo, AppRoutes.speakingScenarioCreate);
      await _enter(tester, 'title', 'My draft');
      await _enter(tester, 'description', 'A learning idea');
      await _tap(tester, 'scenarioSuggest');
      await tester.pumpAndSettle();
      expect(find.text('Please choose a learning situation.'), findsOneWidget);
      expect(repo.saves, isEmpty);
      expect(find.byKey(const Key('scenarioApply')), findsNothing);
      AppNotification.removeCurrent();
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(ScenarioEditorPage)),
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(l.scenarioDiscardTitle), findsOneWidget);
      await tester.tap(find.text(l.scenarioKeepEditing));
      await tester.pumpAndSettle();
      await _reveal(tester, find.byKey(const Key('scenarioField-title')));
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('scenarioField-title')))
            .controller!
            .text,
        'My draft',
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.scenarioDiscard));
      await tester.pumpAndSettle();
      expect(find.text('Caller'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('goal and hint controls enforce counts and support removal', (
    tester,
  ) async {
    final repo = CustomScenarioFakeRepository();
    await _open(tester, repo, AppRoutes.speakingScenarioEdit(131));
    await _tap(tester, 'scenarioAdd-goals');
    await _tap(tester, 'scenarioAdd-goals');
    expect(find.byKey(const Key('scenarioAdd-goals')), findsNothing);
    for (var i = 1; i < 5; i++) {
      await _tap(tester, 'scenarioAdd-hints');
    }
    expect(find.byKey(const Key('scenarioAdd-hints')), findsNothing);
    final remove = find.byIcon(Icons.remove_circle_outline).last;
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await _reveal(tester, find.byKey(const Key('scenarioAdd-hints')));
    expect(find.byKey(const Key('scenarioAdd-hints')), findsOneWidget);
    expect(repo.saves, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all text fields cap input with warning and have no counters', (
    tester,
  ) async {
    final repo = CustomScenarioFakeRepository();
    await _open(tester, repo, AppRoutes.speakingScenarioCreate);
    for (final (field, limit) in [
      ('description', 300),
      ('title', 100),
      ('situation', 500),
      ('aiRole', 80),
      ('goals.0', 150),
    ]) {
      await _enter(tester, field, 'a' * (limit + 1));
      final input = tester.widget<TextField>(
        find.byKey(Key('scenarioField-$field')),
      );
      expect(input.controller!.text.length, limit);
      expect(input.maxLength, isNull);
      expect(input.decoration!.errorText, isNull);
      expect(
        AppNotification.listenable.value?.type,
        AppNotificationType.warning,
      );
      AppNotification.removeCurrent();
    }
    await _tap(tester, 'scenarioAdvanced');
    await _enter(tester, 'aiBehavior', 'b' * 301);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('scenarioField-aiBehavior')))
          .controller!
          .text
          .length,
      300,
    );
    await _tap(tester, 'scenarioAdd-hints');
    await _enter(tester, 'hints.0', 'c' * 121);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('scenarioField-hints.0')))
          .controller!
          .text
          .length,
      120,
    );
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.byType(Divider), findsNothing);
    expect(repo.usageReads, 0);
    AppNotification.removeCurrent();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'level menu matches anchor width, does not cover it, profile resolves actual level once',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      final profile = _Profile();
      await _open(
        tester,
        repo,
        AppRoutes.speakingScenarioCreate,
        profile: profile,
      );
      await _tap(tester, 'scenarioAdvanced');
      await _tap(tester, 'scenarioLevelPicker');
      await tester.pumpAndSettle();
      final anchor = tester.getRect(
        find.byKey(const Key('scenarioLevelPicker')),
      );
      final menu = tester.getRect(find.byKey(const Key('scenarioLevelMenu')));
      expect(menu.width, closeTo(anchor.width, .1));
      expect(menu.overlaps(anchor), false);
      await _tap(tester, 'scenarioLevel-profile');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('scenarioLevelPicker')),
          matching: find.text('B1'),
        ),
        findsOneWidget,
      );
      expect(profile.reads, 1);
      await _tap(tester, 'scenarioLevelPicker');
      await tester.pumpAndSettle();
      await _tap(tester, 'scenarioLevel-profile');
      await tester.pumpAndSettle();
      expect(profile.reads, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'owned CEFR filter includes later pages and omits failed evaluations',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      for (var page = 0; page < 2; page++) {
        repo.pages[page] = Result.success(
          CustomScenarioPage(
            items: [
              page == 0
                  ? customScenario
                  : const CustomScenario(
                      id: 132,
                      draft: ScenarioDraft(
                        title: 'Airport',
                        situation: 'Travel',
                        aiRole: 'Agent',
                        goals: ['Depart'],
                        cefrLevel: 'A1',
                      ),
                    ),
            ],
            currentPage: page,
            pageSize: 1,
            totalPages: 2,
            totalElements: 2,
          ),
        );
      }
      await _open(
        tester,
        repo,
        AppRoutes.speakingScenarios,
        session: const SpeakingSessionState(
          activeSessions: [
            SpeakingSession(
              id: 43,
              scenarioId: 131,
              studentTurnLimit: 10,
              status: SpeakingSessionStatus.evaluationFailed,
              turns: [],
            ),
          ],
        ),
      );
      expect(repo.requests, [0, 1]);
      expect(find.byKey(const Key('speakingOpenReport-43')), findsNothing);
      await _tap(tester, 'speakingFilterLevel');
      await _tap(tester, 'speakingCefr-A1');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('customScenario-132')), findsOneWidget);
      expect(find.byKey(const Key('customScenario-131')), findsNothing);
      expect(repo.requests, [0, 1]);
    },
  );

  testWidgets(
    'owned tabs retain loaded list and filter ongoing without quota calls',
    (tester) async {
      final repo = CustomScenarioFakeRepository();
      final resumes = <int>[];
      await _open(
        tester,
        repo,
        AppRoutes.speakingScenarios,
        session: const SpeakingSessionState(
          activeSessions: [
            SpeakingSession(
              id: 42,
              scenarioId: 131,
              status: SpeakingSessionStatus.ongoing,
              turns: [],
              studentTurnLimit: 10,
            ),
          ],
        ),
        onResume: resumes.add,
      );
      expect(repo.requests, [0]);
      await _tap(tester, 'speakingFilterStatus');
      await _tap(tester, 'speakingFilterOngoing');
      await tester.pumpAndSettle();
      await _tap(tester, 'speakingResume');
      await tester.pumpAndSettle();
      expect(resumes, isEmpty);
      expect(find.byKey(const Key('speakingScenarioDetail')), findsOneWidget);
      await _tap(tester, 'speakingDetailStart');
      await tester.pumpAndSettle();
      expect(resumes, [42]);
      await _tap(tester, 'speakingTabSystem');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingResume')), findsNothing);
      await _tap(tester, 'speakingTabMine');
      await _tap(tester, 'speakingFilterStatus');
      await _tap(tester, 'speakingFilterAll');
      await tester.pumpAndSettle();
      expect(repo.requests, [0]);
      expect(repo.usageReads, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ongoing filter and pull refresh reload backend active sessions',
    (tester) async {
      var activeReads = 0;
      await _open(
        tester,
        CustomScenarioFakeRepository(),
        AppRoutes.speakingScenarios,
        session: const SpeakingSessionState(
          activeLoaded: true,
          activeSessions: [
            SpeakingSession(
              id: 42,
              scenarioId: 131,
              studentTurnLimit: 10,
              status: SpeakingSessionStatus.evaluating,
              turns: [],
            ),
          ],
        ),
        onRefreshActive: () async {
          activeReads++;
        },
      );
      await _tap(tester, 'speakingFilterStatus');
      await _tap(tester, 'speakingFilterOngoing');
      await tester.pumpAndSettle();
      expect(activeReads, 1);
      expect(find.byKey(const Key('speakingResume')), findsNothing);
      expect(find.byKey(const Key('speakingOpenReport-42')), findsNothing);
      final l = AppLocalizations.of(
        tester.element(find.byType(SpeakingDiscovery)),
      );
      expect(find.text(l.scenarioNoOngoing), findsOneWidget);
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(activeReads, 2);
    },
  );

  testWidgets(
    'multiple ongoing sessions have distinct explicit resume actions',
    (tester) async {
      final resumes = <int>[];
      await _open(
        tester,
        CustomScenarioFakeRepository(),
        AppRoutes.speakingScenarios,
        session: const SpeakingSessionState(
          activeLoaded: true,
          activeSessions: [
            SpeakingSession(
              id: 42,
              scenarioId: 131,
              studentTurnLimit: 10,
              status: SpeakingSessionStatus.ongoing,
              turns: [],
              startedAt: '2026-11-24T09:00:00',
            ),
            SpeakingSession(
              id: 43,
              scenarioId: 131,
              studentTurnLimit: 10,
              status: SpeakingSessionStatus.ongoing,
              turns: [],
              startedAt: '2026-11-24T08:00:00',
            ),
          ],
        ),
        onResume: resumes.add,
      );
      await _tap(tester, 'speakingFilterStatus');
      await _tap(tester, 'speakingFilterOngoing');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingResume-42')), findsOneWidget);
      expect(find.byKey(const Key('speakingResume-43')), findsOneWidget);
      expect(resumes, isEmpty);
      await _tap(tester, 'speakingResume-43');
      await tester.pumpAndSettle();
      await _tap(tester, 'speakingDetailStart');
      await tester.pumpAndSettle();
      expect(resumes, [43]);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (720.0, 1.6, 'en', true),
  ]) {
    testWidgets('custom scenario journey fits $width/$scale/$locale/$dark', (
      tester,
    ) async {
      final repo = CustomScenarioFakeRepository();
      final key = GlobalKey();
      final router = await _open(
        tester,
        repo,
        AppRoutes.speakingScenarios,
        width: width,
        scale: scale,
        locale: locale,
        dark: dark,
        capture: key,
      );
      await _capture(tester, key, '$width-$scale-$locale-list');
      await _tap(tester, 'customScenario-131');
      await tester.pumpAndSettle();
      await _capture(tester, key, '$width-$scale-$locale-detail');
      final action = find.byKey(const Key('customScenarioPractice'));
      final actionRect = tester.getRect(action);
      expect(action.hitTestable(), findsOneWidget);
      final detail = find.byKey(const Key('customScenarioDetail'));
      expect(tester.getRect(detail).bottom, lessThan(actionRect.top));
      expect(actionRect.bottom, lessThanOrEqualTo(844));
      await tester.drag(detail, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.getRect(action), actionRect);
      expect(action.hitTestable(), findsOneWidget);
      await _reveal(tester, find.byKey(const Key('scenarioDelete')));
      expect(
        find.byKey(const Key('scenarioDelete')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      unawaited(router.push(AppRoutes.speakingScenarioCreate));
      await tester.pumpAndSettle();
      await _capture(tester, key, '$width-$scale-$locale-editor');
      await _enter(tester, 'description', 'Create a dinner conversation.');
      await _tap(tester, 'scenarioSuggest');
      await tester.pumpAndSettle();
      await _capture(tester, key, '$width-$scale-$locale-preview');
      await _tap(tester, 'scenarioAdvanced');
      await _reveal(tester, find.byKey(const Key('scenarioField-aiBehavior')));
      await _capture(tester, key, '$width-$scale-$locale-advanced');
      await _tap(tester, 'scenarioLevelPicker');
      await tester.pumpAndSettle();
      final anchor = tester.getRect(
        find.byKey(const Key('scenarioLevelPicker')),
      );
      final menu = tester.getRect(find.byKey(const Key('scenarioLevelMenu')));
      expect(menu.width, closeTo(anchor.width, .1));
      expect(menu.overlaps(anchor), false);
      expect(
        menu.top,
        greaterThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
      );
      await _capture(tester, key, '$width-$scale-$locale-level-menu');
      await _tap(tester, 'scenarioLevel-A1');
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await _enter(tester, 'title', scenarioDraft.title);
      await tester.pumpAndSettle();
      await _capture(tester, key, '$width-$scale-$locale-keyboard');
      expect(
        tester.getRect(find.byKey(const Key('scenarioField-title'))).bottom,
        lessThanOrEqualTo(844 - 300),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
