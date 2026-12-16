import 'package:flutter/services.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class AppExternalLinks {
  static const _base =
      'https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/legal';

  static final privacy = Uri.parse('$_base/privacy-policy.html');
  static final terms = Uri.parse('$_base/terms-of-service.html');
  static final support = Uri.parse('$_base/support.html');
  static final appleSubscriptions = Uri.parse(
    'https://apps.apple.com/account/subscriptions',
  );
}

Future<bool> openAppExternalLink(Uri uri) async {
  const logger = ConsoleAppLogger();
  for (final mode in [
    LaunchMode.externalApplication,
    LaunchMode.inAppBrowserView,
  ]) {
    try {
      if (await launchUrl(uri, mode: mode)) return true;
      logger.warning('External link: ${mode.name} could not open the page.');
    } on MissingPluginException {
      logger.warning(
        'External link: url_launcher is not registered in this running build. '
        'Stop the app and run flutter run again; hot reload/restart is not enough.',
      );
      rethrow;
    } on PlatformException catch (error) {
      logger.warning('External link: ${mode.name} failed (${error.code}).');
    }
  }
  return false;
}
