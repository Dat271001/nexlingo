import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_audio_button.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_bookmark_button.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_example_word_card.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class IpaDetailScreen extends StatelessWidget {
  const IpaDetailScreen({
    required this.phonemeId,
    this.repository,
    this.audioPlaybackRepository,
    super.key,
  });

  final int? phonemeId;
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
        BlocProvider<IpaDetailCubit>(
          create: (_) =>
              IpaDetailCubit(repository: pronunciationRepository)
                ..load(phonemeId ?? -1),
        ),
        BlocProvider<PronunciationPlaybackCubit>(
          create: (_) => PronunciationPlaybackCubit(
            pronunciationRepository: pronunciationRepository,
            playbackRepository: playbackRepository,
          ),
        ),
      ],
      child: _IpaDetailView(phonemeId: phonemeId),
    );
  }
}

final class _IpaDetailView extends StatelessWidget {
  const _IpaDetailView({required this.phonemeId});

  final int? phonemeId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<PronunciationPlaybackCubit, PronunciationPlaybackState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == PronunciationPlaybackStatus.failure,
          listener: (context, state) {
            AppNotification.showError(
              message: state.failure?.message ?? l10n.ipaAudioUnavailable,
            );
          },
        ),
        BlocListener<IpaDetailCubit, IpaDetailState>(
          listenWhen: (previous, current) =>
              previous.bookmarkFailure != current.bookmarkFailure &&
              current.bookmarkFailure != null &&
              current.bookmarkStatus != IpaDetailBookmarkStatus.failure,
          listener: (context, state) {
            AppNotification.showError(message: l10n.ipaBookmarkActionFailed);
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.ipaDetailTitle)),
        body: SafeArea(
          top: false,
          child: BlocBuilder<IpaDetailCubit, IpaDetailState>(
            builder: (context, state) {
              return switch (state.status) {
                IpaDetailStatus.initial ||
                IpaDetailStatus.loading => AppLoadingIndicator(
                  key: const Key('ipaDetailLoading'),
                  label: l10n.ipaDetailTitle,
                ),
                IpaDetailStatus.invalidRoute => AppEmptyState(
                  key: const Key('ipaDetailInvalidRoute'),
                  icon: Icons.search_off_outlined,
                  title: l10n.ipaDetailInvalidRouteTitle,
                  message: l10n.ipaDetailInvalidRouteMessage,
                  action: FilledButton.icon(
                    onPressed: () =>
                        context.go(AppRoutes.pronunciationIpaLibrary),
                    icon: const Icon(Icons.library_books_outlined),
                    label: Text(l10n.ipaLibraryTitle),
                  ),
                ),
                IpaDetailStatus.failure => AppErrorState(
                  key: const Key('ipaDetailFailure'),
                  title: l10n.ipaDetailTitle,
                  message: state.failure?.message ?? l10n.errorUnexpected,
                  onRetry: () =>
                      context.read<IpaDetailCubit>().load(phonemeId ?? -1),
                  retryLabel: l10n.tryAgain,
                  retryButtonKey: const Key('ipaDetailRetryButton'),
                ),
                IpaDetailStatus.ready => _ReadyIpaDetail(state: state),
              };
            },
          ),
        ),
      ),
    );
  }
}

final class _ReadyIpaDetail extends StatelessWidget {
  const _ReadyIpaDetail({required this.state});

  final IpaDetailState state;

