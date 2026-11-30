import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';

final vocabularyRouteObserver = RouteObserver<ModalRoute<dynamic>>();

/// Route and shell visibility are both needed with an indexed-stack navigator.
final class VocabularyRouteScope extends StatefulWidget {
  const VocabularyRouteScope({
    required this.child,
    this.audio,
    this.onReturn,
    this.onLeave,
    this.onResume,
    super.key,
  });
  final Widget child;
  final VocabularyAudioCubit? audio;
  final VoidCallback? onReturn;
  final VoidCallback? onLeave;
  final VoidCallback? onResume;

  @override
  State<VocabularyRouteScope> createState() => _VocabularyRouteScopeState();
}

final class _VocabularyRouteScopeState extends State<VocabularyRouteScope>
    with WidgetsBindingObserver, RouteAware {
  ModalRoute<dynamic>? _route;
  RouteObserver<ModalRoute<dynamic>>? _observer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final observer =
        Navigator.of(context).widget.observers
            .whereType<RouteObserver<ModalRoute<dynamic>>>()
            .firstOrNull ??
        vocabularyRouteObserver;
    if (route != _route || observer != _observer) {
      _observer?.unsubscribe(this);
      _route = route;
      _observer = observer;
      if (route != null) observer.subscribe(this, route);
    }
    final visible =
        TickerMode.valuesOf(context).enabled && (route?.isCurrent ?? true);
    _visibilityChanged(visible);
  }

  @override
  void didPushNext() => _visibilityChanged(false);

  @override
  void didPopNext() => _visibilityChanged(TickerMode.valuesOf(context).enabled);

  void _visibilityChanged(bool visible) {
    if (visible == _visible) return;
    _visible = visible;
    if (visible) {
      widget.onReturn?.call();
    } else {
      unawaited(widget.audio?.stop());
      widget.onLeave?.call();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(widget.audio?.stop());
    if (state == AppLifecycleState.resumed &&
        _visible &&
        TickerMode.valuesOf(context).enabled &&
        (_route?.isCurrent ?? true)) {
      widget.onResume?.call();
    }
  }

  @override
  void dispose() {
    _observer?.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.audio?.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
