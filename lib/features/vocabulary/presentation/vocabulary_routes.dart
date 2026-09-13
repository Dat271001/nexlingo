import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/mini_game_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_detail_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_progress_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_topics_page.dart';

/// Removing the account-keyed subtree closes every route-owned request/session.
final class VocabularyEntry extends StatelessWidget {
  const VocabularyEntry({required this.builder, super.key});
  final Widget Function(VocabularyRepository) builder;
  @override
  Widget build(BuildContext context) => BlocBuilder<SessionBloc, SessionState>(
    builder: (context, session) {
      final id = session is SessionAuthenticated ? session.user.id : null;
      VocabularyRevision.shared.setAccount(id);
      if (id == null) return const SizedBox.shrink();
      return KeyedSubtree(
        key: ValueKey(id),
        child: Builder(builder: (_) => builder(getIt<VocabularyRepository>())),
      );
    },
  );
}

GoRoute vocabularyRoutes(AppDependencies dependencies) => GoRoute(
  path: AppRoutes.vocabulary,
  builder: (context, state) =>
      VocabularyEntry(builder: (repo) => VocabularyHomePage(repository: repo)),
  routes: [
    GoRoute(
      path: 'topics',
      builder: (context, state) => VocabularyEntry(
        builder: (repo) => VocabularyTopicsPage(repository: repo),
      ),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) {
            final id = _id(state.pathParameters['id']);
            return id == null
                ? const NotFoundPage()
                : VocabularyEntry(
                    builder: (repo) => VocabularyListPage(
                      repository: repo,
                      playbackRepository: dependencies.audioPlaybackRepository,
                      topicId: id,
                    ),
                  );
          },
        ),
      ],
    ),
    GoRoute(
      path: 'words',
      builder: (context, state) => VocabularyEntry(
        builder: (repo) => VocabularyListPage(
          repository: repo,
          playbackRepository: dependencies.audioPlaybackRepository,
        ),
      ),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) {
            final id = _id(state.pathParameters['id']);
            return id == null
                ? const NotFoundPage()
                : VocabularyEntry(
                    builder: (repo) => VocabularyDetailPage(
                      repository: repo,
                      playbackRepository: dependencies.audioPlaybackRepository,
                      wordId: id,
                    ),
                  );
          },
        ),
      ],
    ),
    GoRoute(
      path: 'progress',
      builder: (context, state) => VocabularyEntry(
        builder: (repo) => VocabularyProgressPage(repository: repo),
      ),
    ),
    GoRoute(
      path: 'game-history',
      builder: (context, state) => VocabularyEntry(
        builder: (repo) => VocabularyGameHistoryPage(repository: repo),
      ),
    ),
    GoRoute(
      path: 'flashcards',
      builder: (context, state) => _withIds(
        state,
        (topic, word) => VocabularyEntry(
          builder: (repo) => FlashcardPage(
            repository: repo,
            playbackRepository: dependencies.audioPlaybackRepository,
            topicId: topic,
            wordId: word,
          ),
        ),
      ),
    ),
    GoRoute(
      path: 'review',
      builder: (context, state) => _withIds(
        state,
        (topic, word) => VocabularyEntry(
          builder: (repo) => FlashcardPage(
            repository: repo,
            playbackRepository: dependencies.audioPlaybackRepository,
            topicId: topic,
            review: true,
          ),
        ),
      ),
    ),
    GoRoute(
      path: 'games',
      builder: (context, state) =>
          _withIds(state, (topic, word) => VocabularyGamesPage(topicId: topic)),
      routes: [
        GoRoute(
          path: ':type',
          builder: (context, state) {
            final type = MiniGameType.values
                .where(
                  (type) => type.backendValue == state.pathParameters['type'],
                )
                .firstOrNull;
            if (type == null) return const NotFoundPage();
            return _withIds(
              state,
              (topic, word) => VocabularyEntry(
                builder: (repo) => MiniGamePage(
                  repository: repo,
                  playbackRepository: dependencies.audioPlaybackRepository,
                  gameType: type,
                  topicId: topic,
                  wordId: word,
                ),
              ),
            );
          },
        ),
      ],
    ),
  ],
);

int? _id(String? raw) {
  final value = int.tryParse(raw ?? '');
  return value != null && value > 0 ? value : null;
}

Widget _withIds(GoRouterState state, Widget Function(int?, int?) builder) {
  final query = state.uri.queryParameters;
  final topic = _id(query['topicId']);
  final word = _id(query['wordId']);
  if ((query.containsKey('topicId') && topic == null) ||
      (query.containsKey('wordId') && word == null)) {
    return const NotFoundPage();
  }
  return builder(topic, word);
}
