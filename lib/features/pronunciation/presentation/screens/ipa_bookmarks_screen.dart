import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_bookmark_button.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class IpaBookmarksScreen extends StatelessWidget {
  const IpaBookmarksScreen({this.repository, super.key});

  final PronunciationLearningRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IpaBookmarksCubit>(
      create: (_) => IpaBookmarksCubit(
        repository: repository ?? getIt<PronunciationLearningRepository>(),
      )..load(),
      child: const _IpaBookmarksView(),
    );
  }
}

final class _IpaBookmarksView extends StatelessWidget {
  const _IpaBookmarksView();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    return Scaffold(
      backgroundColor: colors.background,
      appBar: nexLingoAppBar(
        context,
        title: Text(context.l10n.ipaBookmarksTitle),
      ),
      body: SafeArea(
        top: false,
        child: BlocListener<IpaBookmarksCubit, IpaBookmarksState>(
          listenWhen: (previous, current) =>
              previous.actionFailure != current.actionFailure &&
              current.actionFailure != null,
          listener: (context, state) {
            AppNotification.showError(
              message: context.l10n.ipaBookmarkActionFailed,
            );
          },
          child: BlocBuilder<IpaBookmarksCubit, IpaBookmarksState>(
            builder: (context, state) {
              return switch (state.status) {
                IpaBookmarksStatus.initial ||
                IpaBookmarksStatus.loading => SingleChildScrollView(
                  key: const Key('ipaBookmarksLoading'),
                  padding: ContentConstraints.pagePadding(
                    MediaQuery.sizeOf(context).width,
                  ),
                  child: NexLingoSkeleton(
                    label: context.l10n.ipaBookmarksTitle,
                  ),
                ),
                IpaBookmarksStatus.failure => KeyedSubtree(
                  key: const Key('ipaBookmarksFailure'),
                  child: AppErrorState(
                    title: context.l10n.ipaBookmarksTitle,
                    message:
                        state.failure?.message ?? context.l10n.errorUnexpected,
                    onRetry: context.read<IpaBookmarksCubit>().retry,
                    retryLabel: context.l10n.tryAgain,
                    retryButtonKey: const Key('ipaBookmarksRetryButton'),
                  ),
                ),
                IpaBookmarksStatus.ready => _ReadyIpaBookmarks(state: state),
              };
            },
          ),
        ),
      ),
    );
  }
}

final class _ReadyIpaBookmarks extends StatelessWidget {
  const _ReadyIpaBookmarks({required this.state});

  final IpaBookmarksState state;

  Future<void> _open(BuildContext context, String path) async {
    final cubit = context.read<IpaBookmarksCubit>();
    await context.push<void>(path);
    if (context.mounted) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    if (state.items.isEmpty) {
      return AppEmptyState(
        key: const Key('ipaBookmarksEmpty'),
        icon: Icons.bookmark_border_rounded,
        title: context.l10n.ipaBookmarksEmptyTitle,
        message: context.l10n.ipaBookmarksEmptyMessage,
        action: FilledButton.icon(
          key: const Key('ipaBookmarksBrowseLibraryAction'),
          onPressed: () => _open(context, AppRoutes.pronunciationIpaLibrary),
          icon: const Icon(Icons.library_books_outlined),
          label: Text(context.l10n.ipaBookmarksBrowseLibraryAction),
        ),
      );
    }

    final phonemes = state.items.map(_phonemeFromBookmark).toList();
    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: Padding(
              padding: ContentConstraints.pagePadding(info.width),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      ((constraints.maxWidth + AppSpacing.space3) /
                              (info.textScaler.scale(128) + AppSpacing.space3))
                          .floor()
                          .clamp(1, 4)
                          .toInt();
                  final tileWidth =
                      (constraints.maxWidth -
                          AppSpacing.space3 * (columns - 1)) /
                      columns;
                  final tileHeight = IpaPhonemeCard.compactHeight(
                    context,
                    phonemes: phonemes,
                    width: tileWidth,
                    hasTrailing: true,
                  );
                  return CustomScrollView(
                    key: const Key('ipaBookmarksScreen'),
                    slivers: <Widget>[
                      SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: AppSpacing.space3,
                          mainAxisSpacing: AppSpacing.space3,
                          mainAxisExtent: tileHeight,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final bookmark = state.items[index];
                          return IpaPhonemeCard(
                            key: Key('ipaBookmarkCard-${bookmark.phonemeId}'),
                            phoneme: phonemes[index],
                            compact: true,
                            trailing: IpaBookmarkButton(
                              key: Key(
                                'ipaBookmarkToggle-${bookmark.phonemeId}',
                              ),
                              isBookmarked: true,
                              isPending: state.pendingPhonemeIds.contains(
                                bookmark.phonemeId,
                              ),
                              addLabel: context.l10n.ipaBookmarkAdd,
                              removeLabel: context.l10n.ipaBookmarkRemove,
                              onPressed: () {
                                context
                                    .read<IpaBookmarksCubit>()
                                    .toggleBookmark(bookmark.phonemeId);
                              },
                            ),
                            onTap: () => _open(
                              context,
                              AppRoutes.pronunciationIpaDetail(
                                bookmark.phonemeId,
                              ),
                            ),
                          );
                        }, childCount: state.items.length),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

IpaPhoneme _phonemeFromBookmark(IpaBookmark bookmark) {
  return IpaPhoneme(
    id: bookmark.phonemeId,
    symbol: bookmark.symbol,
    type: bookmark.type ?? IpaPhonemeTypeValue.fromRaw(null),
    name: bookmark.name ?? BackendLocalizedText(en: bookmark.symbol),
    isCommonVietnameseError: bookmark.isCommonVietnameseError,
    audioMaleUrl: bookmark.audioMaleUrl,
    audioFemaleUrl: bookmark.audioFemaleUrl,
    cefrIntroLevel: bookmark.cefrIntroLevel,
  );
}
