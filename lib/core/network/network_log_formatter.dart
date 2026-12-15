import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Non-mutating console projection. Never reads streams or calls toJson.
final class NetworkLogFormatter {
  const NetworkLogFormatter({this.maxLength});
  final int? maxLength;
  static const redacted = '[REDACTED]';
  static const _sensitive = {
    'authorization',
    'proxyauthorization',
    'accesstoken',
    'refreshtoken',
    'idtoken',
    'token',
    'password',
    'oldpassword',
    'newpassword',
    'confirmpassword',
    'clientsecret',
    'secret',
    'apikey',
    'xapikey',
    'cookie',
    'setcookie',
    'code',
    'otp',
    'verificationcode',
    'idempotencykey',
    'signature',
    'securehash',
    'vnpsecurehash',
    'vnptxnref',
    'txnref',
    'transactionref',
    'signedtransaction',
    'transactionid',
    'originaltransactionid',
    'paymenturl',
    'audiobase64',
    'imagebase64',
    'base64',
    'codeverifier',
    'codechallenge',
    'obfuscatedaccountid',
    'serververificationdata',
    'localverificationdata',
    'receipt',
    'receiptdata',
    'cvv',
    'cvc',
    'cardnumber',
    'privatekey',
    'ticket',
  };
  static final _separators = RegExp(r'[^a-z0-9]');
  static final _controls = RegExp(r'[\x00-\x1f\x7f-\x9f]');
  static final _jwt = RegExp(
    r'\beyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)?',
  );
  static final _bearer = RegExp(
    r'\bBearer\s+[^\s,;"\]}]+',
    caseSensitive: false,
  );
  static final _assignment = RegExp(
    r'\b(?:authorization|(?:access|refresh|reset|id|fcm)?[_-]?token|otp|verification[_-]?code|(?:new|old|confirm)?password|(?:client)?secret|api[_-]?key|cookie|vnp_(?:SecureHash|TxnRef))\s*[:=]',
    caseSensitive: false,
  );
  static final _url = RegExp(r'[a-zA-Z][a-zA-Z0-9+.-]*://[^\s"<>]+');

  bool _secret(String key, Object? value) {
    final normalized = key.toLowerCase().replaceAll(_separators, '');
    // Backend numeric error codes are diagnostics, not OAuth/OTP credentials.
    if (normalized == 'code' && value is num) return false;
    return _sensitive.contains(normalized) ||
        normalized.endsWith('token') ||
        normalized.endsWith('password') ||
        normalized.endsWith('secret') ||
        normalized.endsWith('apikey');
  }

  String _plainText(String value) => value
      .replaceAll(_controls, ' ')
      .replaceAll(_jwt, redacted)
      .replaceAll(_bearer, 'Bearer $redacted');

  String text(String value, {Iterable<String> secrets = const []}) {
    for (final secret in secrets) {
      if (secret.isNotEmpty) value = value.replaceAll(secret, redacted);
    }
    if (_assignment.hasMatch(value)) return redacted;
    return _plainText(value).replaceAllMapped(_url, (match) {
      final uri = Uri.tryParse(match[0]!);
      return uri == null
          ? '<URL omitted>'
          : '${endpoint(uri)}${uri.hasQuery ? '?$redacted' : ''}';
    });
  }

  String endpoint(Uri uri) {
    final segments = uri.pathSegments;
    final path = <String>[];
    for (var i = 0; i < segments.length; i++) {
      path.add(
        i > 0 && _secret(segments[i - 1], '')
            ? redacted
            : _plainText(segments[i]),
      );
    }
    final origin = uri.hasAuthority
        ? '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}'
        : '';
    return '$origin/${path.join('/')}';
  }

