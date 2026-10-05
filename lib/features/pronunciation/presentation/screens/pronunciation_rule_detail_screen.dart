import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_audio_button.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class PronunciationRuleDetailScreen extends StatelessWidget {
  const PronunciationRuleDetailScreen({
    required this.ruleId,
    this.repository,
    this.audioPlaybackRepository,
    super.key,
  });

  final int? ruleId;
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
        BlocProvider<PronunciationRuleDetailCubit>(
          create: (_) =>
              PronunciationRuleDetailCubit(repository: pronunciationRepository)
                ..load(ruleId ?? -1),
        ),
        BlocProvider<PronunciationPlaybackCubit>(
          create: (_) => PronunciationPlaybackCubit(
            pronunciationRepository: pronunciationRepository,
            playbackRepository: playbackRepository,
          ),
        ),
      ],
      child: _PronunciationRuleDetailView(ruleId: ruleId),
    );
  }
}

final class _PronunciationRuleDetailView extends StatelessWidget {
  const _PronunciationRuleDetailView({required this.ruleId});

  final int? ruleId;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: nexLingoAppBar(
        context,
        title: Text(l10n.pronunciationRuleDetailTitle),
      ),
      body: SafeArea(
        top: false,
        child:
            BlocBuilder<
              PronunciationRuleDetailCubit,
              PronunciationRuleDetailState
            >(
              builder: (context, state) {
                if (state.status == PronunciationRuleDetailStatus.initial ||
                    state.status == PronunciationRuleDetailStatus.loading) {
                  return AppLoadingIndicator(
                    key: const Key('pronunciationRuleDetailLoading'),
                    label: l10n.pronunciationRuleDetailTitle,
                  );
                }
                if (state.status ==
                    PronunciationRuleDetailStatus.invalidRoute) {
                  return AppEmptyState(
                    key: const Key('pronunciationRuleDetailInvalidRoute'),
                    icon: Icons.search_off_outlined,
                    title: l10n.pronunciationRuleInvalidRouteTitle,
                    message: l10n.errorUnexpected,
                  );
                }
                if (state.isError) {
                  return KeyedSubtree(
                    key: const Key('pronunciationRuleDetailError'),
                    child: AppErrorState(
                      title: l10n.pronunciationRuleDetailErrorTitle,
                      message: state.error?.message ?? l10n.errorUnexpected,
                      onRetry: () => context
                          .read<PronunciationRuleDetailCubit>()
                          .load(ruleId ?? -1),
                      retryLabel: l10n.tryAgain,
                      retryButtonKey: const Key(
                        'pronunciationRuleDetailRetryButton',
                      ),
                    ),
                  );
                }
                return _ReadyPronunciationRuleDetail(state: state);
              },
            ),
      ),
    );
  }
}

final class _ReadyPronunciationRuleDetail extends StatelessWidget {
  const _ReadyPronunciationRuleDetail({required this.state});

  final PronunciationRuleDetailState state;

