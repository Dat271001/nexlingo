import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/roadmap/data/roadmap_history_repository_impl.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_history_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_token_storage.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'historical roadmap uses stored counts and formats legacy topics as stages',
    (tester) async {
      final requests = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      addTearDown(dio.close);
      final summary = {
        'version': 2,
        'current': false,
        'cefrLevel': 'A2',
        'progressPercent': 37.5,
        'completedModules': 3,
        'totalModules': 8,
      };
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add(request.path);
            final data = request.path.endsWith('/history')
                ? [summary]
                : {
                    'summary': summary,
                    'roadmap': {
                      'cefrLevel': 'A2',
                      'totalWeeks': 1,
                      'milestones': [
                        {
                          'weekNumber': 3,
                          'title': 'Tuần 3: Mua sắm',
                          'description': 'Backend description',
                          'modules': [
                            {
                              'moduleKey': 'old-vocab',
                              'type': 'VOCABULARY',
                              'title': 'Words',
                            },
                          ],
                        },
                      ],
                    },
                    'modules': [
                      {
                        'weekNumber': 3,
                        'moduleKey': 'old-vocab',
                        'doneCount': 4,
                        'totalCount': 7,
                        'status': 'IN_PROGRESS',
                      },
                    ],
                  };
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {'success': true, 'data': data},
              ),
            );
          },
        ),
      );
      final repository = RoadmapHistoryRepositoryImpl(
        dio,
        TokenManager(FakeTokenStorage()),
      );
      final key = GlobalKey();
      final router = GoRouter(
        initialLocation: '/roadmap/history',
        routes: [
          GoRoute(
            path: '/roadmap/history',
            builder: (_, _) => RoadmapHistoryPage(repository: repository),
            routes: [
              GoRoute(
                path: ':version',
                builder: (_, state) => RoadmapHistoryPage(
                  repository: repository,
                  version: int.parse(state.pathParameters['version']!),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: navigationCaptureTheme(AppTheme.light()),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: key, child: child!),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lộ trình phiên bản 2'));
      await tester.pumpAndSettle();
      expect(find.text('Chặng 3: Mua sắm'), findsOneWidget);
      expect(find.text('Backend description'), findsOneWidget);
      await tester.tap(find.text('Chặng 3: Mua sắm'));
      await tester.pumpAndSettle();
      expect(find.text('4/7'), findsOneWidget);
      expect(requests, [
        '/api/v1/onboarding/roadmap/history',
        '/api/v1/onboarding/roadmap/history/2',
      ]);
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, key, 'roadmap-history-stage');
    },
  );
}