  @override
  Widget build(BuildContext context) {
    final detail = state.detail;
    if (detail == null) {
      return AppErrorState(
        title: context.l10n.ipaDetailTitle,
        message: context.l10n.errorUnexpected,
      );
    }

    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: Padding(
              padding: ContentConstraints.pagePadding(info.width),
              child: CustomScrollView(
                key: const Key('ipaDetailScreen'),
                slivers: <Widget>[
                  SliverList.list(
                    children: <Widget>[
                      _IpaDetailHeader(detail: detail, state: state),
                      if (state.bookmarkStatus ==
                          IpaDetailBookmarkStatus.failure) ...<Widget>[
                        const SizedBox(height: AppSpacing.space3),
                        _InfoPanel(
                          key: const Key('ipaDetailBookmarkError'),
                          icon: Icons.warning_amber_outlined,
                          message: context.l10n.ipaBookmarkActionFailed,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space5),
                      _IpaSampleAudioActions(detail: detail),
                      const SizedBox(height: AppSpacing.space5),
                      _IpaOptionalMediaSection(detail: detail),
                      const SizedBox(height: AppSpacing.space6),
                      _IpaExamplesSection(detail: detail),
                      const SizedBox(height: AppSpacing.space6),
                      _IpaHistorySection(
                        phonemeId: detail.phoneme.id,
                        historyStatus: state.historyStatus,
                        history: state.history,
                        failure: state.historyFailure,
                      ),
                    ],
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

final class _IpaDetailHeader extends StatelessWidget {
  const _IpaDetailHeader({required this.detail, required this.state});

  final IpaPhonemeDetail detail;
  final IpaDetailState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final languageCode = Localizations.localeOf(context).languageCode;
    final displayName =
        _trimmedOrNull(detail.phoneme.name.resolve(languageCode)) ??
        detail.phoneme.symbol;

    return NexLingoSummaryBand(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  detail.phoneme.symbol,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              IpaBookmarkButton(
                key: const Key('ipaDetailBookmarkButton'),
                isBookmarked:
                    state.bookmarkStatus == IpaDetailBookmarkStatus.failure
                    ? null
                    : state.isBookmarked,
                isPending:
                    state.bookmarkStatus == IpaDetailBookmarkStatus.loading,
                addLabel: context.l10n.ipaBookmarkAdd,
                removeLabel: context.l10n.ipaBookmarkRemove,
                onPressed: state.bookmarkStatus == IpaDetailBookmarkStatus.ready
                    ? () => context.read<IpaDetailCubit>().toggleBookmark()
                    : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            displayName,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.body,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

final class _IpaSampleAudioActions extends StatelessWidget {
  const _IpaSampleAudioActions({required this.detail});

  final IpaPhonemeDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maleUrl = _trimmedOrNull(detail.phoneme.audioMaleUrl);
    final femaleUrl = _trimmedOrNull(detail.phoneme.audioFemaleUrl);

    return Wrap(
      spacing: AppSpacing.space2,
      runSpacing: AppSpacing.space2,
      children: <Widget>[
        IpaAudioButton(
          key: const Key('ipaAudioButton-male'),
          label: maleUrl == null
              ? l10n.ipaAudioUnavailable
              : l10n.ipaAudioPlayMaleSample,
          tooltip: maleUrl == null
              ? l10n.ipaAudioUnavailable
              : l10n.ipaAudioPlayMaleSample,
          enabled: maleUrl != null,
          onPressed: maleUrl == null
              ? null
              : () => _playPhonemeSample(
                  context,
                  detail,
                  PronunciationAudioVoice.male,
                  maleUrl,
                ),
        ),
        IpaAudioButton(
          key: const Key('ipaAudioButton-female'),
          label: femaleUrl == null
              ? l10n.ipaAudioUnavailable
              : l10n.ipaAudioPlayFemaleSample,
          tooltip: femaleUrl == null
              ? l10n.ipaAudioUnavailable
              : l10n.ipaAudioPlayFemaleSample,
          enabled: femaleUrl != null,
          onPressed: femaleUrl == null
              ? null
              : () => _playPhonemeSample(
                  context,
                  detail,
                  PronunciationAudioVoice.female,
                  femaleUrl,
                ),
        ),
      ],
    );
  }
}

final class _IpaOptionalMediaSection extends StatelessWidget {
  const _IpaOptionalMediaSection({required this.detail});

  final IpaPhonemeDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final languageCode = Localizations.localeOf(context).languageCode;
    final tip = _trimmedOrNull(detail.pronunciationTip?.resolve(languageCode));

    if (tip == null) {
      return _InfoPanel(
        key: const Key('ipaDetailOptionalMediaUnavailable'),
        icon: Icons.info_outline,
        message: context.l10n.ipaDetailOptionalMediaUnavailable,
      );
    }

    return Text(
      tip,
      style: theme.textTheme.bodyLarge?.copyWith(color: colors.body),
    );
  }
}

final class _IpaExamplesSection extends StatelessWidget {
  const _IpaExamplesSection({required this.detail});

  final IpaPhonemeDetail detail;

  @override
  Widget build(BuildContext context) {
    final examples = detail.examples;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(title: context.l10n.ipaDetailExamplesTitle),
        const SizedBox(height: AppSpacing.space3),
        if (examples.isEmpty)
          AppEmptyState(
            key: const Key('ipaDetailNoExamples'),
            icon: Icons.text_fields_outlined,
            title: context.l10n.ipaDetailNoExamplesTitle,
            message: context.l10n.ipaDetailNoExamplesMessage,
          )
        else
          for (final example in examples) ...<Widget>[
            IpaExampleWordCard(
              key: Key('ipaExampleWordCard-${example.id}'),
              example: example,
              practiceLabel: context.l10n.ipaDetailPracticeExampleAction,
              audioLabel: context.l10n.ipaAudioPlayExample,
              audioUnavailableLabel: context.l10n.ipaAudioUnavailable,
              audioEnabled: _exampleHasAudioAction(example),
              onAudioPressed: _exampleHasAudioAction(example)
                  ? () => _playExample(context, example)
                  : null,
              onPracticePressed: () async {
                unawaited(context.read<PronunciationPlaybackCubit>().stop());
                await context.push<void>(
                  AppRoutes.pronunciationIpaPractice(
                    detail.phoneme.id,
                    example.id,
                  ),
                );
                if (context.mounted) {
                  await context.read<IpaDetailCubit>().refreshHistory();
                }
              },
            ),
            const SizedBox(height: AppSpacing.space3),
          ],
      ],
    );
  }
}

final class _IpaHistorySection extends StatelessWidget {
  const _IpaHistorySection({
    required this.phonemeId,
    required this.historyStatus,
    required this.history,
    required this.failure,
  });

  final int phonemeId;
  final IpaDetailHistoryStatus historyStatus;
  final List<IpaPracticeHistoryItem> history;
  final AppFailure? failure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: context.l10n.ipaDetailHistoryTitle,
          trailing: TextButton.icon(
            key: const Key('ipaDetailHistoryAction'),
            onPressed: () {
              unawaited(context.read<PronunciationPlaybackCubit>().stop());
              context.push(AppRoutes.pronunciationIpaHistory(phonemeId));
            },
            icon: const Icon(Icons.history_outlined),
            label: Text(context.l10n.ipaDetailHistoryAction),
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        switch (historyStatus) {
          IpaDetailHistoryStatus.initial || IpaDetailHistoryStatus.loading =>
            const LinearProgressIndicator(key: Key('ipaDetailHistoryLoading')),
          IpaDetailHistoryStatus.failure => _InfoPanel(
            key: const Key('ipaDetailHistoryError'),
            icon: Icons.warning_amber_outlined,
            message: failure?.message ?? context.l10n.ipaDetailHistoryError,
          ),
          IpaDetailHistoryStatus.ready => Column(
            children: <Widget>[
              for (final item in history)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                  child: _IpaHistoryItemTile(item: item),
                ),
            ],
          ),
        },
      ],
    );
  }
}

final class _IpaHistoryItemTile extends StatelessWidget {
  const _IpaHistoryItemTile({required this.item});

  final IpaPracticeHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final title =
        _trimmedOrNull(item.word) ??
        _trimmedOrNull(item.ipaTranscription) ??
        '#${item.id}';
    final score = item.overallScore;

    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: ListTile(
        title: Text(title),
        subtitle: item.ipaTranscription == null
            ? null
            : Text(item.ipaTranscription!),
        trailing: score == null
            ? null
            : Text(
                score.toString(),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

final class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: colors.info),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.body),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _playPhonemeSample(
  BuildContext context,
  IpaPhonemeDetail detail,
  PronunciationAudioVoice voice,
  String directUrl,
) {
  final languageCode = Localizations.localeOf(context).languageCode;
  final text =
      _trimmedOrNull(detail.phoneme.name.resolve(languageCode)) ??
      detail.phoneme.symbol;
  unawaited(
    context.read<PronunciationPlaybackCubit>().play(
      'phoneme-${detail.phoneme.id}-${voice.name}',
      PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.phoneme,
        text: text,
        directUrl: directUrl,
        voice: voice,
      ),
    ),
  );
}

void _playExample(BuildContext context, IpaExampleWord example) {
  final directUrl = _trimmedOrNull(example.audioUrl);
  final ttsUrl = _trimmedOrNull(example.ttsUrl);
  final text = _trimmedOrNull(example.word);
  unawaited(
    context.read<PronunciationPlaybackCubit>().play(
      'example-${example.id}',
      PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.exampleWord,
        text: text,
        directUrl: directUrl,
        ttsUrl: ttsUrl,
      ),
    ),
  );
}

bool _exampleHasAudioAction(IpaExampleWord example) {
  return _trimmedOrNull(example.audioUrl) != null ||
      _trimmedOrNull(example.ttsUrl) != null ||
      _trimmedOrNull(example.word) != null;
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
