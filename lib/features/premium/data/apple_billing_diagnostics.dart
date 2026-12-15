import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Release-visible StoreKit diagnostics. Pass only public catalog metadata;
/// never accounts, receipts, transactions, request bodies or error messages.
void logAppleBilling(String event, Map<String, Object?> metadata) {
  debugPrint(
    '[Billing][Apple] ${jsonEncode({'event': event, 'platform': defaultTargetPlatform.name, ...metadata})}',
  );
}

String? appleBillingErrorCode(String? code) => code == null
    ? null
    : RegExp(r'^[a-zA-Z0-9_.-]{1,80}$').hasMatch(code)
    ? code
    : 'unrecognized';

void logAppleBillingException(String event, Object error) {
  logAppleBilling(event, {
    'type': error.runtimeType.toString(),
    if (error is PlatformException) 'code': appleBillingErrorCode(error.code),
  });
}
