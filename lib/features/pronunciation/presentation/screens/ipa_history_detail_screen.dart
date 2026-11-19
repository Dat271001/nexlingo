import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_history_detail_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_assessment_presentation.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class IpaHistoryDetailScreen extends StatelessWidget {
  const IpaHistoryDetailScreen({
    required this.phonemeId,
    required this.practiceId,
    this.repository,
    this.audioPlaybackRepository,
    super.key,
  });

  final int? phonemeId;
  final int? practiceId;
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
        BlocProvider<IpaHistoryDetailCubit>(
          create: (_) =>
              IpaHistoryDetailCubit(repository: pronunciationRepository)
                ..load(practiceId ?? -1),
        ),
        BlocProvider<PronunciationPlaybackCubit>(
          create: (_) => PronunciationPlaybackCubit(
            pronunciationRepository: pronunciationRepository,
            playbackRepository: playbackRepository,
          ),
        ),
      ],
      child: _IpaHistoryDetailView(phonemeId: phonemeId),
    );
  }
}

final class _IpaHistoryDetailView extends StatelessWidget {
  const _IpaHistoryDetailView({required this.phonemeId});

  final int? phonemeId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<PronunciationPlaybackCubit, PronunciationPlaybackState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == PronunciationPlaybackStatus.failure,
      listener: (context, state) {
        AppNotification.showError(
          message:
              ipaLocalizedApiFailureMessage(context, state.failure) ??
              l10n.ipaAudioUnavailable,
        );
      },
      child: Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(l10n.ipaHistoryDetailTitle),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<IpaHistoryDetailCubit, IpaHistoryDetailState>(
            builder: (context, state) {
              return switch (state.status) {
                IpaHistoryDetailStatus.initial ||
                IpaHistoryDetailStatus.loading => AppLoadingIndicator(
                  key: const Key('ipaHistoryDetailLoading'),
                  label: l10n.ipaHistoryDetailTitle,
                ),
                IpaHistoryDetailStatus.invalidRoute => AppEmptyState(
                  key: const Key('ipaHistoryDetailInvalidRoute'),
                  icon: Icons.search_off_outlined,
                  title: l10n.ipaDetailInvalidRouteTitle,
                  message: l10n.ipaDetailInvalidRouteMessage,
                  action: FilledButton.icon(
                    onPressed: () => _returnToHistory(context, refresh: false),
                    icon: const Icon(Icons.history_outlined),
                    label: Text(l10n.ipaHistoryTitle),
                  ),
                ),
                IpaHistoryDetailStatus.notFound => AppEmptyState(
                  key: const Key('ipaHistoryDetailNotFound'),
                  icon: Icons.history_toggle_off_rounded,
                  title: l10n.ipaHistoryDetailTitle,
                  message:
                      ipaLocalizedApiFailureMessage(context, state.failure) ??
                      l10n.ipaErrorPracticeLogNotFound,
                  action: FilledButton.icon(
                    key: const Key('ipaHistoryDetailBackAndRefreshButton'),
                    onPressed: () => _returnToHistory(context, refresh: true),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.ipaHistoryDetailBackAndRefresh),
                  ),
                ),
                IpaHistoryDetailStatus.failure => AppErrorState(
                  key: const Key('ipaHistoryDetailFailure'),
                  title: l10n.ipaHistoryErrorTitle,
                  message:
                      ipaLocalizedApiFailureMessage(context, state.failure) ??
                      state.failure?.message ??
                      l10n.errorUnexpected,
                  onRetry: () => context.read<IpaHistoryDetailCubit>().retry(),
                  retryLabel: l10n.tryAgain,
                  retryButtonKey: const Key('ipaHistoryDetailRetryButton'),
                ),
                IpaHistoryDetailStatus.ready when state.detail != null =>
                  _LoadedHistoryDetail(
                    detail: state.detail!,
                    routePhonemeId: phonemeId,
                  ),
                IpaHistoryDetailStatus.ready => AppErrorState(
                  key: const Key('ipaHistoryDetailFailure'),
                  title: l10n.ipaHistoryErrorTitle,
                  message: l10n.errorUnexpected,
                  onRetry: () => context.read<IpaHistoryDetailCubit>().retry(),
                  retryLabel: l10n.tryAgain,
                  retryButtonKey: const Key('ipaHistoryDetailRetryButton'),
                ),
              };
            },
          ),
        ),
      ),
    );
  }

  void _returnToHistory(BuildContext context, {required bool refresh}) {
    unawaited(context.read<PronunciationPlaybackCubit>().stop());
    final navigator = Navigator.maybeOf(context);
    if (navigator != null && navigator.canPop()) {
      navigator.pop(refresh);
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        context.pop(refresh);
      } else if (phonemeId != null && phonemeId! > 0) {
        context.go(AppRoutes.pronunciationIpaHistory(phonemeId!));
      } else {
        context.go(AppRoutes.pronunciationIpaLibrary);
      }
    }
  }
}