  Set<String> secretValues(Object? value) {
    final result = <String>{};
    final visited = HashSet<Object>.identity();
    void collect(Object? current, {bool sensitive = false, int depth = 0}) {
      if (current == null || depth > 64) return;
      if (current is String) {
        if (sensitive) {
          if (current.isNotEmpty) result.add(current);
          if (current.startsWith('Bearer ')) result.add(current.substring(7));
        } else if (current.trimLeft().startsWith('{') ||
            current.trimLeft().startsWith('[')) {
          try {
            collect(jsonDecode(current), depth: depth + 1);
          } on FormatException {
            // Unparsed JSON is omitted by body().
          }
        }
        return;
      }
      if (current is num) {
        if (sensitive) result.add(current.toString());
        return;
      }
      if (!visited.add(current)) return;
      if (current is FormData) {
        for (final field in current.fields) {
          collect(
            field.value,
            sensitive: _secret(field.key, field.value),
            depth: depth + 1,
          );
        }
      } else if (current is Map) {
        for (final entry in current.entries) {
          collect(
            entry.value,
            sensitive:
                sensitive ||
                (entry.key is String &&
                    _secret(entry.key as String, entry.value)),
            depth: depth + 1,
          );
        }
      } else if (current is Iterable && current is! TypedData) {
        for (final item in current) {
          collect(item, sensitive: sensitive, depth: depth + 1);
        }
      }
    }

    collect(value);
    return result;
  }

  String body(
    Object? value, {
    bool private = false,
    Iterable<String> secrets = const [],
  }) {
    if (private) return redacted;
    final hidden = {...secrets, ...secretValues(value)}.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final active = HashSet<Object>.identity();
    Object? project(Object? current, int depth) {
      if (depth > 64) return '<TRUNCATED: recursive structure>';
      if (current is num && hidden.contains(current.toString())) {
        return redacted;
      }
      if (current == null || current is num || current is bool) return current;
      if (current is TypedData) {
        return '<Binary: ${current.lengthInBytes} bytes>';
      }
      if (current is ByteBuffer) {
        return '<Binary: ${current.lengthInBytes} bytes>';
      }
      if (current is ResponseBody || current is Stream) {
        return '<Stream: not read>';
      }
      if (current is MultipartFile) {
        return {
          'type': 'MultipartFile',
          'filename': redacted,
          'bytes': current.length,
          'contentType': text(
            current.contentType?.toString() ?? 'application/octet-stream',
          ),
        };
      }
      if (current is FormData) {
        return {
          'type': 'FormData',
          'fields': [
            for (final field in current.fields)
              project({field.key: field.value}, depth + 1),
          ],
          'files': [
            for (final file in current.files)
              project({file.key: file.value}, depth + 1),
          ],
        };
      }
      if (current is String) {
        final trimmed = current.trimLeft();
        if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
          try {
            return project(jsonDecode(current), depth + 1);
          } on FormatException {
            return '<Unparsed JSON: ${current.length} chars>';
          }
        }
        if (trimmed.startsWith('data:') ||
            RegExp(r'^[A-Za-z0-9+/=_-]{160,}$').hasMatch(trimmed)) {
          return '<Encoded payload: ${current.length} chars>';
        }
        return text(current, secrets: hidden);
      }
      if (current is Map) {
        if (!active.add(current)) return '<TRUNCATED: cyclic structure>';
        final result = <String, Object?>{};
        for (final entry in current.entries) {
          final key = entry.key is String
              ? entry.key as String
              : '<non-string key>';
          final safeKey = text(key, secrets: hidden);
          result[safeKey] = _secret(key, entry.value)
              ? redacted
              : project(entry.value, depth + 1);
        }
        active.remove(current);
        return result;
      }
      if (current is Iterable) {
        if (!active.add(current)) return '<TRUNCATED: cyclic structure>';
        final result = <Object?>[];
        for (final item in current) {
          result.add(project(item, depth + 1));
        }
        active.remove(current);
        return result;
      }
      return '<${current.runtimeType}: payload omitted>';
    }

    try {
      final rendered = const JsonEncoder.withIndent(
        '  ',
      ).convert(project(value, 0));
      final limit = maxLength;
      return limit == null || rendered.length <= limit
          ? rendered
          : '${rendered.substring(0, limit.clamp(0, rendered.length))}\n<TRUNCATED: ${rendered.length} formatted chars>';
    } on Object {
      return '<Payload omitted: unavailable safe representation>';
    }
  }
}
