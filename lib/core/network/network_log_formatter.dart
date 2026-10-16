import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Bounded, non-mutating console projection. Never reads streams or calls toJson.
final class NetworkLogFormatter {
  const NetworkLogFormatter({this.maxLength = 8000});
  final int maxLength;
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
    'paymenturl',
    'audiobase64',
    'imagebase64',
    'base64',
    'codeverifier',
    'codechallenge',
    'obfuscatedaccountid',
    'serververificationdata',
    'localverificationdata',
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
    r'\b(?:authorization|(?:access|refresh|id)[_-]?token|(?:new|old|confirm)?password|(?:client)?secret|api[_-]?key|cookie|vnp_(?:SecureHash|TxnRef))\s*[:=]',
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

  String text(String value) {
    if (value.length > 2000) return '<TRUNCATED: ${value.length} chars>';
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

  String body(Object? value, {bool private = false}) {
    if (private) return redacted;
    var budget = 300;
    Object? project(Object? current, int depth) {
      if (--budget < 0 || depth > 8) return '<TRUNCATED: structure limit>';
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
            for (final field in current.fields.take(40))
              project({field.key: field.value}, depth + 1),
            if (current.fields.length > 40)
              '<TRUNCATED: ${current.fields.length} fields>',
          ],
          'files': [
            for (final file in current.files.take(20))
              project({file.key: file.value}, depth + 1),
            if (current.files.length > 20)
              '<TRUNCATED: ${current.files.length} files>',
          ],
        };
      }
      if (current is String) {
        if (current.length > 2000) {
          return '<TRUNCATED: ${current.length} chars>';
        }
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
        return text(current);
      }
      if (current is Map) {
        final result = <String, Object?>{};
        for (final entry in current.entries.take(40)) {
          if (budget < 0) break;
          final key = entry.key is String
              ? entry.key as String
              : '<non-string key>';
          final safeKey = text(key);
          result[safeKey.substring(
            0,
            safeKey.length.clamp(0, 100),
          )] = _secret(key, entry.value)
              ? redacted
              : project(entry.value, depth + 1);
        }
        if (current.length > 40 || budget < 0) {
          result['<TRUNCATED>'] = '${current.length} entries';
        }
        return result;
      }
      if (current is List<int>) return '<Binary: ${current.length} values>';
      if (current is Iterable) {
        final result = <Object?>[];
        for (final item in current.take(40)) {
          if (budget < 0) break;
          result.add(project(item, depth + 1));
        }
        if (current is List && current.length > result.length) {
          result.add('<TRUNCATED: ${current.length} items>');
        }
        return result;
      }
      return '<${current.runtimeType}: payload omitted>';
    }

    try {
      if (value is String &&
          !value.trimLeft().startsWith('{') &&
          !value.trimLeft().startsWith('[')) {
        return '<Text: ${value.length} chars>';
      }
      final rendered = const JsonEncoder.withIndent(
        '  ',
      ).convert(project(value, 0));
      final limit = maxLength.clamp(256, 64000);
      return rendered.length <= limit
          ? rendered
          : '${rendered.substring(0, limit)}\n<TRUNCATED: ${rendered.length} formatted chars>';
    } on Object {
      return '<Payload omitted: unavailable safe representation>';
    }
  }
}