final class _LoadedHistoryDetail extends StatelessWidget {
  const _LoadedHistoryDetail({
    required this.detail,
    required this.routePhonemeId,
  });

  final IpaPracticeHistoryDetail detail;
  final int? routePhonemeId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playbackCubit = context.read<PronunciationPlaybackCubit>();
    final resolvedPhonemeId = detail.phonemeId ?? routePhonemeId;
    final resolvedExampleWordId = detail.exampleWordId;
    final canPracticeAgain =
        resolvedPhonemeId != null &&
        resolvedPhonemeId > 0 &&
        resolvedExampleWordId != null &&
        resolvedExampleWordId > 0 &&
        GoRouter.maybeOf(context) != null;

    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.readableMaxWidth,
            ),
            child: ListView(
              key: const Key('ipaHistoryDetailLoaded'),
              padding: ContentConstraints.pagePadding(info.width),
              children: <Widget>[
                _HistoryDetailHeaderCard(detail: detail),
                const SizedBox(height: AppSpacing.space4),
                IpaPracticeResultPanel(
                  result: detail.result,
                  scoreColor: detail.scoreColor,
                  practiceAgainLabel: l10n.ipaHistoryPracticeThisWord,
                  audioActions: _HistoryReferenceAudioButton(detail: detail),
                  onPracticeAgain: canPracticeAgain
                      ? () {
                          unawaited(playbackCubit.stop());
                          context.push<void>(
                            AppRoutes.pronunciationIpaPractice(
                              resolvedPhonemeId,
                              resolvedExampleWordId,
                            ),
                          );
                        }
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _HistoryDetailHeaderCard extends StatelessWidget {
  const _HistoryDetailHeaderCard({required this.detail});

  final IpaPracticeHistoryDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    final word = _trimmedOrNull(detail.word) ?? '#${detail.practiceId}';
    final transcription = _trimmedOrNull(detail.ipaTranscription);
    final meaningVi = _trimmedOrNull(detail.meaningVi);
    final phonemeSymbol = _trimmedOrNull(detail.phonemeSymbol);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (phonemeSymbol != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                      vertical: AppSpacing.space2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      phonemeSymbol,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        word,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.title,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (transcription != null &&
                          transcription != word) ...<Widget>[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          transcription,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (meaningVi != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          meaningVi,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.body,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                IpaScoreColorChip(color: detail.scoreColor),
              ],
            ),
            if (detail.practicedAt != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space3),
              Text(
                context.l10n.ipaHistoryPracticedAt(
                  _formatDate(context, detail.practicedAt!),
                ),
                style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _HistoryReferenceAudioButton extends StatelessWidget {
  const _HistoryReferenceAudioButton({required this.detail});

  final IpaPracticeHistoryDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playbackCubit = context.read<PronunciationPlaybackCubit>();
    final hasReferenceAudio =
        _trimmedOrNull(detail.wordAudioUrl) != null ||
        _trimmedOrNull(detail.ttsUrl) != null ||
        _trimmedOrNull(detail.word) != null;
    final playKey = 'history-detail-ref-${detail.practiceId}';

    return BlocBuilder<PronunciationPlaybackCubit, PronunciationPlaybackState>(
      builder: (context, playbackState) {
        final isPlaying =
            playbackState.activeKey == playKey &&
            playbackState.status == PronunciationPlaybackStatus.playing;
        final isLoading =
            playbackState.activeKey == playKey &&
            playbackState.status == PronunciationPlaybackStatus.loading;

        return OutlinedButton.icon(
          key: const Key('ipaHistoryDetailPlayReferenceButton'),
          onPressed: hasReferenceAudio && !isLoading
              ? () {
                  if (isPlaying) {
                    unawaited(playbackCubit.stop());
                  } else {
                    unawaited(
                      playbackCubit.play(
                        playKey,
                        PronunciationAudioRequest(
                          targetType: PronunciationAudioTargetType.exampleWord,
                          text: detail.word,
                          directUrl: detail.wordAudioUrl,
                          ttsUrl: detail.ttsUrl,
                        ),
                      ),
                    );
                  }
                }
              : null,
          icon: Icon(
            !hasReferenceAudio
                ? Icons.volume_off_outlined
                : isPlaying
                ? Icons.stop_circle_outlined
                : Icons.volume_up_outlined,
          ),
          label: Text(
            isPlaying
                ? l10n.ipaPracticeStopShort
                : l10n.ipaResultPlayReferenceAudio,
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      AppColorScheme.light();
}

String _formatDate(BuildContext context, DateTime value) {
  final localeName = Localizations.localeOf(context).toString();
  return intl.DateFormat.yMMMd(localeName).add_jm().format(value);
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
