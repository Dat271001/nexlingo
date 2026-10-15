import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';

final class SpeakingAvatar extends StatelessWidget {
  const SpeakingAvatar({this.url, this.name = '', this.ai = false, super.key});
  final String? url;
  final String name;
  final bool ai;
  @override
  Widget build(BuildContext context) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? ''
        : '${parts.first.characters.first}${parts.length > 1 ? parts.last.characters.first : ''}'
              .toUpperCase();
    return ExcludeSemantics(
      child: AppAvatar(
        url: url,
        size: AppMetrics.speakingAvatar,
        initials: initials,
        fallback: ai
            ? Image.asset(
                'assets/logo/generated/nexlingo_splash_logo.png',
                width: AppMetrics.icon,
              )
            : null,
      ),
    );
  }
}

final class SpeakingMessageShell extends StatelessWidget {
  const SpeakingMessageShell({
    required this.student,
    required this.avatar,
    required this.child,
    this.action,
    this.outlined = false,
    super.key,
  });
  final bool student;
  final bool outlined;
  final Widget avatar, child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space4),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final colors = Theme.of(context).colorScheme;
        final bubble = Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.min(
                constraints.maxWidth * (student ? .84 : .92),
                constraints.maxWidth -
                    AppMetrics.speakingAvatar -
                    AppSpacing.space2,
              ),
            ),
            child: Material(
              color: outlined
                  ? colors.surface
                  : student
                  ? colors.primary
                  : colors.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.large),
                side: outlined
                    ? BorderSide(color: colors.primary)
                    : BorderSide.none,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: child,
              ),
            ),
          ),
        );
        return Row(
          mainAxisAlignment: student
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!student) ...[
                    avatar,
                    const SizedBox(width: AppSpacing.space2),
                  ],
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: student
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [bubble]),
                        ?action,
                      ],
                    ),
                  ),
                  if (student) ...[
                    const SizedBox(width: AppSpacing.space2),
                    avatar,
                  ],
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

final class SpeakingTypingDots extends StatefulWidget {
  const SpeakingTypingDots({required this.label, this.color, super.key});
  final String label;
  final Color? color;
  @override
  State<SpeakingTypingDots> createState() => _SpeakingTypingDotsState();
}

final class _SpeakingTypingDotsState extends State<SpeakingTypingDots>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _foreground = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _update();
  }

  void _update() {
    if (_foreground &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    child: RepaintBoundary(
      child: SizedBox(
        width: AppSpacing.space12,
        height: AppSpacing.space6,
        child: CustomPaint(
          painter: _DotsPainter(
            _controller,
            widget.color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
  );
}

final class _DotsPainter extends CustomPainter {
  _DotsPainter(this.animation, this.color) : super(repaint: animation);
  final Animation<double> animation;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final wave = math.max(
        0.0,
        math.sin(animation.value * math.pi * 2 - i * .65),
      );
      canvas.drawCircle(
        Offset(size.width * (i + 1) / 4, size.height / 2 - wave * 3),
        3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.animation != animation;
}
