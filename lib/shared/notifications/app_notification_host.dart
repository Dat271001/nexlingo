import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_banner.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

final class AppNotificationHost extends StatefulWidget {
  const AppNotificationHost({required this.child, super.key});

  final Widget child;

  @override
  State<AppNotificationHost> createState() => _AppNotificationHostState();
}

final class _AppNotificationHostState extends State<AppNotificationHost> {
  AppNotificationData? _data;
  bool _visible = false;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    AppNotification.listenable.addListener(_handleNotificationChanged);
    _syncFromNotifier();
  }

  @override
  void dispose() {
    AppNotification.listenable.removeListener(_handleNotificationChanged);
    AppNotification.removeCurrent();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        if (data != null)
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: IgnorePointer(
              ignoring: !_visible,
              child: AnimatedSlide(
                offset: _visible ? Offset.zero : const Offset(0, -0.18),
                duration: AppMotion.duration(context, AppMotion.progress),
                curve: AppMotion.curve,
                onEnd: _clearHiddenData,
                child: AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: AppMotion.duration(context, AppMotion.component),
                  curve: AppMotion.curve,
                  child: SafeArea(
                    bottom: false,
                    child: AppNotificationBanner(
                      data: data,
                      onDismissed: AppNotification.dismissCurrent,
                      onAction: AppNotification.invokeCurrentAction,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _handleNotificationChanged() {
    if (!mounted) {
      return;
    }
    // An account-scoped host may be replaced while the old host is disposing.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (!_syncScheduled) {
        _syncScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncScheduled = false;
          if (mounted) setState(_syncFromNotifier);
        });
      }
      return;
    }
    setState(_syncFromNotifier);
  }

  void _syncFromNotifier() {
    final next = AppNotification.listenable.value;
    if (next == null) {
      _visible = false;
      return;
    }
    _data = next;
    _visible = true;
  }

  void _clearHiddenData() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _clearHiddenData());
      return;
    }
    if (!_visible && mounted) {
      setState(() => _data = null);
    }
  }
}
