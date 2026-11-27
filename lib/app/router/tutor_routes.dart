import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_workspace.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';
import 'app_router.dart';

List<RouteBase> tutorRoutes() => [
  GoRoute(
    path: TutorLocations.root,
    builder: (_, _) => ChatConnectionBoundary(
      child: TutorWorkspace(
        repository: getIt<TutorRepository>(),
        realtime: getIt<TutorRealtime>(),
      ),
    ),
  ),
  GoRoute(
    path: '${TutorLocations.root}/new',
    builder: (_, state) {
      final raw = state.uri.queryParameters['materialId'],
          material = int.tryParse(
            state.uri.queryParameters['materialId'] ?? '',
          );
      if (raw != null && (material == null || material <= 0)) {
        return const NotFoundPage();
      }
      final params = state.uri.queryParameters;
      final attempt = int.tryParse(params['attemptId'] ?? '');
      final item = int.tryParse(params['itemId'] ?? '');
      final hasContext =
          params.containsKey('attemptId') || params.containsKey('itemId');
      if (hasContext &&
          (attempt == null ||
              attempt <= 0 ||
              item == null ||
              item <= 0 ||
              material != null)) {
        return const NotFoundPage();
      }
      return ChatConnectionBoundary(
        child: TutorWorkspace(
          repository: getIt<TutorRepository>(),
          realtime: getIt<TutorRealtime>(),
          materialId: material,
          questionContext: hasContext
              ? TutorQuestionContext(attemptId: attempt!, itemId: item!)
              : null,
        ),
      );
    },
  ),
  GoRoute(
    path: '${TutorLocations.root}/:id',
    pageBuilder: (_, state) {
      final id = int.tryParse(state.pathParameters['id'] ?? '');
      return NoTransitionPage<void>(
        key: state.pageKey,
        child: id == null || id <= 0
            ? const NotFoundPage()
            : ChatConnectionBoundary(
                child: TutorWorkspace(
                  repository: getIt<TutorRepository>(),
                  realtime: getIt<TutorRealtime>(),
                  conversationId: id,
                ),
              ),
      );
    },
  ),
];
