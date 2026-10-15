import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
import 'nexlingo_mascot_state.dart';
import 'src/mascot_controller.dart';

export 'nexlingo_mascot_state.dart';

final class NexLingoMascot extends StatefulWidget {
  const NexLingoMascot({
    super.key,
    this.state = NexLingoMascotState.idle,
    this.size = 180,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.animate = true,
    this.semanticLabel,
    this.onReady,
    this.reactionId,
  }) : assert(size > 0 && size < double.infinity);

  final NexLingoMascotState state;
  final double size;
  final BoxFit fit;
  final Alignment alignment;
  final bool animate;
  final String? semanticLabel;
  final VoidCallback? onReady;

  /// Change only for a new reaction, not for ordinary widget rebuilds.
  final int? reactionId;

  @override
  State<NexLingoMascot> createState() => _NexLingoMascotState();
}

final class _NexLingoMascotState extends State<NexLingoMascot>
    with WidgetsBindingObserver {
  MascotController? _controller;
  bool _attempted = false;
  bool _foreground = true;
  bool _motion = false;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    _foreground =
        binding.lifecycleState == null ||
        binding.lifecycleState == AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updatePolicy();
  }

  void _updatePolicy() {
    _motion = widget.animate && !MediaQuery.disableAnimationsOf(context);
    _visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _sync();
    if (_motion && _visible && _foreground && !_attempted) {
      _attempted = true;
      unawaited(_load(DefaultAssetBundle.of(context)));
    }
  }

  Future<void> _load(AssetBundle bundle) async {
    final controller = await MascotController.load(bundle);
    if (!mounted) {
      controller?.dispose();
      return;
    }
    setState(() => _controller = controller);
    _sync();
    if (controller != null) widget.onReady?.call();
  }

  void _sync() {
    _controller?.show(widget.state);
    _controller?.active = _motion && _visible && _foreground;
  }

  @override
  void didUpdateWidget(covariant NexLingoMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updatePolicy();
    if (widget.reactionId != null &&
        widget.reactionId != oldWidget.reactionId) {
      _controller?.replay();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updatePolicy();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final image = controller == null || !_motion
        ? Image.asset(
            'assets/rive/image.png',
            fit: widget.fit,
            alignment: widget.alignment,
            cacheWidth: 640,
            excludeFromSemantics: true,
          )
        : rive.RiveArtboardWidget(
            artboard: controller.artboard,
            painter: controller
              ..fit = switch (widget.fit) {
                BoxFit.contain => rive.Fit.contain,
                BoxFit.cover => rive.Fit.cover,
                BoxFit.fill => rive.Fit.fill,
                BoxFit.fitHeight => rive.Fit.fitHeight,
                BoxFit.fitWidth => rive.Fit.fitWidth,
                BoxFit.none => rive.Fit.none,
                BoxFit.scaleDown => rive.Fit.scaleDown,
              }
              ..alignment = widget.alignment,
          );
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      excludeSemantics: true,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: SizedBox.square(dimension: widget.size, child: image),
        ),
      ),
    );
  }
}
