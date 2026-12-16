import 'package:flutter/foundation.dart';

abstract final class PlatformFeatures {
  static bool get isIosApp =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  static bool get userMessaging => !isIosApp;
}
