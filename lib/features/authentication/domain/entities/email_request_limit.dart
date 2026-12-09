final class EmailRequestLimit {
  const EmailRequestLimit({this.retryAt, this.code});

  final DateTime? retryAt;
  final int? code;
}

/// Documented email-auth errors only; never interpreted for AI endpoints.
final class EmailAuthError {
  const EmailAuthError(this.code);
  final int code;
}
