import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/config/platform_features.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'app_router.dart';

List<RouteBase> chatRoutes() =>
    PlatformFeatures.userMessaging ? _messagingRoutes() : const [];

List<RouteBase> _messagingRoutes() => [
  GoRoute(
    path: chatListPath,
    builder: (_, state) => ChatConnectionBoundary(
      child: FocusedLearningSurface(
        child: ChatConversationsPage(
          entry: state.extra is CheckedChatEntry
              ? state.extra as CheckedChatEntry
              : null,
        ),
      ),
    ),
  ),
  GoRoute(
    path: '$chatListPath/course/:courseId/teacher',
    builder: (context, state) {
      final inbox = context.read<ChatInboxCubit>();
      final checked = state.extra is CheckedChatEntry
          ? state.extra as CheckedChatEntry
          : null;
      final entry = checked?.teacher ?? state.extra;
      final id = int.tryParse(state.pathParameters['courseId'] ?? '');
      if (id == null ||
          id <= 0 ||
          entry is! ChatCourseTeacherEntry ||
          int.tryParse(entry.accountId) == null ||
          entry.accountId != inbox.account ||
          entry.courseId != id) {
        return const NotFoundPage();
      }
      return ChatConnectionBoundary(
        child: FocusedLearningSurface(
          child: ChatContactPage.courseTeacher(entry: entry, checked: checked),
        ),
      );
    },
  ),
  GoRoute(
    path: '$chatListPath/teacher/:counterpartId',
    builder: (context, state) {
      final inbox = context.read<ChatInboxCubit>();
      final entry = state.extra;
      final id = int.tryParse(state.pathParameters['counterpartId'] ?? '');
      if (entry is! ChatContactEntry ||
          entry.accountId != inbox.account ||
          entry.contact.counterpartId != id) {
        return const NotFoundPage();
      }
      return ChatConnectionBoundary(
        child: FocusedLearningSurface(child: ChatContactPage(entry: entry)),
      );
    },
  ),
  GoRoute(
    path: '$chatListPath/:conversationId',
    builder: (context, state) {
      final id = int.tryParse(state.pathParameters['conversationId'] ?? '');
      final inbox = context.read<ChatInboxCubit>();
      final user = int.tryParse(inbox.account ?? '');
      if (id == null || id <= 0 || user == null) return const NotFoundPage();
      final entry = state.extra is ChatConversationEntry
          ? state.extra as ChatConversationEntry
          : null;
      final initial =
          entry?.accountId == inbox.account && entry?.conversation.id == id
          ? entry?.conversation
          : null;
      return ChatConnectionBoundary(
        child: FocusedLearningSurface(
          child: ChatDetailPage(
            repository: inbox.repository,
            realtime: inbox.realtime,
            conversationId: id,
            userId: user,
            onChanged: inbox.changed,
            initialConversation: initial,
          ),
        ),
      );
    },
  ),
];
