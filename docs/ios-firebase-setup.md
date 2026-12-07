# iOS Firebase setup

Registered project: `englishapp-97a3e`. Bundle: `app.nexlingo`.
Firebase app: `1:644463890163:ios:fbadaf0391e72df654f186`.

## Configured in this branch

- Native GoogleService-Info.plist is bundled with Runner; Dart options agree.
- FCM initializes on iOS through the existing deferred startup owner.
- APNs token must exist before requesting FCM token. No polling or UI delay;
  resume and SDK token-refresh events retry registration with deviceType IOS.
- Foreground pushes retain the existing silent refresh behavior, with no OS alert.
- Push entitlement, background fetch/remote notifications and swizzling enabled.
- Existing account isolation, logout cleanup and notification routes are retained.
- Crashlytics supports iOS without persisting automatic upload approval. Previously
  approved reports are sent on the next eligible launch; unapproved backlog is
  deleted. Development remains off, and production approval is still absent in
  `lib/core/config/crashlytics_release_config.dart`. No approval was fabricated.
- Symbol upload is the final Runner build phase, opt-in through the Xcode build
  setting `CRASHLYTICS_UPLOAD_SYMBOLS=YES`. It uploads Runner and available Flutter
  App.framework dSYMs on device Profile/Release builds. Default NO preserves the
  repository's separate symbol-publication approval policy.

## Required external steps

1. Apple Developer: register app.nexlingo with Push Notifications, select the
   correct Team in Xcode and regenerate provisioning profiles as necessary.
2. Create an APNs authentication key and upload it in Firebase Project Settings
   -> Cloud Messaging -> Apple app configuration with Key ID and Team ID. Never
   commit the .p8 file or share its contents in logs/chat.
3. On macOS, run pinned `fvm flutter pub get`, resolve native dependencies (for
   CocoaPods: `cd ios && pod install`), and open `ios/Runner.xcworkspace`.
4. Use `lib/main_production.dart` for the unflavored production Runner. Named iOS
   development/staging schemes are not created by this task. Runtime Crashlytics
   remains off until the existing reviewed production approval is supplied.
5. For approved symbol uploads, enable the build setting above and archive on
   macOS. The wrapper supports CocoaPods and the standard SPM checkout location.
   Script sandboxing currently remains disabled as in the existing project.
6. Verify archive signatures contain production aps-environment for distribution;
   the source entitlement is development for local signing, and Xcode's export
   provisioning determines distribution signing.
7. On iPhone, test allow/deny permission, APNs/FCM registration, foreground
   system alert (data-only updates stay silent), background/cold tap, logout and account changes. Backend FCM sends must
   include an Apple-compatible notification/APNs payload, not Android-only config.
8. With privacy approval, trigger a controlled test crash outside the debugger,
   relaunch and verify the Firebase dashboard and dSYMs. No crash trigger is added
   to the production UI. Native behavior and delivery are not verified on Windows.

References: https://firebase.google.com/docs/cloud-messaging/flutter/get-started
and https://firebase.google.com/docs/crashlytics/flutter/get-deobfuscated-reports.
