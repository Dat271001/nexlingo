import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/review_recovery_store.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/game_feedback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/review_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/assignment_entry_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/flashcard_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/review_session_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_detail_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_topics_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/word_round_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/word_submission_page.dart';
import 'package:nexlingo/shared/widgets/focused_learning_surface.dart';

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

List<RouteBase> vocabularyRoutes(AppDependencies dependencies) => [
  _assignmentRoute(dependencies),
  GoRoute(path: 'vocabulary', redirect: (context, state) => AppRoutes.learning),
  GoRoute(
    path: 'vocabulary/topics',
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
    path: 'vocabulary/words',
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
                    reviewRepository: getIt<ReviewRepository>(),
                    playbackRepository: dependencies.audioPlaybackRepository,
                    wordId: id,
                  ),
                );
        },
      ),
    ],
  ),
  GoRoute(
    path: 'vocabulary/progress',
    redirect: (context, state) =>
        state.uri.replace(path: AppRoutes.progressVocabulary).toString(),
  ),
  GoRoute(
    path: 'vocabulary/game-history',
    redirect: (context, state) =>
        state.uri.replace(path: AppRoutes.progressHistory).toString(),
  ),
  GoRoute(
    path: 'vocabulary/flashcards',
    builder: (context, state) => _withIds(
      state,
      (topic, word) => VocabularyEntry(
        builder: (repo) => FocusedLearningSurface(
          child: FlashcardPage(
            repository: repo,
            playbackRepository: dependencies.audioPlaybackRepository,
            topicId: topic,
            wordId: word,
          ),
        ),
      ),
    ),
  ),
  GoRoute(
    path: 'vocabulary/review',
    builder: (context, state) => _withIds(
      state,
      (topic, word) => VocabularyEntry(
        builder: (repo) => FocusedLearningSurface(
          child: ReviewSessionPage(
            repository: getIt<ReviewRepository>(),
            playbackRepository: dependencies.audioPlaybackRepository,
            topicId: topic,
            knownWordId: word,
            store: PreferencesReviewRecoveryStore(
              (context.read<SessionBloc>().state as SessionAuthenticated)
                  .user
                  .id,
              knownWordId: word,
            ),
          ),
        ),
      ),
    ),
  ),
  GoRoute(
    path: 'vocabulary/games',
    redirect: (context, state) {
      if (state.uri.path != AppRoutes.vocabularyGames) return null;
      final query = state.uri.queryParameters;
      final topic = _id(query['topicId']), word = _id(query['wordId']);
      if ((query.containsKey('topicId') && topic == null) ||
          (query.containsKey('wordId') && word == null)) {
        return null;
      }
      if (word != null) return RoundLocations.play(word);
      if (topic != null) return RoundLocations.words(topic);
      return null;
    },
    builder: (context, state) => _withIds(
      state,
      (topic, word) =>
          VocabularyEntry(builder: (repo) => RoundCatalogPage(catalog: repo)),
    ),
    routes: [
      GoRoute(
        path: 'topic/:topicId',
        builder: (context, state) {
          final id = _id(state.pathParameters['topicId']);
          return id == null
              ? const NotFoundPage()
              : VocabularyEntry(
                  builder: (_) => RoundWordsPage(
                    repository: getIt<MinigameRepository>(),
                    topicId: id,
                  ),
                );
        },
        routes: [
          GoRoute(
            path: 'history',
            builder: (context, state) {
              final id = _id(state.pathParameters['topicId']);
              return id == null
                  ? const NotFoundPage()
                  : VocabularyEntry(
                      builder: (_) => RoundTopicHistoryPage(
                        repository: getIt<MinigameRepository>(),
                        topicId: id,
                      ),
                    );
            },
          ),
        ],
      ),
      GoRoute(
        path: 'word/:wordId',
        builder: (context, state) {
          final id = _id(state.pathParameters['wordId']);
          return id == null
              ? const NotFoundPage()
              : VocabularyEntry(
                  builder: (_) => FocusedLearningSurface(
                    child: WordRoundPage(
                      repository: getIt<MinigameRepository>(),
                      playbackRepository: dependencies.audioPlaybackRepository,
                      vocabularyId: id,
                      feedbackRepository: getIt<GameFeedbackRepository>(),
                    ),
                  ),
                );
        },
      ),
      GoRoute(
        path: 'round/:roundId',
        builder: (context, state) {
          final id = _id(state.pathParameters['roundId']);
          return id == null
              ? const NotFoundPage()
              : VocabularyEntry(
                  builder: (_) => FocusedLearningSurface(
                    child: WordRoundPage(
                      repository: getIt<MinigameRepository>(),
                      playbackRepository: dependencies.audioPlaybackRepository,
                      roundId: id,
                      feedbackRepository: getIt<GameFeedbackRepository>(),
                      resultEntry:
                          state.uri.queryParameters['view'] == 'result',
                      showGreeting:
                          state.uri.queryParameters['showGreeting'] != 'false',
                    ),
                  ),
                );
        },
      ),
      GoRoute(
        path: 'history',
        builder: (context, state) => _withIds(
          state,
          (topic, word) => VocabularyEntry(
            builder: (_) => RoundHistoryPage(
              repository: getIt<MinigameRepository>(),
              topicId: topic,
              wordId: word,
            ),
          ),
        ),
      ),
      _assignmentRoute(dependencies, legacy: true),
      GoRoute(
        path: ':type',
        redirect: (context, state) {
          if (!MiniGameType.values.any(
            (type) => type.backendValue == state.pathParameters['type'],
          )) {
            return null;
          }
          final query = state.uri.queryParameters;
          final topic = _id(query['topicId']), word = _id(query['wordId']);
          if ((query.containsKey('topicId') && topic == null) ||
              (query.containsKey('wordId') && word == null)) {
            return null;
          }
          return word != null
              ? RoundLocations.play(word)
              : topic != null
              ? RoundLocations.words(topic)
              : RoundLocations.games;
        },
        builder: (context, state) => const NotFoundPage(),
      ),
    ],
  ),
];

