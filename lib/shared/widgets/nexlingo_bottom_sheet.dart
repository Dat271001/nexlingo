import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';

/// Shared modal chrome; feature content keeps its own scrolling and draft state.
Future<T?> showNexLingoBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) => showModalBottomSheet<T>(
  context: context,
  sheetAnimationStyle: AppMotion.sheetStyle(context),
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
  builder: builder,
);
