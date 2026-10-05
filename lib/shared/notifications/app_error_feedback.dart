import 'package:flutter/material.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

/// Reports a visible failure once without inserting a message into page layout.
/// [child] may retain existing recovery controls after the banner expires.
final class AppErrorFeedback extends StatefulWidget {
  const AppErrorFeedback({
    required this.message,
    this.title,
    this.errorIdentity,
    this.retryLabel,
    this.onRetry,
    this.child = const SizedBox.shrink(),
    super.key,
  });

  final String? message;
  final String? title;
  final Object? errorIdentity;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final Widget child;

  @override
  State<AppErrorFeedback> createState() => _AppErrorFeedbackState();
}

final class _AppErrorFeedbackState extends State<AppErrorFeedback> {
  AppNotificationData? _notification;
  bool _active = false;
  bool _reported = false;
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _active =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (_active) {
      _schedule();
    } else {
      _generation++;
      _dismissOwned();
    }
  }

  @override
  void didUpdateWidget(AppErrorFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message ||
        oldWidget.title != widget.title ||
        oldWidget.errorIdentity != widget.errorIdentity) {
      _reported = false;
      if (widget.message == null) {
        _generation++;
        _dismissOwned();
      } else {
        _schedule();
      }
    }
  }

  void _schedule() {
    if (!_active || _reported || widget.message == null) return;
    final generation = ++_generation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_active || _reported || generation != _generation) {
        return;
      }
      _reported = true;
      final notification = AppNotificationData(
        type: AppNotificationType.error,
        title: widget.title,
        message: widget.message!,
        actionLabel: widget.onRetry == null ? null : widget.retryLabel,
        onAction: widget.onRetry == null
            ? null
            : () {
                if (mounted &&
                    _active &&
                    generation == _generation &&
                    widget.message != null) {
                  widget.onRetry?.call();
                }
              },
      );
      _notification = notification;
      AppNotification.show(notification);
    });
  }

  void _dismissOwned() {
    final notification = _notification;
    _notification = null;
    if (notification == null) return;
    // Avoid notifying the overlay while the originating route is rebuilding.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (identical(AppNotification.listenable.value, notification)) {
        AppNotification.dismissCurrent();
      }
    });
  }

  @override
  void dispose() {
    _generation++;
    _dismissOwned();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