  @override
  Widget build(BuildContext context) {
    final detail = state.detail;
    if (detail == null) {
      return AppErrorState(
        title: context.l10n.pronunciationRuleDetailErrorTitle,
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
                key: const Key('pronunciationRuleDetailScreen'),
                slivers: <Widget>[
                  SliverList.list(
                    children: <Widget>[
                      _PronunciationRuleDetailHeader(detail: detail),
                      if (_trimmedOrNull(detail.contentMarkdown) != null)
                        const SizedBox(height: AppSpacing.space5),
                      if (_trimmedOrNull(detail.contentMarkdown) != null)
                        _PronunciationRuleContent(
                          content: _trimmedOrNull(detail.contentMarkdown)!,
                        ),
                      if (detail.examples.isNotEmpty)
                        const SizedBox(height: AppSpacing.space6),
                      if (detail.examples.isNotEmpty)
                        _PronunciationRuleExamples(examples: detail.examples),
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

final class _PronunciationRuleDetailHeader extends StatelessWidget {
  const _PronunciationRuleDetailHeader({required this.detail});

  final PronunciationRuleDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final title = _localizedText(context, detail.title) ?? '#${detail.id}';
    final summary = _localizedText(context, detail.summary);

    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _RuleCategoryChip(label: _categoryLabel(context, detail.category)),
            const SizedBox(height: AppSpacing.space3),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (summary != null) ...<Widget>[
              const SizedBox(height: AppSpacing.space2),
              Text(
                summary,
                style: theme.textTheme.bodyLarge?.copyWith(color: colors.body),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _PronunciationRuleContent extends StatelessWidget {
  const _PronunciationRuleContent({required this.content});

  static final RegExp _latexRightArrow = RegExp(r'\$\s*\\rightarrow\s*\$');

  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    return MarkdownBody(
      key: const Key('pronunciationRuleDetailContent'),
      data: content.replaceAll(_latexRightArrow, '\u2192'),
      softLineBreak: true,
      imageBuilder: (uri, title, alt) {
        if (uri.scheme == 'http' || uri.scheme == 'https') {
          return AppNetworkImage(
            url: uri.toString(),
            fit: BoxFit.contain,
            semanticLabel: alt,
          );
        }
        // Delegate local/resource/data images to the package's original builder.
        return Semantics(
          image: true,
          label: alt,
          child: MarkdownBody(data: '![](<$uri>)'),
        );
      },
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        p: theme.textTheme.bodyLarge?.copyWith(color: colors.body, height: 1.5),
        h1: theme.textTheme.titleLarge?.copyWith(
          color: colors.title,
          fontWeight: FontWeight.w700,
        ),
        h2: theme.textTheme.titleMedium?.copyWith(
          color: colors.title,
          fontWeight: FontWeight.w700,
        ),
        h3: theme.textTheme.titleMedium?.copyWith(
          color: colors.title,
          fontWeight: FontWeight.w700,
        ),
        strong: TextStyle(color: colors.title, fontWeight: FontWeight.w700),
        code: TextStyle(
          color: colors.title,
          backgroundColor: colors.surfaceMuted,
        ),
        blockSpacing: AppSpacing.space3,
        listIndent: AppSpacing.space5,
      ),
    );
  }
}

final class _PronunciationRuleExamples extends StatelessWidget {
  const _PronunciationRuleExamples({required this.examples});

  final List<PronunciationRuleExample> examples;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = _exampleCardHeight(
          context,
          examples: examples,
          width: constraints.maxWidth,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppSectionHeader(
              title: context.l10n.pronunciationRuleExamplesTitle,
            ),
            const SizedBox(height: AppSpacing.space3),
            for (
              var index = 0;
              index < examples.length;
              index += 1
            ) ...<Widget>[
              SizedBox(
                height: cardHeight,
                child: _PronunciationRuleExampleTile(
                  key: Key('pronunciationRuleExample-$index'),
                  example: examples[index],
                  index: index,
                ),
              ),
              if (index != examples.length - 1)
                const SizedBox(height: AppSpacing.space3),
            ],
          ],
        );
      },
    );
  }
}

final class _PronunciationRuleExampleTile extends StatelessWidget {
  const _PronunciationRuleExampleTile({
    required this.example,
    required this.index,
    super.key,
  });

  final PronunciationRuleExample example;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final word = _trimmedOrNull(example.word);
    final ipa = _trimmedOrNull(example.ipa);
    final meaning = _trimmedOrNull(example.meaning);
    final audioUrl = _trimmedOrNull(example.audioUrl);
    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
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
                Expanded(
                  child: word == null
                      ? const SizedBox.shrink()
                      : Text(
                          word,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.title,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                if (audioUrl != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.space2),
                  IpaAudioButton(
                    key: Key('pronunciationRuleExampleAudio-$index'),
                    iconOnly: true,
                    label: context.l10n.ipaAudioPlayExample,
                    onPressed: () =>
                        _playExampleAudio(context, example, index, audioUrl),
                  ),
                ],
              ],
            ),
            if (ipa != null) ...<Widget>[
              if (word != null || audioUrl != null)
                const SizedBox(height: AppSpacing.space1),
              Text(
                ipa,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.body,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (meaning != null) ...<Widget>[
              if (word != null || ipa != null || audioUrl != null)
                const SizedBox(height: AppSpacing.space2),
              Text(
                meaning,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

double _exampleCardHeight(
  BuildContext context, {
  required Iterable<PronunciationRuleExample> examples,
  required double width,
}) {
  final theme = Theme.of(context);
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.localeOf(context),
  );
  final contentWidth = width - AppSpacing.space4 * 2;
  var height = AppMetrics.touchTarget;
  for (final example in examples) {
    final word = _trimmedOrNull(example.word);
    final ipa = _trimmedOrNull(example.ipa);
    final meaning = _trimmedOrNull(example.meaning);
    final hasAudio = _trimmedOrNull(example.audioUrl) != null;
    var contentHeight = hasAudio ? AppMetrics.touchTarget : 0.0;
    if (word != null) {
      painter.text = TextSpan(
        text: word,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      );
      painter.layout(
        maxWidth: math.max(
          1.0,
          contentWidth -
              (hasAudio ? AppMetrics.touchTarget + AppSpacing.space2 : 0.0),
        ),
      );
      contentHeight = math.max(contentHeight, painter.height);
    }
    if (ipa != null) {
      painter.text = TextSpan(
        text: ipa,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      );
      painter.layout(maxWidth: math.max(1.0, contentWidth));
      if (contentHeight > 0) contentHeight += AppSpacing.space1;
      contentHeight += painter.height;
    }
    if (meaning != null) {
      painter.text = TextSpan(text: meaning, style: theme.textTheme.bodyMedium);
      painter.layout(maxWidth: math.max(1.0, contentWidth));
      if (contentHeight > 0) contentHeight += AppSpacing.space2;
      contentHeight += painter.height;
    }
    height = math.max(height, AppSpacing.space4 * 2 + contentHeight);
  }
  painter.dispose();
  return height.ceilToDouble();
}

final class _RuleCategoryChip extends StatelessWidget {
  const _RuleCategoryChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.info.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colors.info,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

void _playExampleAudio(
  BuildContext context,
  PronunciationRuleExample example,
  int index,
  String audioUrl,
) {
  unawaited(
    context.read<PronunciationPlaybackCubit>().play(
      'rule-example-$index',
      PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.exampleWord,
        text: _trimmedOrNull(example.word),
        directUrl: audioUrl,
      ),
    ),
  );
}

String _categoryLabel(
  BuildContext context,
  PronunciationRuleCategoryValue category,
) {
  return switch (category.backendValue) {
    'WORD_STRESS' => context.l10n.pronunciationRuleCategoryWordStress,
    'LINKING_SOUNDS' => context.l10n.pronunciationRuleCategoryLinkingSounds,
    'ENDING_SOUNDS' => context.l10n.pronunciationRuleCategoryEndingSounds,
    'CONSONANT_CLUSTERS' =>
      context.l10n.pronunciationRuleCategoryConsonantClusters,
    'INTONATION' => context.l10n.pronunciationRuleCategoryIntonation,
    _ => context.l10n.pronunciationRuleCategoryOther,
  };
}

String? _localizedText(BuildContext context, BackendLocalizedText? text) {
  final value = text?.resolve(Localizations.localeOf(context).languageCode);
  return _trimmedOrNull(value);
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
