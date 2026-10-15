import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../../domain/entities/custom_scenario.dart';

final class ScenarioLengthFormatter extends TextInputFormatter {
  ScenarioLengthFormatter(this.limit, this.onExceeded)
    : _limiter = LengthLimitingTextInputFormatter(
        limit,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
      );
  final int limit;
  final VoidCallback onExceeded;
  final LengthLimitingTextInputFormatter _limiter;
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.characters.length > limit) onExceeded();
    return _limiter.formatEditUpdate(oldValue, newValue);
  }
}

final class ScenarioLevelPicker extends StatefulWidget {
  const ScenarioLevelPicker({
    required this.value,
    required this.onSelected,
    this.enabled = true,
    this.loading = false,
    super.key,
  });
  final String? value;
  final ValueChanged<String> onSelected;
  final bool enabled, loading;
  @override
  State<ScenarioLevelPicker> createState() => _ScenarioLevelPickerState();
}

final class _ScenarioLevelPickerState extends State<ScenarioLevelPicker> {
  final _anchor = GlobalKey();
  bool _open = false;
  Future<void> _show() async {
    if (_open || !widget.enabled) return;
    _open = true;
    // Keep the keyboard geometry stable while the anchored menu is open.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final box = _anchor.currentContext!.findRenderObject()! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final contentTop =
        MediaQuery.paddingOf(context).top +
        (Scaffold.maybeOf(context)?.widget.appBar?.preferredSize.height ?? 0);
    final l = context.l10n;
    final options = ['profile', ...ScenarioDraft.levels];
    final selected = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => LayoutBuilder(
        builder: (context, constraints) {
          final media = MediaQuery.of(context);
          const gap = AppSpacing.space2;
          final bottom =
              constraints.maxHeight -
              media.padding.bottom -
              media.viewInsets.bottom;
          final below = math.max(0.0, bottom - rect.bottom - gap);
          final above = math.max(0.0, rect.top - contentTop - gap);
          final rowHeight = math.max(48.0, media.textScaler.scale(20) + 24);
          final desired = rowHeight * options.length;
          final useBelow = below >= desired || below >= above;
          final height = math.min(desired, useBelow ? below : above);
          return Stack(
            children: [
              Positioned(
                left: rect.left,
                top: useBelow ? rect.bottom + gap : rect.top - gap - height,
                width: rect.width,
                height: height,
                child: Material(
                  key: const Key('scenarioLevelMenu'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  color: Theme.of(context).colorScheme.surface,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (final value in options)
                        ListTile(
                          key: ValueKey('scenarioLevel-$value'),
                          selected:
                              widget.value == value ||
                              (widget.value == null && value == 'profile'),
                          title: Text(
                            value == 'profile' ? l.scenarioProfileLevel : value,
                          ),
                          onTap: () => Navigator.of(context).pop(value),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    _open = false;
    if (mounted && selected != null) widget.onSelected(selected);
  }

  @override
  Widget build(BuildContext context) => Column(
    key: _anchor,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.l10n.scenarioLevel,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: AppSpacing.space2),
      InkWell(
        key: const Key('scenarioLevelPicker'),
        onTap: widget.enabled ? _show : null,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: InputDecorator(
          decoration: InputDecoration(
            enabled: widget.enabled,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space3,
              vertical: AppSpacing.space3,
            ),
            suffixIcon: widget.loading
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.expand_more),
          ),
          child: Text(widget.value ?? context.l10n.scenarioProfileLevel),
        ),
      ),
    ],
  );
}
