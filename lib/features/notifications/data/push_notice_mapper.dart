import '../domain/push_gateway.dart';
import 'notification_target_mapper.dart';

PushNotice parsePushNotice(
  Map<String, dynamic> data, {
  required String fallbackId,
  String? title,
  String? body,
  String? messageId,
}) {
  final event = data['eventId'];
  final eventId = event is String
      ? event.trim()
      : event is int
      ? '$event'
      : '';
  final hasTarget = data.containsKey('target');
  final hasRoute = data.containsKey('route');
  return PushNotice(
    id: eventId.isEmpty ? fallbackId : 'event:$eventId',
    title: title?.trim(),
    body: body?.trim(),
    messageId: messageId,
    target: parseNotificationTarget(hasTarget ? data['target'] : data),
    // An invalid new target must not fall back to unrelated legacy content.
    refUrl: !hasTarget && !hasRoute && data['refUrl'] is String
        ? data['refUrl'] as String
        : null,
  );
}
