import 'package:nexlingo/core/auth/session_snapshot.dart';

final class TokenPair {
  const TokenPair({
    required this.accessToken,
    required this.refreshToken,
    this.snapshot,
  });

  final String accessToken;
  final String refreshToken;
  final SessionSnapshot? snapshot;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      if (snapshot != null) 'snapshot': snapshot!.toJson(),
    };
  }

  static TokenPair fromJson(Map<String, Object?> json) {
    return TokenPair(
      accessToken: json['accessToken']! as String,
      refreshToken: json['refreshToken']! as String,
      snapshot: SessionSnapshot.fromJson(json['snapshot']),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TokenPair &&
            runtimeType == other.runtimeType &&
            accessToken == other.accessToken &&
            refreshToken == other.refreshToken;
  }

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);
}
