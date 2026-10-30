import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_mastery_summary_card.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class IpaMasteryScreen extends StatelessWidget {
  const IpaMasteryScreen({this.repository, super.key});

  final PronunciationLearningRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IpaMasteryCubit>(
      create: (_) => IpaMasteryCubit(
        repository: repository ?? getIt<PronunciationLearningRepository>(),
      )..load(),
      child: const _IpaMasteryView(),
    );
  }
}

final class _IpaMasteryView extends StatelessWidget {
  const _IpaMasteryView();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: nexLingoAppBar(context, title: Text(l10n.ipaMasteryTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<IpaMasteryCubit, IpaMasteryState>(
          builder: (context, state) {
            return switch (state.status) {
              IpaMasteryStatus.initial ||
              IpaMasteryStatus.loading => SingleChildScrollView(
                key: const Key('ipaMasteryLoading'),
                padding: ContentConstraints.pagePadding(
                  MediaQuery.sizeOf(context).width,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ContentConstraints.pageMaxWidth,
                    ),
                    child: const IpaMasterySkeleton(),
                  ),
                ),
              ),
              IpaMasteryStatus.failure => KeyedSubtree(
                key: const Key('ipaMasteryFailure'),
                child: AppErrorState(
                  title: l10n.ipaMasteryErrorTitle,
                  message: state.failure?.message ?? l10n.errorUnexpected,
                  onRetry: context.read<IpaMasteryCubit>().retry,
                  retryLabel: l10n.tryAgain,
                  retryButtonKey: const Key('ipaMasteryRetryButton'),
                ),
              ),
              IpaMasteryStatus.ready => _ReadyIpaMastery(
                mastery: state.mastery,
              ),
            };
          },
        ),
      ),
    );
  }
}

final class _ReadyIpaMastery extends StatelessWidget {
  const _ReadyIpaMastery({required this.mastery});

  final IpaMasterySummary? mastery;

  @override
  Widget build(BuildContext context) {
    final summary =
        mastery ?? const IpaMasterySummary(phonemes: <IpaPhonemeMastery>[]);

    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: CustomScrollView(
              key: const Key('ipaMasteryScreen'),
              slivers: <Widget>[
                SliverPadding(
                  padding: ContentConstraints.pagePadding(info.width),
                  sliver: SliverList.list(
                    children: <Widget>[
                      IpaMasterySummaryCard(summary: summary),
                      if (summary.phonemes.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.space6),
                        Semantics(
                          header: true,
                          child: Text(
                            context.l10n.ipaMasteryPhonemeDetails,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        for (final phoneme in summary.phonemes) ...<Widget>[
                          _IpaMasteryRow(phoneme: phoneme),
                          const SizedBox(height: AppSpacing.space3),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _IpaMasteryRow extends StatelessWidget {
  const _IpaMasteryRow({required this.phoneme});

  final IpaPhonemeMastery phoneme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final name = phoneme.name?.resolve(locale.languageCode)?.trim();
    final statusStyle = switch (phoneme.status.backendValue) {
      'MASTERED' => (
        icon: Icons.check_circle_outline_rounded,
        color: colors.success,
        surface: colors.successSurface,
      ),
      'LEARNING' => (
        icon: Icons.menu_book_rounded,
        color: colors.link,
        surface: colors.primarySubtle,
      ),
      'NEEDS_PRACTICE' => (
        icon: Icons.refresh_rounded,
        color: colors.warning,
        surface: colors.warningSurface,
      ),
      _ => (
        icon: Icons.radio_button_unchecked_rounded,
        color: colors.muted,
        surface: colors.surfaceMuted,
      ),
    };
    final metrics = <({String label, IconData icon})>[
      if (phoneme.averageScore != null)
        (
          label: l10n.ipaMasteryAverageScore(
            _formatNumber(phoneme.averageScore!),
          ),
          icon: Icons.insights_rounded,
        ),
      if (phoneme.maxScore != null)
        (
          label: l10n.ipaMasteryMaxScore(_formatNumber(phoneme.maxScore!)),
          icon: Icons.emoji_events_outlined,
        ),
      if (phoneme.practiceCount != null)
        (
          label: l10n.ipaMasteryPracticeCount(phoneme.practiceCount!),
          icon: Icons.mic_none_rounded,
        ),
    ];

    return Semantics(
      button: true,
      label: '${l10n.ipaMasteryOpenDetail} ${phoneme.symbol}',
      child: NexLingoCard(
        child: InkWell(
          key: Key('ipaMasteryRow-${phoneme.id}'),
          borderRadius: BorderRadius.circular(AppRadius.large),
          onTap: () async {
            final cubit = context.read<IpaMasteryCubit>();
            await context.push<void>(
              AppRoutes.pronunciationIpaDetail(phoneme.id),
            );
            if (context.mounted) await cubit.load();
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Row(
                      children: <Widget>[
                        Container(
                          constraints: BoxConstraints(
                            minWidth: AppMetrics.touchTarget,
                            minHeight: AppMetrics.touchTarget,
                            maxWidth: math.max(
                              AppMetrics.touchTarget,
                              constraints.maxWidth / 3,
                            ),
                          ),
                          padding: const EdgeInsets.all(AppSpacing.space3),
                          decoration: BoxDecoration(
                            color: statusStyle.surface,
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium,
                            ),
                          ),
                          child: Text(
                            phoneme.symbol,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: statusStyle.color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (name != null && name.isNotEmpty) ...<Widget>[
                                Text(
                                  name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colors.title,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space1),
                              ],
                              _StatusBadge(
                                label: _statusLabel(context, phoneme),
                                icon: statusStyle.icon,
                                color: statusStyle.color,
                                surface: statusStyle.surface,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: AppMetrics.iconSmall,
                          color: colors.muted,
                        ),
                      ],
                    );
                  },
                ),
                if (metrics.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.space3),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.space3),
                  Wrap(
                    spacing: AppSpacing.space4,
                    runSpacing: AppSpacing.space2,
                    children: <Widget>[
                      for (final metric in metrics)
                        _MasteryMetric(label: metric.label, icon: metric.icon),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.icon,
    required this.color,
    required this.surface,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space2,
          vertical: AppSpacing.space1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(icon, size: AppSpacing.space4, color: color),
            ),
            const SizedBox(width: AppSpacing.space1),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _MasteryMetric extends StatelessWidget {
  const _MasteryMetric({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Icon(icon, size: AppSpacing.space4, color: colors.link),
        ),
        const SizedBox(width: AppSpacing.space1),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.body,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

String _statusLabel(BuildContext context, IpaPhonemeMastery phoneme) {
  return switch (phoneme.status.backendValue) {
    'MASTERED' => context.l10n.ipaMasteryMastered,
    'LEARNING' => context.l10n.ipaMasteryLearning,
    'NEEDS_PRACTICE' => context.l10n.ipaMasteryNeedsPractice,
    'UNLEARNED' => context.l10n.ipaMasteryUnlearned,
    _ => context.l10n.ipaMasteryUnknownStatus,
  };
}

String _formatNumber(num value) {
  final normalized = value.toDouble();
  if (normalized == normalized.truncateToDouble()) {
    return normalized.toStringAsFixed(0);
  }
  return value.toString();
}
