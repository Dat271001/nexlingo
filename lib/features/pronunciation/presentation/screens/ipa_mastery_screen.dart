import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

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
      appBar: AppBar(title: Text(l10n.ipaMasteryTitle)),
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
                child: NexLingoSkeleton(label: l10n.ipaMasteryTitle),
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
                      const _IpaMasteryHeader(),
                      const SizedBox(height: AppSpacing.space6),
                      _SummaryGrid(summary: summary),
                      if (summary.phonemes.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.space6),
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

final class _IpaMasteryHeader extends StatelessWidget {
  const _IpaMasteryHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.ipaMasteryTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.title,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          l10n.ipaMasterySubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

final class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final IpaMasterySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <({String label, String value})>[
      if (summary.totalPhonemes != null)
        (
          label: l10n.ipaMasteryTotalPhonemes,
          value: _formatNumber(summary.totalPhonemes!),
        ),
      if (summary.masteredCount != null)
        (
          label: l10n.ipaMasteryMastered,
          value: _formatNumber(summary.masteredCount!),
        ),
      if (summary.learningCount != null)
        (
          label: l10n.ipaMasteryLearning,
          value: _formatNumber(summary.learningCount!),
        ),
      if (summary.needsPracticeCount != null)
        (
          label: l10n.ipaMasteryNeedsPractice,
          value: _formatNumber(summary.needsPracticeCount!),
        ),
      if (summary.unlearnedCount != null)
        (
          label: l10n.ipaMasteryUnlearned,
          value: _formatNumber(summary.unlearnedCount!),
        ),
      if (summary.overallMasteryPercent != null)
        (
          label: l10n.ipaMasteryOverallPercent,
          value: '${_formatNumber(summary.overallMasteryPercent!)}%',
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler = MediaQuery.textScalerOf(context);
        final columns = constraints.maxWidth >= 840
            ? 3
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.space3,
            mainAxisSpacing: AppSpacing.space3,
            mainAxisExtent: textScaler.scale(96).clamp(96.0, 144.0),
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return _SummaryTile(label: item.label, value: item.value);
          },
        );
      },
    );
  }
}

final class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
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
    final name = phoneme.name?.resolve(locale.languageCode);
    final metrics = <String>[
      if (phoneme.averageScore != null)
        l10n.ipaMasteryAverageScore(_formatNumber(phoneme.averageScore!)),
      if (phoneme.maxScore != null)
        l10n.ipaMasteryMaxScore(_formatNumber(phoneme.maxScore!)),
      if (phoneme.practiceCount != null)
        l10n.ipaMasteryPracticeCount(phoneme.practiceCount!),
    ];

    return Semantics(
      button: true,
      label: '${l10n.ipaMasteryOpenDetail} ${phoneme.symbol}',
      child: Material(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: InkWell(
          key: Key('ipaMasteryRow-${phoneme.id}'),
          borderRadius: BorderRadius.circular(AppRadius.medium),
          onTap: () async {
            final cubit = context.read<IpaMasteryCubit>();
            await context.push<void>(
              AppRoutes.pronunciationIpaDetail(phoneme.id),
            );
            if (context.mounted) await cubit.load();
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: AppSpacing.space3,
                        runSpacing: AppSpacing.space1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            phoneme.symbol,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.title,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          _StatusBadge(label: _statusLabel(context, phoneme)),
                        ],
                      ),
                      if (name != null && name.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.body,
                          ),
                        ),
                      ],
                      if (metrics.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.space3),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          children: <Widget>[
                            for (final metric in metrics)
                              _MetricChip(label: metric),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Icon(Icons.chevron_right_rounded, color: colors.link),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.body,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

final class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();

    return Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(
        color: colors.muted,
        fontWeight: FontWeight.w600,
      ),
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