GoRoute _assignmentRoute(AppDependencies dependencies, {bool legacy = false}) =>
    GoRoute(
      path: 'assignments',
      redirect: legacy
          ? (context, state) => state.uri
                .replace(
                  path: state.uri.path.replaceFirst(
                    '${RoundLocations.games}/assignments',
                    RoundLocations.assignments,
                  ),
                )
                .toString()
          : null,
      builder: (context, state) => VocabularyEntry(
        builder: (_) => WordAssignmentsPage(
          repository: getIt<MinigameRepository>(),
          courseId: _id(state.uri.queryParameters['courseId']),
        ),
      ),
      routes: [
        GoRoute(
          path: ':courseId/:assignmentId',
          builder: (context, state) {
            final course = _id(state.pathParameters['courseId']),
                id = _id(state.pathParameters['assignmentId']);
            return course == null || id == null
                ? const NotFoundPage()
                : VocabularyEntry(
                    builder: (_) => AssignmentEntryPage(
                      repository: getIt<MinigameRepository>(),
                      courseId: course,
                      assignmentId: id,
                      initial: state.extra is WordAssignment
                          ? state.extra! as WordAssignment
                          : null,
                    ),
                  );
          },
          routes: [
            GoRoute(
              path: 'submission',
              builder: (context, state) {
                final course = _id(state.pathParameters['courseId']),
                    id = _id(state.pathParameters['assignmentId']);
                return course == null || id == null
                    ? const NotFoundPage()
                    : VocabularyEntry(
                        builder: (_) => WordSubmissionPage(
                          repository: getIt<MinigameRepository>(),
                          courseId: course,
                          assignmentId: id,
                          playbackRepository:
                              dependencies.audioPlaybackRepository,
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
