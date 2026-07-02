final class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  static TokenPair fromJson(Map<String, Object?> json) {
    return TokenPair(
      accessToken: json['accessToken']! as String,
      refreshToken: json['refreshToken']! as String,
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
