import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/shared/system_ui/app_system_ui_overlay.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';

/// Detail destinations inherit the branded AppBar theme.
AppBar nexLingoAppBar(
  BuildContext context, {
  Widget? title,
  Widget? leading,
  List<Widget>? actions,
  bool automaticallyImplyLeading = true,
  bool? centerTitle,
  double? toolbarHeight,
  double? leadingWidth,
  double? titleSpacing,
  EdgeInsetsGeometry? actionsPadding,
}) {
  final theme = Theme.of(context);
  final branded =
      (theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary) ==
      theme.colorScheme.primary;
  final hasBack =
      leading != null ||
      (automaticallyImplyLeading &&
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false));
  return AppBar(
    flexibleSpace: branded ? const NexLingoArtisticAppBarBackground() : null,
    foregroundColor: branded ? Colors.white : null,
    iconTheme: branded ? const IconThemeData(color: Colors.white) : null,
    actionsIconTheme: branded ? const IconThemeData(color: Colors.white) : null,
    titleTextStyle: branded
        ? (theme.appBarTheme.titleTextStyle ??
                  AppTypography.appBarTitle(Colors.white))
              .copyWith(color: Colors.white)
        : null,
    systemOverlayStyle: branded
        ? (theme.appBarTheme.systemOverlayStyle ??
                  AppSystemUiOverlay.statusBar())
              .copyWith(
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              )
        : null,
    leading: leading,
    automaticallyImplyLeading: automaticallyImplyLeading,
    actions:
        actions ??
        (hasBack
            ? [SizedBox(width: leadingWidth ?? AppMetrics.appBarHeight)]
            : null),
    actionsPadding: actionsPadding,
    toolbarHeight: toolbarHeight,
    leadingWidth: leadingWidth,
    titleSpacing: titleSpacing,
    centerTitle: centerTitle,
    title: title == null
        ? null
        : DefaultTextStyle.merge(
            textAlign: centerTitle == false
                ? TextAlign.start
                : TextAlign.center,
            child: title,
          ),
  );
}

/// Tab roots use a quiet surface header without an implied Back action.
AppBar nexLingoTabAppBar(
  BuildContext context, {
  required Widget title,
  List<Widget>? actions,
  double toolbarHeight = AppMetrics.appBarHeight,
}) {
  final colors = Theme.of(context).colorScheme;
  return AppBar(
    automaticallyImplyLeading: false,
    actions: actions,
    centerTitle: false,
    backgroundColor: colors.surface,
    foregroundColor: colors.onSurface,
    iconTheme: IconThemeData(color: colors.onSurface),
    actionsIconTheme: IconThemeData(color: colors.onSurface),
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    toolbarHeight: toolbarHeight,
    titleSpacing: AppSpacing.space4,
    titleTextStyle: Theme.of(
      context,
    ).textTheme.titleMedium?.merge(AppTypography.appBarTitle(colors.onSurface)),
    systemOverlayStyle: AppSystemUiOverlay.statusBar(
      backgroundColor: colors.surface,
    ),
    title: Align(
      alignment: AlignmentDirectional.centerStart,
      child: DefaultTextStyle.merge(textAlign: TextAlign.start, child: title),
    ),
  );
}
