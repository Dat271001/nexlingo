# Release Guide

This guide documents the current release path and the gaps that must be closed before production distribution.

## Prerequisites

- Flutter 3.44.2 from `.fvmrc`.
- Dart 3.12.2 from the bundled Flutter SDK.
- Android SDK and JDK compatible with `android/settings.gradle.kts`.
- Xcode and Apple signing assets for iOS builds.
- Final package IDs, bundle IDs, signing identities, and API base URLs.

## Validation Before Any Release Candidate

Run from the repository root:

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat pub get
.\.fvm\flutter_sdk\bin\dart.bat run build_runner build --delete-conflicting-outputs
.\.fvm\flutter_sdk\bin\dart.bat format --output=none --set-exit-if-changed .
.\.fvm\flutter_sdk\bin\flutter.bat analyze
.\.fvm\flutter_sdk\bin\flutter.bat test
```

Check generated files:

```powershell
git diff --exit-code
```

## Android Builds

Current profile build command:

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat build apk --profile --flavor production -t lib/main_production.dart
```

Production release command after signing is configured:

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat build appbundle --release --flavor production -t lib/main_production.dart --obfuscate --split-debug-info=build/symbols/android
```

Release signing reads `android/key.properties`, which is intentionally gitignored. Use `android/key.properties.example` as a template and provide real values from local secure storage or CI secrets.

Before Android production release:

- [x] Replace the default `com.example.nexlingo` package identity.
- [x] Add development, staging, and production product flavors.
- [ ] Provide real release signing values from environment variables or CI secrets.
- [ ] Enable and validate R8/ProGuard rules when required by dependencies.
- [ ] Store `build/symbols/android` with release artifacts.
- [ ] Upload app bundle to internal testing before staged rollout.

## iOS Builds

Run on macOS with Xcode installed:

```bash
./.fvm/flutter_sdk/bin/flutter build ipa --release -t lib/main_production.dart --obfuscate --split-debug-info=build/symbols/ios
```

Before iOS production release:

- [ ] Add development, staging, and production schemes if multiple environments ship.
- [ ] Configure bundle IDs and signing teams.
- [ ] Verify provisioning profiles are managed outside git.
- [ ] Archive and validate in Xcode.
- [ ] Upload symbols to the selected crash reporter.
- [ ] Submit to TestFlight before App Store review.

## Versioning

Update `pubspec.yaml`:

```yaml
version: 1.0.0+1
```

Use semantic app versioning for `build-name` and monotonically increasing build numbers for stores.

## Release Notes

Every release candidate should include:

- Git commit SHA.
- App version and build number.
- Environment and API base URL.
- Migration notes.
- Known limitations.
- Test summary.
- MobSF/security scan summary.
- Rollback plan.

## Rollback

Rollback should use the previous signed store artifact when possible. If backend compatibility changes are involved, confirm the previous mobile build can still authenticate, restore session, and call required APIs before rollback.
