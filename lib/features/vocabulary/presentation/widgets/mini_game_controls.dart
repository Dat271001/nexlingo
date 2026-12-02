import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

final class MiniGameBackspace extends StatelessWidget {
  const MiniGameBackspace({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.miniGameBackspace,
    onPressed: onPressed,
    icon: const Icon(Icons.backspace_outlined, size: 20),
  );
}

/// Press transforms stay local to the touched control, never the game owner.
final class MiniGamePress extends StatefulWidget {
  const MiniGamePress({required this.child, required this.enabled, super.key});
  final Widget child;
  final bool enabled;
  @override
  State<MiniGamePress> createState() => _MiniGamePressState();
}

final class _MiniGamePressState extends State<MiniGamePress> {
  bool _pressed = false;
  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled ? (_) => _press(true) : null,
    onPointerUp: (_) => _press(false),
    onPointerCancel: (_) => _press(false),
    child: AnimatedScale(
      scale:
          _pressed && widget.enabled && !MediaQuery.disableAnimationsOf(context)
          ? AppMetrics.gameCardPressedScale
          : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMetrics.stateChange,
      child: widget.child,
    ),
  );
}

final class MiniGameChoice extends StatelessWidget {
  const MiniGameChoice({
    required this.controlKey,
    required this.text,
    required this.onTap,
    this.selected = false,
    this.correct = false,
    this.wrong = false,
    this.matched = false,
    this.ordinal,
    this.imageUrl,
    super.key,
  });
  final Key controlKey;
  final String text;
  final VoidCallback? onTap;
  final bool selected, correct, wrong, matched;
  final int? ordinal;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final success =
        theme.extension<AppColorScheme>()?.success ?? colors.primary;
    final good = correct || matched;
    final accent = wrong
        ? colors.error
        : good
        ? success
        : colors.primary;
    final marked = wrong || good || selected;
    final status = wrong
        ? context.l10n.vocabIncorrect
        : matched
        ? context.l10n.vocabMatched
        : good
        ? context.l10n.vocabCorrect
        : null;
    final radius = BorderRadius.circular(AppRadius.large);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: MiniGamePress(
        enabled: onTap != null,
        child: Semantics(
          button: true,
          enabled: onTap != null,
          selected: selected,
          label: status == null ? text : '$text, $status',
          excludeSemantics: true,
          onTap: onTap,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: good ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMetrics.stateChange,
            builder: (context, value, child) => Transform.scale(
              scale: MediaQuery.disableAnimationsOf(context)
                  ? 1
                  : 1 + .015 * math.sin(value * math.pi),
              child: child,
            ),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMetrics.stateChange,
              decoration: BoxDecoration(
                color: marked
                    ? Color.alphaBlend(
                        accent.withValues(alpha: .09),
                        colors.surface,
                      )
                    : colors.surface,
                border: Border.all(
                  color: marked ? accent : colors.outlineVariant,
                ),
                borderRadius: radius,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: controlKey,
                  onTap: onTap,
                  borderRadius: radius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppMetrics.buttonHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space3),
                      child: Row(
                        children: [
                          if (imageUrl?.isNotEmpty == true) ...[
                            AppNetworkImage(
                              url: imageUrl,
                              width: 48,
                              height: 48,
                              borderRadius: BorderRadius.circular(
                                AppRadius.small,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                          ] else if (ordinal != null) ...[
                            SizedBox.square(
                              dimension: AppSpacing.space8,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.small,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '${ordinal! + 1}',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space3),
                          ],
                          Expanded(
                            child: Text(
                              text,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space2),
                          SizedBox.square(
                            dimension: AppMetrics.iconSmall,
                            child: marked
                                ? Icon(
                                    wrong
                                        ? Icons.close
                                        : good
                                        ? Icons.check
                                        : Icons.radio_button_checked,
                                    color: accent,
                                    size: AppMetrics.iconSmall,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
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

final class MiniGameAudioControl extends StatefulWidget {
  const MiniGameAudioControl({
    this.onReplay,
    this.busy = false,
    this.playing = false,
    super.key,
  });
  final VoidCallback? onReplay;
  final bool busy, playing;
  @override
  State<MiniGameAudioControl> createState() => _MiniGameAudioControlState();
}

final class _MiniGameAudioControlState extends State<MiniGameAudioControl>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant MiniGameAudioControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();
  void _sync() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final active =
        widget.playing &&
        widget.onReplay != null &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (active && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
    if (!active) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = widget.playing
        ? context.l10n.vocabStopAudio
        : context.l10n.vocabReplay;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space5),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) =>
                Transform.scale(scale: 1 + .04 * _pulse.value, child: child),
            child: SizedBox.square(
              dimension: AppSpacing.space20,
              child: IconButton.filled(
                key: const Key('vocabReplay'),
                tooltip: label,
                onPressed: widget.busy ? null : widget.onReplay,
                style: IconButton.styleFrom(
                  disabledBackgroundColor: colors.primaryContainer,
                ),
                icon: widget.busy
                    ? SizedBox.square(
                        dimension: AppMetrics.icon,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: label,
                        ),
                      )
                    : Icon(
                        widget.playing
                            ? Icons.stop_rounded
                            : Icons.volume_up_rounded,
                        color: widget.onReplay == null
                            ? colors.onSurfaceVariant
                            : colors.onPrimary,
                        size: AppSpacing.space8,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class MiniGameScrambleActions extends StatelessWidget {
  const MiniGameScrambleActions({
    required this.canReset,
    required this.canCheck,
    required this.onReset,
    required this.onCheck,
    super.key,
  });
  final bool canReset, canCheck;
  final VoidCallback onReset, onCheck;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        key: const Key('vocabReset'),
        tooltip: context.l10n.vocabReset,
        onPressed: canReset ? onReset : null,
        icon: const Icon(Icons.restart_alt),
      ),
      const SizedBox(width: AppSpacing.space3),
      Expanded(
        child: FilledButton.icon(
          key: const Key('vocabCheckAnswer'),
          onPressed: canCheck ? onCheck : null,
          icon: const Icon(Icons.check),
          label: Text(
            context.l10n.vocabCheckAnswer,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ],
  );
}
