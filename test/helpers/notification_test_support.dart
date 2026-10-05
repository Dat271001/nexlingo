import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

void setUpNotificationTests() {
  setUp(AppNotification.removeCurrent);
  tearDown(AppNotification.removeCurrent);
}

Widget buildTestNotificationHost(
  BuildContext context,
  Widget? child, {
  TextScaler? textScaler,
}) {
  final host = AppNotificationHost(child: child ?? const SizedBox.shrink());
  if (textScaler == null) return host;
  return MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: textScaler),
    child: host,
  );
}
