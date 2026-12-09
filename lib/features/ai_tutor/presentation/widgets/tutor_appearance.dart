import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/shared/system_ui/app_system_ui_overlay.dart';

extension TutorAppearance on ColorScheme {
  Color get tutorCanvas => brightness == Brightness.light
      ? AppColors.appBackground
      : AppColors.darkBackground;
  Color get tutorPaper => surface;
  Color get tutorAccent => primary;
  Color get tutorBubble => brightness == Brightness.light
      ? AppColors.blue20
      : AppColors.darkPrimarySurface;
  Color get tutorBubbleInk =>
      brightness == Brightness.light ? AppColors.neutral900 : onSurface;
  Color get tutorWash =>
      Color.alphaBlend(tutorAccent.withValues(alpha: .09), tutorPaper);
  Color get tutorEdge =>
      Color.alphaBlend(onSurface.withValues(alpha: .14), tutorPaper);
  LinearGradient get tutorBackdrop => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.alphaBlend(primary.withValues(alpha: .25), tutorCanvas),
      Color.alphaBlend(secondary.withValues(alpha: .12), tutorCanvas),
      Color.alphaBlend(primary.withValues(alpha: .035), tutorCanvas),
      Color.alphaBlend(secondary.withValues(alpha: .10), tutorCanvas),
      Color.alphaBlend(primary.withValues(alpha: .20), tutorCanvas),
    ],
    stops: const [0, .28, .55, .80, 1],
  );
}

AppBar tutorAppBar(
  BuildContext context, {
  required Widget title,
  Widget? leading,
  required List<Widget> actions,
}) {
  final theme = Theme.of(context), colors = theme.colorScheme;
  return AppBar(
    elevation: 0,
    scrolledUnderElevation: 0,
    shadowColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    backgroundColor: Colors.transparent,
    foregroundColor: colors.onSurface,
    iconTheme: IconThemeData(color: colors.onSurfaceVariant, size: 21),
    actionsIconTheme: IconThemeData(color: colors.onSurfaceVariant, size: 21),
    titleTextStyle: theme.textTheme.titleMedium?.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w600,
    ),
    systemOverlayStyle: AppSystemUiOverlay.statusBar(
      backgroundColor: colors.tutorCanvas,
    ),
    centerTitle: true,
    titleSpacing: 0,
    leading: leading,
    title: title,
    actions: actions,
  );
}
