import 'package:nexlingo/core/config/environment.dart';

final class BuildConfig {
  const BuildConfig({required this.environment, required this.baseUrl});

  static const String apiBaseUrlDefine = 'API_BASE_URL';
  static const String backendBaseUrlDefine = 'BACKEND_BASE_URL';
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    apiBaseUrlDefine,
  );
  static const String _backendBaseUrlOverride = String.fromEnvironment(
    backendBaseUrlDefine,
  );

  factory BuildConfig.forEnvironment(Environment environment) {
    final override = _apiBaseUrlOverride.trim().isNotEmpty
        ? _apiBaseUrlOverride.trim()
        : _backendBaseUrlOverride.trim();
    if (override.isNotEmpty) {
      return BuildConfig(environment: environment, baseUrl: override);
    }
    final baseUrl = switch (environment) {
      Environment.development => 'http://192.168.4.25:8000',
      Environment.staging || Environment.production => throw StateError(
        'BACKEND_BASE_URL is required for ${environment.name} builds.',
      ),
    };
    return BuildConfig(environment: environment, baseUrl: baseUrl);
  }

  final Environment environment;
  final String baseUrl;
}
