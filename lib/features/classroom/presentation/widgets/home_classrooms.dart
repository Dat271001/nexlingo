import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/entities/classroom.dart';
import '../pages/classroom_pages.dart';
import 'classroom_widgets.dart';

final class HomeClassrooms extends StatelessWidget {
  const HomeClassrooms({
    this.result,
    this.loading = false,
    this.enabled = false,
    super.key,
  });

  final Result<ClassroomPage<StudentCourse>>? result;
  final bool loading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled && !loading && result == null) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final navy = dark ? colors.onSurface : const Color(0xFF172554);
    final blue = dark ? colors.primary : const Color(0xFF2E70DA);
    final subtitleColor = dark
        ? colors.onSurfaceVariant
        : const Color(0xFF475569);
    final radius = BorderRadius.circular(AppRadius.xLarge);

    void openDiscovery() => context.push(ClassroomLocations.explore);

    return ClassroomInteractionTheme(
      child: Padding(
        key: const Key('homeClassroomsSection'),
        padding: const EdgeInsets.only(top: AppSpacing.space5),
        child: NexLingoCard(
          key: const Key('homeClassroomCard'),
          level: NexLingoCardLevel.interactive,
          color: dark ? colors.surfaceContainerLow : Colors.white,
          borderRadius: radius,
          shadowColor: const Color(0xFF172554).withValues(alpha: .08),
          border: BorderSide(
            color: const Color(0xFF2E70DA).withValues(alpha: dark ? .24 : .14),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: openDiscovery,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final scale =
                          MediaQuery.textScalerOf(context).scale(14) / 14;
                      final showArt =
                          constraints.maxWidth >= 300 && scale <= 1.45;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (loading && result == null)
                                  const SizedBox(
                                    key: Key('homeClassroomFieldsLoading'),
                                    height: 0,
                                  ),
                                Text(
                                  context.l10n.homeCoursePromoTitle,
                                  key: const Key('homeClassroomsTitle'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: navy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space1),
                                Text(
                                  context.l10n.homeCoursePromoSubtitle,
                                  key: const Key('homeCoursePromoSubtitle'),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: subtitleColor,
                                    height: 1.38,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                FilledButton.tonalIcon(
                                  key: const Key('homeClassroomsSeeAll'),
                                  onPressed: openDiscovery,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(
                                      0xFF2E70DA,
                                    ).withValues(alpha: dark ? .22 : .10),
                                    foregroundColor: blue,
                                    minimumSize: const Size(0, 36),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.space3,
                                      vertical: AppSpacing.space1,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.medium,
                                      ),
                                    ),
                                    textStyle: theme.textTheme.labelLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  iconAlignment: IconAlignment.end,
                                  icon: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                  ),
                                  label: Text(context.l10n.homeCoursePromoCta),
                                ),
                              ],
                            ),
                          ),
                          if (showArt) ...[
                            const SizedBox(width: AppSpacing.space3),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadius.large,
                              ),
                              child: SizedBox(
                                width: 88,
                                height: 88,
                                child: Image.asset(
                                  'assets/images/home_classroom_london.png',
                                  fit: BoxFit.cover,
                                  alignment: Alignment.centerRight,
                                  excludeFromSemantics: true,
                                  errorBuilder: (_, _, _) => DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF2E70DA,
                                      ).withValues(alpha: .08),
                                    ),
                                    child: Icon(
                                      Icons.school_outlined,
                                      color: blue,
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
