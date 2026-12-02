import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Supplements caller-owned loading with the Future returned by an action.
final class NexLingoButtonAction extends StatefulWidget {
  const NexLingoButtonAction({
    required this.onPressed,
    required this.builder,
    this.loading = false,
    this.haptic = false,
    super.key,
  });

  final VoidCallback? onPressed;
  final bool loading;
  final bool haptic;
  final Widget Function(
    BuildContext context,
    VoidCallback? onPressed,
    bool busy,
  )
  builder;

  @override
  State<NexLingoButtonAction> createState() => _NexLingoButtonActionState();
}

final class _NexLingoButtonActionState extends State<NexLingoButtonAction> {
  bool _pending = false;

  Future<void> _run() async {
    final action = widget.onPressed;
    if (_pending || widget.loading || action == null) return;
    setState(() => _pending = true);
    try {
      if (widget.haptic) unawaited(HapticFeedback.selectionClick());
      // Future.sync preserves async callbacks passed through a VoidCallback.
      // Synchronous navigation runs immediately, without a loading-frame delay.
      await Future<void>.sync(action);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _pending || widget.loading;
    return widget.builder(
      context,
      busy || widget.onPressed == null ? null : _run,
      busy,
    );
  }
}
