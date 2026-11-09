import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/roadmap/presentation/widgets/roadmap_module_card.dart';

final class RoadmapSummary extends StatelessWidget {
  const RoadmapSummary({required this.progress, super.key});
  final RoadmapProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final l = context.l10n;
    final level = progress.cefrLevel?.trim();
    final percent = roadmapDisplayPercent(progress.percentCompleted);
    final dark = theme.brightness == Brightness.dark;
    final skyTop = dark ? AppColors.darkSurfaceRaised : AppColors.blue10;
    final skyBottom = dark
        ? AppColors.darkPrimarySurface
        : colors.primaryContainer;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    final nextModule = progress.nextSuggestedModule?.trim();
    final hasNextObjective = nextModule != null && nextModule.isNotEmpty;
    final completedModules = progress.completedModules;
    final totalModules = progress.totalModules;
    final hasModuleCount =
        completedModules != null &&
        totalModules != null &&
        completedModules >= 0 &&
        totalModules > 0;
    final borderRadius = BorderRadius.circular(AppRadius.x2Large);

    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(
            color: colors.primary.withValues(alpha: dark ? .28 : .14),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [skyTop, skyBottom],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AspectRatio(
                  aspectRatio: 2.8,
                  child: Opacity(
                    opacity: dark ? .22 : .42,
                    child: Image.asset(
                      'assets/images/roadmap_mountains.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      cacheWidth: 1400,
                      excludeFromSemantics: true,
                      color: dark ? skyBottom.withValues(alpha: .7) : null,
                      colorBlendMode: dark ? BlendMode.srcATop : null,
                      errorBuilder: (_, _, _) => const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _ExpeditionMountainPainter(
                          dark: dark,
                          navy: dark ? AppColors.blue90 : AppColors.textPrimary,
                          primary: colors.primary,
                          ridgeSoft: dark
                              ? AppColors.blue80.withValues(alpha: .35)
                              : AppColors.blue40.withValues(alpha: .55),
                          summitAccent: AppColors.accent,
                          progressFraction: ((percent ?? 0) / 100).clamp(0, 1),
                          hasProgress: percent != null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          skyTop.withValues(alpha: largeText ? .94 : .86),
                          skyBottom.withValues(alpha: largeText ? .9 : .18),
                        ],
                        stops: const [.42, .92],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          skyBottom.withValues(alpha: 0),
                          skyBottom.withValues(alpha: .92),
                        ],
                        stops: const [.56, .95],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: largeText ? 1 : .74,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface.withValues(
                                alpha: dark ? .55 : .82,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: .16),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ExcludeSemantics(
                                  child: Icon(
                                    Icons.terrain_rounded,
                                    size: 13,
                                    color: colors.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.space1),
                                Flexible(
                                  child: Text(
                                    l.roadmapExpeditionBadge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: .4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if ((level != null && level.isNotEmpty) ||
                              hasModuleCount) ...[
                            const SizedBox(height: AppSpacing.space1 + 2),
                            Wrap(
                              spacing: AppSpacing.space2,
                              runSpacing: AppSpacing.space1,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (level != null && level.isNotEmpty)
                                  Text(
                                    l.roadmapLevel(level),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: appColors.title,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                if (hasModuleCount)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.space2,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primary.withValues(
                                        alpha: dark ? .24 : .10,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      l.roadmapModulesProgress(
                                        completedModules,
                                        totalModules,
                                      ),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: colors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            hasNextObjective
                                ? l.roadmapNextObjective(nextModule)
                                : l.roadmapLevelDescription,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: hasNextObjective
                                  ? appColors.body
                                  : colors.onSurfaceVariant,
                              fontWeight: hasNextObjective
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (percent != null) ...[
                      const SizedBox(height: AppSpacing.space3),
                      Row(
                        key: const Key('roadmapSummaryProgress'),
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: percent / 100,
                              minHeight: 8,
                              backgroundColor: colors.surface.withValues(
                                alpha: dark ? .45 : .78,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              semanticsLabel: l.roadmapOverallProgress,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space3),
                          Text(
                            '${percent.toStringAsFixed(percent == percent.roundToDouble() ? 0 : 1)}%',
                            key: const Key('roadmapOverallPercent'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ExpeditionMountainPainter extends CustomPainter {
  const _ExpeditionMountainPainter({
    required this.dark,
    required this.navy,
    required this.primary,
    required this.ridgeSoft,
    required this.summitAccent,
    required this.progressFraction,
    required this.hasProgress,
  });

  final bool dark;
  final Color navy;
  final Color primary;
  final Color ridgeSoft;
  final Color summitAccent;
  final double progressFraction;
  final bool hasProgress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    // Distant atmospheric ridge
    final distantPath = Path()
      ..moveTo(w * .34, h)
      ..lineTo(w * .52, h * .46)
      ..lineTo(w * .65, h * .62)
      ..lineTo(w * .80, h * .24)
      ..lineTo(w * .94, h * .48)
      ..lineTo(w, h * .38)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(distantPath, Paint()..color = ridgeSoft);

    // Midground Signature Blue ridge
    final midPath = Path()
      ..moveTo(w * .48, h)
      ..lineTo(w * .66, h * .50)
      ..lineTo(w * .75, h * .64)
      ..lineTo(w * .88, h * .20)
      ..lineTo(w, h * .52)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      midPath,
      Paint()..color = primary.withValues(alpha: dark ? .30 : .22),
    );

    // Hero summit peak (Navy silhouette on right)
    final summitPeak = Offset(w * .88, h * .20);
    final foregroundPeak = Path()
      ..moveTo(w * .62, h)
      ..lineTo(summitPeak.dx, summitPeak.dy)
      ..lineTo(w * 1.03, h * .76)
      ..lineTo(w * 1.03, h)
      ..close();
    canvas.drawPath(
      foregroundPeak,
      Paint()..color = navy.withValues(alpha: dark ? .48 : .18),
    );

    // Subtle snow cap facet on the summit peak
    final snowCap = Path()
      ..moveTo(summitPeak.dx, summitPeak.dy)
      ..lineTo(w * .835, h * .36)
      ..lineTo(w * .868, h * .34)
      ..lineTo(w * .892, h * .38)
      ..lineTo(w * .922, h * .33)
      ..close();
    canvas.drawPath(
      snowCap,
      Paint()..color = Colors.white.withValues(alpha: dark ? .28 : .72),
    );

    // Winding ascent path from basecamp up to summit peak
    final trail = Path()
      ..moveTo(w * .64, h * .92)
      ..cubicTo(w * .72, h * .80, w * .69, h * .66, w * .77, h * .56)
      ..cubicTo(
        w * .84,
        h * .47,
        w * .81,
        h * .33,
        summitPeak.dx,
        summitPeak.dy + 3,
      );

    final dashedPaint = Paint()
      ..color = Colors.white.withValues(alpha: dark ? .35 : .78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (final metric in trail.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), dashedPaint);
        distance += 10;
      }
      if (hasProgress && progressFraction > 0) {
        final activeLength = metric.length * progressFraction;
        canvas.drawPath(
          metric.extractPath(0, activeLength),
          Paint()
            ..color = primary.withValues(alpha: dark ? .9 : .85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Summit flag pole & pennant
    final poleTop = Offset(summitPeak.dx, summitPeak.dy - 14);
    canvas.drawLine(
      summitPeak,
      poleTop,
      Paint()
        ..color = dark ? Colors.white70 : navy.withValues(alpha: .75)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
    final flag = Path()
      ..moveTo(poleTop.dx, poleTop.dy)
      ..lineTo(poleTop.dx + 11, poleTop.dy + 4)
      ..lineTo(poleTop.dx, poleTop.dy + 8)
      ..close();
    canvas.drawPath(flag, Paint()..color = summitAccent);
  }

  @override
  bool shouldRepaint(covariant _ExpeditionMountainPainter oldDelegate) =>
      oldDelegate.dark != dark ||
      oldDelegate.navy != navy ||
      oldDelegate.primary != primary ||
      oldDelegate.ridgeSoft != ridgeSoft ||
      oldDelegate.summitAccent != summitAccent ||
      oldDelegate.progressFraction != progressFraction ||
      oldDelegate.hasProgress != hasProgress;
}
