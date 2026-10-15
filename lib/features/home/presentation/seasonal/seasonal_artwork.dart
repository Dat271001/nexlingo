import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';

import '../../domain/home_season.dart';
import 'home_season_presentation.dart';
import 'seasonal_ambience.dart';

/// Keep the decoded scene visible until its replacement is ready. Only artwork
/// transitions: plan text/progress never fade or restart during personalization.
final class SeasonalArtwork extends StatefulWidget {
  const SeasonalArtwork({
    required this.artwork,
    required this.cacheWidth,
    required this.ambientRegion,
    this.ambientEnabled = true,
    this.overlay,
    super.key,
  });
  final String artwork;
  final int cacheWidth;
  final Rect ambientRegion;
  final bool ambientEnabled;
  final Widget? overlay;

  @override
  State<SeasonalArtwork> createState() => SeasonalArtworkState();
}

final class SeasonalArtworkState extends State<SeasonalArtwork>
    with WidgetsBindingObserver {
  late String _displayed = widget.artwork;
  int _request = 0;
  bool _foreground = true;
  String? _readyArtwork;
  String? _pendingFrame;

  void _onFrame(String artwork) {
    if (artwork != _displayed ||
        _readyArtwork == artwork ||
        _pendingFrame == artwork) {
      return;
    }
    _pendingFrame = artwork;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pendingFrame == artwork) _pendingFrame = null;
      if (!mounted || artwork != _displayed) return;
      setState(() => _readyArtwork = artwork);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didUpdateWidget(covariant SeasonalArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.artwork == widget.artwork &&
        oldWidget.cacheWidth == widget.cacheWidth) {
      return;
    }
    final request = ++_request;
    if (MediaQuery.disableAnimationsOf(context)) {
      _displayed = widget.artwork;
    } else if (_displayed != widget.artwork) {
      unawaited(_prepare(request));
    }
  }

  Future<void> _prepare(int request) async {
    final artwork = widget.artwork;
    await precacheImage(
      ResizeImage(AssetImage(artwork), width: widget.cacheWidth),
      context,
      onError: (_, _) {},
    );
    if (!mounted || request != _request) return;
    setState(() => _displayed = artwork);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) {
      setState(() => _foreground = state == AppLifecycleState.resumed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _displayed;
    final season = HomeSeason.values
        .where((s) => s.artwork == scene)
        .firstOrNull;
    final animate =
        _foreground &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: animate ? const Duration(milliseconds: 240) : Duration.zero,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: Image.asset(
            scene,
            key: ValueKey(scene),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            alignment: Alignment.topRight,
            cacheWidth: widget.cacheWidth,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            frameBuilder: (_, child, frame, _) {
              if (frame != null) _onFrame(scene);
              return child;
            },
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: AppColors.blue20),
          ),
        ),
        if (widget.overlay != null) widget.overlay!,
        if (season != null)
          SeasonalAmbience(
            season: season,
            region: widget.ambientRegion,
            enabled: widget.ambientEnabled && _readyArtwork == scene,
          ),
      ],
    );
  }
}
