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
    super.key,
  });
  final Widget child;
  final VocabularyAudioCubit? audio;
  final VoidCallback? onReturn;

  @override
  State<VocabularyRouteScope> createState() => _VocabularyRouteScopeState();
}

final class _VocabularyRouteScopeState extends State<VocabularyRouteScope>
    with WidgetsBindingObserver, RouteAware {
  ModalRoute<dynamic>? _route;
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
    if (route != _route) {
      vocabularyRouteObserver.unsubscribe(this);
      _route = route;
      if (route != null) vocabularyRouteObserver.subscribe(this, route);
    }
    final visible =
        TickerMode.valuesOf(context).enabled && (route?.isCurrent ?? true);
    if (_visible && !visible) unawaited(widget.audio?.stop());
    if (!_visible && visible) widget.onReturn?.call();
    _visible = visible;
  }

  @override
  void didPushNext() {
    _visible = false;
    unawaited(widget.audio?.stop());
  }

  @override
  void didPopNext() {
    _visible = true;
    widget.onReturn?.call();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(widget.audio?.stop());
  }

  @override
  void dispose() {
    vocabularyRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.audio?.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
