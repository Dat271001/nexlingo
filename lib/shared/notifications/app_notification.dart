import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/shared/notifications/app_notification_banner.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

abstract final class AppNotification {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static Timer? _dismissTimer;
  static int _generation = 0;

  static ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason>?
  show(AppNotificationData data) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) {
      return null;
    }

    _dismissTimer?.cancel();
    _generation += 1;
    final generation = _generation;
    var actionInvoked = false;

    messenger.removeCurrentMaterialBanner();
    final controller = messenger.showMaterialBanner(
      AppNotificationBanner(
        data: data,
        onDismissed: dismissCurrent,
        onAction: data.onAction == null
            ? null
            : () {
                if (actionInvoked) {
                  return;
                }
                actionInvoked = true;
                dismissCurrent();
                data.onAction!();
              },
      ),
    );

    final duration = data.duration ?? _defaultDuration(data.type);
    if (duration > Duration.zero) {
      _dismissTimer = Timer(duration, () {
        if (_generation == generation) {
          scaffoldMessengerKey.currentState?.hideCurrentMaterialBanner();
        }
      });
    }
    controller.closed.whenComplete(() {
      if (_generation == generation) {
        _dismissTimer?.cancel();
        _dismissTimer = null;
      }
    });
    return controller;
  }

  static ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason>?
  showError({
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

  static ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason>?
  showSuccess({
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

  static ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason>?
  showWarning({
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

  static void dismissCurrent() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    scaffoldMessengerKey.currentState?.hideCurrentMaterialBanner();
  }

  static void removeCurrent() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    scaffoldMessengerKey.currentState?.removeCurrentMaterialBanner();
  }

  static Duration _defaultDuration(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.error => const Duration(milliseconds: 4500),
      AppNotificationType.success => const Duration(milliseconds: 2800),
      AppNotificationType.warning => const Duration(seconds: 4),
    };
  }
}
