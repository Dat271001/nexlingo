import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';
import 'app_router.dart';

List<RouteBase> chatRoutes() => [
  GoRoute(
    path: chatListPath,
    builder: (_, _) => const ChatConnectionBoundary(
      child: FocusedLearningSurface(child: ChatConversationsPage()),
    ),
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
