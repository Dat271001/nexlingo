import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/config/platform_features.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';
import 'package:nexlingo/features/classroom/domain/repositories/classroom_repository.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';

import 'app_router.dart';

List<RouteBase> classroomRoutes() => [
  GoRoute(
    path: '${ClassroomLocations.classes}/catalog/:courseId',
    redirect: (_, state) {
      final preview = state.extra;
      final id = int.tryParse(state.pathParameters['courseId'] ?? '');
      return preview is CourseCatalogPreview && preview.item.course.id == id
          ? null
          : ClassroomLocations.collection(ClassroomCollection.catalog);
    },
    builder: (_, state) {
      final preview = state.extra! as CourseCatalogPreview;
      return _ClassroomEntry(
        builder: (useCases) => ClassroomsPage(
          useCases: useCases,
          catalogPreview: preview.item,
          invalidation: preview.changes,
        ),
      );
    },
  ),
  GoRoute(
    path: ClassroomLocations.classes,
    builder: (context, state) => _ClassroomEntry(
      builder: (useCases) => ClassroomsPage(
        useCases: useCases,
        messagesAction: PlatformFeatures.userMessaging
            ? const ChatInboxButton(floating: true)
            : null,
        collection: ClassroomLocations.collectionFromUri(state.uri),
        invalidation: state.extra is CourseDashboardInvalidation
            ? state.extra! as CourseDashboardInvalidation
            : null,
      ),
    ),
  ),
  GoRoute(
    path: '${ClassroomLocations.classes}/:courseId',
    builder: (context, state) {
      final id = int.tryParse(state.pathParameters['courseId'] ?? '');
      final materialId = int.tryParse(
        state.uri.queryParameters['materialId'] ?? '',
      );
      final initialTab = state.uri.queryParameters['view'] == 'leaderboard'
          ? 3
          : 0;
      if (id == null ||
          id <= 0 ||
          (state.uri.queryParameters.containsKey('materialId') &&
              (materialId == null || materialId <= 0))) {
        return const NotFoundPage();
      }
      return _ClassroomEntry(
        builder: (useCases) => ClassroomDetailPage(
          useCases: useCases,
          courseId: id,
          materialId: materialId,
          initialTab: initialTab,
          chatActionBuilder: !PlatformFeatures.userMessaging
              ? null
              : (_, course) => ChatCourseTeacherButton(
                  courseId: course.id,
                  teacherId: course.teacherId,
                  teacherName: course.teacherName,
                ),
          assignmentsBuilder: (_, courseId) => WordAssignmentsPage(
            repository: getIt<MinigameRepository>(),
            courseId: courseId,
            embedded: true,
            onRequestExtension: (ctx, assignment) =>
                showAssignmentExtensionSheet(
                  ctx,
                  useCases: useCases,
                  assignment: assignment,
                ),
          ),
          onTopic: (context, id) =>
              context.push('/learning/vocabulary/topics/$id'),
          onUpgrade: () => context.push(AppRoutes.premium),
        ),
      );
    },
  ),
];

final class _ClassroomEntry extends StatelessWidget {
  const _ClassroomEntry({required this.builder});
  final Widget Function(ClassroomUseCases) builder;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, session) => session is SessionAuthenticated
        ? KeyedSubtree(key: ValueKey(session.user.id), child: _content())
        : const SizedBox.shrink(),
  );

  Widget _content() {
    final child = builder(ClassroomUseCases(getIt<ClassroomRepository>()));
    return PlatformFeatures.userMessaging
        ? ChatConnectionBoundary(child: child)
        : child;
  }
}
