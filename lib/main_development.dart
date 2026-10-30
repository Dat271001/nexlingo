import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/bootstrap.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';

Future<void> main() {
  return bootstrap(
    () => AppConfig(
      buildConfig: BuildConfig.forEnvironment(Environment.development),
    ),
  );
}
