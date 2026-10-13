import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'nexlingo_mascot.dart';
import 'src/mascot_reaction_motion.dart';

/// Presentation only. Features supply verified events and localized copy.
@immutable
final class MascotReaction {
  const MascotReaction({
    required this.state,
    required this.message,
    this.subtitle,
    this.duration = const Duration(milliseconds: 1800),
  });
  final NexLingoMascotState state;
  final String message;
  final String? subtitle;
  final Duration duration;
}

final class MascotReactionController extends ValueNotifier<MascotReaction?> {
  MascotReactionController([super.value]);
  void show(MascotReaction reaction) {
    if (identical(value, reaction)) {
      notifyListeners();
    } else {
      value = reaction;
    }
  }

  void dismiss() => value = null;
}

/// Place above the page in a Stack. The owner disposes the controller.
final class MascotReactionOverlay extends StatefulWidget {
  const MascotReactionOverlay({
    required this.controller,
    this.keyPrefix = 'mascot',
    super.key,
  });
  final MascotReactionController controller;
  final String keyPrefix;
  @override
  State<MascotReactionOverlay> createState() => _MascotReactionOverlayState();
}

final class _MascotReactionOverlayState extends State<MascotReactionOverlay>
    with WidgetsBindingObserver {
  late MascotReaction _reaction;
  bool _visible = false;
  int _sequence = 0;
  Timer? _dismiss;

  @override
  void initState() {
    super.initState();
    _reaction =
        widget.controller.value ??
        const MascotReaction(state: NexLingoMascotState.idle, message: '');
    _visible = widget.controller.value != null;
    widget.controller.addListener(_changed);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _visible) _changed();
    });
  }

  bool get _active {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_active) {
      _dismiss?.cancel();
      _visible = false;
    }
  }

  @override
  void didUpdateWidget(covariant MascotReactionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
      _changed();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _hide();
  }

  void _hide() {
    _dismiss?.cancel();
    if (_visible && mounted) setState(() => _visible = false);
  }

  void _changed() {
    _dismiss?.cancel();
    final reaction = widget.controller.value;
    if (reaction == null || !_active) {
      _hide();
      return;
    }
    setState(() {
      _reaction = reaction;
      _visible = true;
      _sequence++;
    });
    _dismiss = Timer(reaction.duration, _hide);
  }

  @override
  void dispose() {
    _dismiss?.cancel();
    widget.controller.removeListener(_changed);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final theme = Theme.of(context);
    final message = _reaction.message;
    final subtitle = _reaction.subtitle;
    return Offstage(
      offstage: !_visible,
      child: TickerMode(
        enabled: _visible,
        child: BlockSemantics(
          blocking: _visible,
          child: GestureDetector(
            key: Key('${widget.keyPrefix}ReactionBackdrop'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _hide,
            child: ClipRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: ColoredBox(
                  color: theme.colorScheme.surface.withValues(alpha: .88),
                  child: Material(
                    color: Colors.transparent,
                    child: SafeArea(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: LayoutBuilder(
                              builder: (context, constraints) => SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.space6,
                                        vertical: AppSpacing.space12,
                                      ),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 360,
                                        ),
                                        child: AnimatedScale(
                                          scale: _visible ? 1 : .94,
                                          duration: reduced
                                              ? Duration.zero
                                              : AppMetrics.stateChange,
                                          child: Semantics(
                                            key: Key(
                                              '${widget.keyPrefix}ReactionVisible',
                                            ),
                                            liveRegion: true,
                                            label: subtitle == null
                                                ? message
                                                : '$message $subtitle',
                                            excludeSemantics: true,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                MascotReactionMotion(
                                                  state: _reaction.state,
                                                  reactionId: _sequence,
                                                  active: _visible,
                                                  child: NexLingoMascot(
                                                    key: Key(
                                                      '${widget.keyPrefix}Mascot',
                                                    ),
                                                    state: _reaction.state,
                                                    reactionId: _sequence,
                                                    size:
                                                        (constraints.maxHeight *
                                                                .3)
                                                            .clamp(96, 180),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: AppSpacing.space5,
                                                ),
                                                Text(
                                                  message,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  key: Key(
                                                    '${widget.keyPrefix}ReactionText',
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: theme
                                                            .colorScheme
                                                            .onSurface,
                                                      ),
                                                  textAlign: TextAlign.center,
                                                ),
                                                if (subtitle != null) ...[
                                                  const SizedBox(
                                                    height: AppSpacing.space2,
                                                  ),
                                                  Text(
                                                    subtitle,
                                                    style: theme
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color: theme
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                        ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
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
                          ),
                          Positioned(
                            top: AppSpacing.space2,
                            right: AppSpacing.space2,
                            child: IconButton(
                              key: Key('${widget.keyPrefix}DismissReaction'),
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).closeButtonTooltip,
                              onPressed: _hide,
                              icon: const Icon(Icons.close),
                            ),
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
