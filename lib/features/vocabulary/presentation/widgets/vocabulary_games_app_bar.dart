import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

AppBar vocabularyGamesAppBar(
  BuildContext context,
  String title, {
  Widget? action,
}) {
  final theme = Theme.of(context);
  final style =
      theme.appBarTheme.titleTextStyle ??
      AppTypography.appBarTitle(theme.colorScheme.onPrimary);
  final media = MediaQuery.of(context);
  // Reserve Back even on direct entry so the same title keeps stable geometry.
  final titleWidth = math.max(
    1.0,
    media.size.width -
        media.padding.horizontal -
        AppMetrics.appBarHeight * 2 -
        AppSpacing.space4 * 2,
  );
  final painter = TextPainter(
    text: TextSpan(text: title, style: style),
    textDirection: Directionality.of(context),
    textScaler: media.textScaler,
    locale: Localizations.localeOf(context),
  )..layout(maxWidth: titleWidth);
  final height = math.max(
    AppMetrics.appBarHeight,
    painter.height + AppSpacing.space4,
  );
  final lines = painter.computeLineMetrics().length;
  painter.dispose();
  return nexLingoAppBar(
    context,
    toolbarHeight: height,
    leadingWidth: AppMetrics.appBarHeight,
    titleSpacing: AppSpacing.space4,
    title: Text(
      title,
      textScaler: media.textScaler,
      softWrap: true,
      maxLines: lines,
      overflow: TextOverflow.visible,
    ),
    actionsPadding: EdgeInsets.zero,
    actions: action == null ? null : [action],
  );
}
