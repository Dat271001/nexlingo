import 'package:flutter/material.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

/// Reports a visible failure once without inserting a message into page layout.
/// [child] may retain existing recovery controls after the banner expires.
final class AppErrorFeedback extends StatefulWidget {
  const AppErrorFeedback({
    required this.message,
    this.title,
    this.errorIdentity,
    this.child = const SizedBox.shrink(),
    super.key,
  });

  final String? message;
  final String? title;

  /// Typed network failures use the shared connectivity message; other identities
  /// only control repeat suppression and preserve the supplied feature message.
  final Object? errorIdentity;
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
      final offline =
          widget.errorIdentity is AppFailure &&
          (widget.errorIdentity! as AppFailure).code ==
              AppErrorCode.networkUnavailable;
      final message = offline
          ? context.l10n.errorNetworkConnection
          : widget.message!;
      // Parallel sections may fail together. Keep one offline banner without
      // restarting its animation/timer for each failed endpoint.
      if (offline &&
          AppNotification.listenable.value?.type == AppNotificationType.error &&
          AppNotification.listenable.value?.message == message) {
        return;
      }
      final notification = AppNotificationData(
        type: AppNotificationType.error,
        title: offline ? null : widget.title,
        message: message,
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
