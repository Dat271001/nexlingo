import 'package:nexlingo/core/config/environment.dart';

final class BuildConfig {
  const BuildConfig({required this.environment, required this.baseUrl});

  factory BuildConfig.forEnvironment(Environment environment) {
    final baseUrl = switch (environment) {
      Environment.development => 'https://api.dev.nexlingo.example',
      Environment.staging => 'https://api.staging.nexlingo.example',
      Environment.production => 'https://api.nexlingo.example',
    };
    return BuildConfig(environment: environment, baseUrl: baseUrl);
  }

  final Environment environment;
  final String baseUrl;
}
