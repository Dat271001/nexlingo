enum AppNotificationType { error, success, warning, information }

typedef AppNotificationActionCallback = void Function();

final class AppNotificationData {
  const AppNotificationData({
    required this.type,
    required this.message,
    this.title,
    String? actionLabel,
    AppNotificationActionCallback? onAction,
    this.duration,
    this.dismissible = true,
  }) : _actionLabel = actionLabel,
       _onAction = onAction;

  final AppNotificationType type;
  final String message;
  final String? title;
  final String? _actionLabel;
  final AppNotificationActionCallback? _onAction;
  // Error recovery belongs to the page, never to a transient banner.
  String? get actionLabel =>
      type == AppNotificationType.error ? null : _actionLabel;
  AppNotificationActionCallback? get onAction =>
      type == AppNotificationType.error ? null : _onAction;
  final Duration? duration;
  final bool dismissible;
}
