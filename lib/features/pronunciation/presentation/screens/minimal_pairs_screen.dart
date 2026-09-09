import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/minimal_pairs_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_audio_button.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class MinimalPairsScreen extends StatelessWidget {
  const MinimalPairsScreen({
    this.repository,
    this.audioPlaybackRepository,
    super.key,
  });

  final PronunciationLearningRepository? repository;
  final AudioPlaybackRepository? audioPlaybackRepository;

  @override
  Widget build(BuildContext context) {
    final pronunciationRepository =
        repository ?? getIt<PronunciationLearningRepository>();
    final playbackRepository =
        audioPlaybackRepository ?? getIt<AudioPlaybackRepository>();

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<MinimalPairsCubit>(
          create: (_) =>
              MinimalPairsCubit(repository: pronunciationRepository)..load(),
        ),
        BlocProvider<PronunciationPlaybackCubit>(
          create: (_) => PronunciationPlaybackCubit(
            pronunciationRepository: pronunciationRepository,
            playbackRepository: playbackRepository,
          ),
        ),
      ],
      child: const _MinimalPairsView(),
    );
  }
}

final class _MinimalPairsView extends StatelessWidget {
  const _MinimalPairsView();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return BlocListener<PronunciationPlaybackCubit, PronunciationPlaybackState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == PronunciationPlaybackStatus.failure,
      listener: (context, state) {
        AppNotification.showError(
          message: state.failure?.message ?? l10n.ipaAudioUnavailable,
        );
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: Text(l10n.minimalPairsTitle)),
        body: SafeArea(
          top: false,
          child: BlocBuilder<MinimalPairsCubit, MinimalPairsState>(
            builder: (context, state) {
              return switch (state.status) {
                MinimalPairsStatus.initial ||
                MinimalPairsStatus.loading => AppLoadingIndicator(
                  key: const Key('minimalPairsLoading'),
                  label: l10n.minimalPairsTitle,
                ),
                MinimalPairsStatus.failure => KeyedSubtree(
                  key: const Key('minimalPairsFailure'),
                  child: AppErrorState(
                    title: l10n.minimalPairsErrorTitle,
                    message: state.failure?.message ?? l10n.errorUnexpected,
                    onRetry: context.read<MinimalPairsCubit>().retry,
                    retryLabel: l10n.tryAgain,
                    retryButtonKey: const Key('minimalPairsRetryButton'),
                  ),
                ),
                MinimalPairsStatus.ready => _ReadyMinimalPairs(
                  pairs: state.pairs,
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

final class _ReadyMinimalPairs extends StatelessWidget {
  const _ReadyMinimalPairs({required this.pairs});

  final List<IpaMinimalPair> pairs;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, info) {
        final columns = _gridColumnCount(info.width);
        final useList = columns == 1 || info.textScaler.scale(1) > 1.2;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: Padding(
              padding: ContentConstraints.pagePadding(info.width),
              child: CustomScrollView(
                key: const Key('minimalPairsScreen'),
                slivers: <Widget>[
                  const SliverToBoxAdapter(child: _MinimalPairsHeader()),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.space6),
                  ),
                  if (pairs.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: KeyedSubtree(
                        key: const Key('minimalPairsEmpty'),
                        child: AppEmptyState(
                          icon: Icons.compare_arrows_outlined,
                          title: context.l10n.minimalPairsEmptyTitle,
                          message: context.l10n.minimalPairsEmptyMessage,
                        ),
                      ),
                    )
                  else if (useList)
                    SliverList.separated(
                      itemBuilder: (context, index) {
                        final pair = pairs[index];
                        return _MinimalPairCard(
                          key: Key('minimalPairCard-${pair.id}'),
                          pair: pair,
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.space3),
                      itemCount: pairs.length,
                    )
                  else
                    SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: AppSpacing.space3,
                        mainAxisSpacing: AppSpacing.space3,
                        mainAxisExtent: _cardExtent(info.textScaler),
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final pair = pairs[index];
                        return _MinimalPairCard(
                          key: Key('minimalPairCard-${pair.id}'),
                          pair: pair,
                        );
                      }, childCount: pairs.length),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _MinimalPairsHeader extends StatelessWidget {
  const _MinimalPairsHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.minimalPairsTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          context.l10n.minimalPairsSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

final class _MinimalPairCard extends StatelessWidget {
  const _MinimalPairCard({required this.pair, super.key});

  final IpaMinimalPair pair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final title = _trimmedOrNull(pair.title);
    final description = _trimmedOrNull(pair.description);

    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (title != null)
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.title,
                  fontWeight: FontWeight.w800,
                ),
              ),
            if (description != null) ...<Widget>[
              if (title != null) const SizedBox(height: AppSpacing.space2),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.body),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            LayoutBuilder(
              builder: (context, constraints) {
                final stackPanels =
                    constraints.maxWidth < 360 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.2;
                final firstPanel = _MinimalPairSidePanel(
                  side: _MinimalPairSide.first(pair),
                );
                final secondPanel = _MinimalPairSidePanel(
                  side: _MinimalPairSide.second(pair),
                );

                if (stackPanels) {
                  return Column(
                    children: <Widget>[
                      firstPanel,
                      const SizedBox(height: AppSpacing.space3),
                      secondPanel,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: firstPanel),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(child: secondPanel),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

final class _MinimalPairSidePanel extends StatelessWidget {
  const _MinimalPairSidePanel({required this.side});

  final _MinimalPairSide side;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final phoneme = _trimmedOrNull(side.phonemeSymbol);
    final word = _trimmedOrNull(side.word);
    final ipa = _trimmedOrNull(side.ipa);
    final audioUrl = _trimmedOrNull(side.audioUrl);
    final hasText = phoneme != null || word != null || ipa != null;
    final listenLabel = side.isFirst
        ? context.l10n.minimalPairsListenFirst
        : context.l10n.minimalPairsListenSecond;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (phoneme != null)
              Text(
                phoneme,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.title,
                  fontWeight: FontWeight.w800,
                ),
              ),
            if (word != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space2),
              Text(
                word,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.body,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (ipa != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space1),
              Text(
                ipa,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
            ],
            if (hasText) const SizedBox(height: AppSpacing.space3),
            IpaAudioButton(
              key: Key(
                'minimalPairAudioButton-${side.pair.id}-${side.position}',
              ),
              label: audioUrl == null
                  ? context.l10n.ipaAudioUnavailable
                  : listenLabel,
              tooltip: audioUrl == null
                  ? context.l10n.ipaAudioUnavailable
                  : listenLabel,
              enabled: audioUrl != null,
              onPressed: audioUrl == null
                  ? null
                  : () => _playMinimalPairSide(context, side, audioUrl),
            ),
          ],
        ),
      ),
    );
  }
}

final class _MinimalPairSide {
  const _MinimalPairSide({
    required this.pair,
    required this.position,
    required this.phonemeSymbol,
    required this.word,
    required this.ipa,
    required this.audioUrl,
  });

  _MinimalPairSide.first(IpaMinimalPair pair)
    : this(
        pair: pair,
        position: 1,
        phonemeSymbol: pair.phoneme1Symbol,
        word: pair.word1,
        ipa: pair.ipa1,
        audioUrl: pair.audio1Url,
      );

  _MinimalPairSide.second(IpaMinimalPair pair)
    : this(
        pair: pair,
        position: 2,
        phonemeSymbol: pair.phoneme2Symbol,
        word: pair.word2,
        ipa: pair.ipa2,
        audioUrl: pair.audio2Url,
      );

  final IpaMinimalPair pair;
  final int position;
  final String? phonemeSymbol;
  final String? word;
  final String? ipa;
  final String? audioUrl;

  bool get isFirst => position == 1;
}

void _playMinimalPairSide(
  BuildContext context,
  _MinimalPairSide side,
  String directUrl,
) {
  unawaited(
    context.read<PronunciationPlaybackCubit>().play(
      'minimal-pair-${side.pair.id}-${side.position}',
      PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.exampleWord,
        text: _trimmedOrNull(side.word),
        directUrl: directUrl,
      ),
    ),
  );
}

int _gridColumnCount(double width) {
  if (width >= 900) {
    return 2;
  }
  return 1;
}

double _cardExtent(TextScaler textScaler) {
  return textScaler.scale(352).clamp(352.0, 500.0);
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
