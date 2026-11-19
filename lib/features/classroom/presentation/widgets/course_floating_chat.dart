import 'package:flutter/material.dart';

final class CourseFloatingChat extends StatefulWidget {
  const CourseFloatingChat({
    required this.child,
    this.keyboardVisible = false,
    this.onDockChanged,
    super.key,
  });
  final Widget child;
  final bool keyboardVisible;
  final ValueChanged<bool>? onDockChanged;

  @override
  State<CourseFloatingChat> createState() => _CourseFloatingChatState();
}

final class _CourseFloatingChatState extends State<CourseFloatingChat> {
  static const _size = 56.0;
  Offset? _dragPosition;
  bool _right = true;
  double _verticalFraction = .85;

  @override
  Widget build(BuildContext context) {
    if (widget.keyboardVisible || MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _size + 24 ||
            constraints.maxHeight <
                _size + 24 + MediaQuery.paddingOf(context).bottom) {
          return const SizedBox.shrink();
        }
        final maxX = (constraints.maxWidth - _size - 12).clamp(
          12.0,
          double.infinity,
        );
        final maxY =
            (constraints.maxHeight -
                    _size -
                    12 -
                    MediaQuery.paddingOf(context).bottom)
                .clamp(12.0, double.infinity);
        Offset safe(Offset value) =>
            Offset(value.dx.clamp(12.0, maxX), value.dy.clamp(12.0, maxY));
        final position = safe(
          _dragPosition ??
              Offset(_right ? maxX : 12, 12 + (maxY - 12) * _verticalFraction),
        );
        return Stack(
          children: [
            AnimatedPositioned(
              key: const Key('courseChatPosition'),
              duration: _dragPosition != null || reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              left: position.dx,
              top: position.dy,
              width: _size,
              height: _size,
              child: GestureDetector(
                key: const Key('courseChatDragHandle'),
                onPanStart: (_) => setState(() => _dragPosition = position),
                onPanUpdate: (details) => setState(
                  () => _dragPosition = safe(
                    (_dragPosition ?? position) + details.delta,
                  ),
                ),
                onPanEnd: (_) {
                  setState(() {
                    final end = safe(_dragPosition ?? position);
                    _right = end.dx + _size / 2 >= constraints.maxWidth / 2;
                    _verticalFraction = maxY > 12
                        ? (end.dy - 12) / (maxY - 12)
                        : 0;
                    _dragPosition = null;
                  });
                  widget.onDockChanged?.call(_right);
                },
                onPanCancel: () => setState(() => _dragPosition = null),
                child: Material(
                  elevation: 2,
                  shadowColor: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: .18),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: widget.child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
