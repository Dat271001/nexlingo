enum AppNotificationType { error, success, warning, information }

typedef AppNotificationActionCallback = void Function();

final class AppNotificationData {
  const AppNotificationData({
    required this.type,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.duration,
    this.dismissible = true,
  });

  final AppNotificationType type;
  final String message;
  final String? title;
  final String? actionLabel;
  final AppNotificationActionCallback? onAction;
  final Duration? duration;
  final bool dismissible;
}
