import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

abstract final class AppNotification {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static final ValueNotifier<AppNotificationData?> _notifier =
      ValueNotifier<AppNotificationData?>(null);
  static Timer? _dismissTimer;
  static int _generation = 0;

  static ValueListenable<AppNotificationData?> get listenable => _notifier;

  static void show(AppNotificationData data) {
    _dismissTimer?.cancel();
    _generation += 1;
    final generation = _generation;
    _notifier.value = data;

    final duration = data.duration ?? _defaultDuration(data.type);
    if (duration > Duration.zero) {
      _dismissTimer = Timer(duration, () {
        if (_generation == generation) {
          dismissCurrent();
        }
      });
    }
  }

  static void showError({
    required String message,
    String? title,
    String? actionLabel,
    AppNotificationActionCallback? onAction,
    Duration? duration,
    bool dismissible = true,
  }) {
    return show(
      AppNotificationData(
        type: AppNotificationType.error,
        message: message,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        dismissible: dismissible,
      ),
    );
  }

  static void showSuccess({
    required String message,
    String? title,
    String? actionLabel,
    AppNotificationActionCallback? onAction,
    Duration? duration,
    bool dismissible = true,
  }) {
    return show(
      AppNotificationData(
        type: AppNotificationType.success,
        message: message,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        dismissible: dismissible,
      ),
    );
  }

  static void showWarning({
    required String message,
    String? title,
    String? actionLabel,
    AppNotificationActionCallback? onAction,
    Duration? duration,
    bool dismissible = true,
  }) {
    return show(
      AppNotificationData(
        type: AppNotificationType.warning,
        message: message,
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        dismissible: dismissible,
      ),
    );
  }

  static void invokeCurrentAction() {
    final current = _notifier.value;
    final action = current?.onAction;
    if (action == null) {
      return;
    }
    dismissCurrent();
    action();
  }

  static void dismissCurrent() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_notifier.value != null) {
      _generation += 1;
      _notifier.value = null;
    }
  }

  static void removeCurrent() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_notifier.value != null) {
      _generation += 1;
      _notifier.value = null;
    }
  }

  static Duration _defaultDuration(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.error => const Duration(milliseconds: 4500),
      AppNotificationType.success => const Duration(milliseconds: 2800),
      AppNotificationType.warning => const Duration(seconds: 4),
      AppNotificationType.information => const Duration(seconds: 4),
    };
  }
}
