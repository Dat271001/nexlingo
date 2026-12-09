import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/progress/data/league_repository_impl.dart';
import 'package:nexlingo/features/progress/domain/league.dart';
import 'package:nexlingo/features/progress/presentation/league_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import '../../app/router/navigation_capture.dart';

class _LeagueFake implements LeagueRepository {
  int calls = 0;
  LeagueSnapshot snapshot = LeagueRepositoryImpl.map({
    'participating': true,
    'tier': 'GOLD',
    'cohortSize': 17,
    'promoteSlots': 4,
    'demoteSlots': 2,
    'minXpToPromote': 27,
    'standings': [
      {
        'rank': 2,
        'displayName': 'Backend first',
        'xp': 78,
        'zone': 'PROMOTION',
      },
      {
        'rank': 1,
        'displayName': 'Backend second',
        'xp': 81,
        'zone': 'SAFE',
        'currentViewer': true,
      },
    ],
  });
  @override
  Future<Result<LeagueSnapshot>> current() async {
    calls++;
    return Result.success(snapshot);
  }
}

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets('weekly slot dividers are independent of personal zones', (
    tester,
  ) async {
    final fake = _LeagueFake()
      ..snapshot = LeagueSnapshot(
        hidden: false,
        participating: true,
        promoteSlots: 2,
        demoteSlots: 1,
        standings: [
          for (var i = 1; i <= 4; i++)
            LeagueStanding(
              userId: i,
              rank: i,
              zone: i == 1 ? 'PROMOTION' : 'SAFE',
            ),
        ],
      );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LeaguePage(repository: fake),
      ),
    );
    await tester.pumpAndSettle();
    for (var id = 1; id <= 4; id++) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey(id)),
          matching: find.byType(Divider),
        ),
        id > 2 ? findsOneWidget : findsNothing,
      );
    }
  });
  test(
    'missing rules have no fixed fallback and server standings are not re-ranked',
    () {
      final empty = LeagueRepositoryImpl.map({});
      expect(empty.cohortSize, isNull);
      expect(empty.promoteSlots, isNull);
      expect(empty.demoteSlots, isNull);
      expect(empty.minXpToPromote, isNull);
      expect(_LeagueFake().snapshot.standings.map((s) => s.rank), [2, 1]);
    },
  );
  for (final scale in [1.0, 1.6]) {
    testWidgets(
      'league rules refresh across weeks without fixed values 320/$scale',
      (tester) async {
        final fake = _LeagueFake();
        final boundary = GlobalKey();
        tester.view.physicalSize = const Size(320, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(AppTheme.light()),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => RepaintBoundary(
              key: boundary,
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
            ),
            home: LeaguePage(repository: fake),
          ),
        );
        await tester.pumpAndSettle();
        expect(fake.calls, 1);
        expect(find.text('17 học viên trong nhóm'), findsOneWidget);
        expect(find.text('4 suất lên hạng'), findsOneWidget);
        expect(find.text('2 suất xuống hạng'), findsOneWidget);
        expect(find.text('Tối thiểu 27 XP để lên hạng'), findsOneWidget);
        await captureNavigation(tester, boundary, 'league-320-$scale');
        fake.snapshot = LeagueRepositoryImpl.map({
          'participating': true,
          'cohortSize': 12,
          'promoteSlots': 3,
          'demoteSlots': 1,
          'minXpToPromote': 45,
        });
        await tester
            .widget<RefreshIndicator>(find.byType(RefreshIndicator))
            .onRefresh();
        await tester.pumpAndSettle();
        expect(fake.calls, 2);
        expect(find.text('12 học viên trong nhóm'), findsOneWidget);
        expect(find.text('17 học viên trong nhóm'), findsNothing);
        expect(find.text('Tối thiểu 45 XP để lên hạng'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
