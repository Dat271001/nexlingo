# Mobile Security Checklist

Audit date: 2026-06-30

## Current Repository Findings

- Secure token storage exists: `lib/core/storage/secure_storage_service.dart` uses `flutter_secure_storage`.
- Token key names are centralized: `lib/core/constants/storage_keys.dart`.
- No committed `google-services.json`, `GoogleService-Info.plist`, `.env`, `.jks`, `.keystore`, `.p8`, or `.p12` files were found during this audit.
- Android release signing no longer uses the debug key. Release signing reads gitignored `android/key.properties`.
- Android package identities are now flavor-specific: `app.nexlingo.dev`, `app.nexlingo.staging`, and `app.nexlingo`.
- No MobSF scan workflow exists yet.

## Required Before Production

- [x] Replace `com.example.nexlingo` with development, staging, and production application IDs.
- [ ] Configure actual Android release signing values from CI secrets, never from committed keystores.
- [ ] Configure iOS bundle IDs, teams, provisioning profiles, and signing certificates outside git.
- [ ] Verify release builds use HTTPS-only API endpoints.
- [ ] Verify debug banners, debug endpoints, and verbose logs are disabled in production.
- [ ] Verify access tokens, refresh tokens, OTPs, passwords, authorization headers, and PII are never logged.
- [ ] Define backup policy for Android if user-specific data is stored locally.
- [ ] Validate all deep links before routing to protected screens.
- [ ] Review all Android exported components whenever new activities, services, receivers, or deep links are added.
- [ ] Review all iOS permissions and usage descriptions before App Store submission.
- [ ] Build with obfuscation and split debug info for release artifacts.
- [ ] Store debug symbols securely and upload them to the chosen crash reporter.

## MobSF Local Scan

Run MobSF locally with Docker:

```powershell
docker pull opensecurity/mobile-security-framework-mobsf:latest
docker run --rm -it -p 8000:8000 opensecurity/mobile-security-framework-mobsf:latest
```

Build an Android artifact for scanning:

```powershell
.\.fvm\flutter_sdk\bin\flutter.bat build apk --profile -t lib/main_production.dart
```

Open `http://localhost:8000`, upload the APK, and review:

- Hardcoded secrets and URLs.
- Insecure transport findings.
- Android manifest exported components.
- Backup and debuggable flags.
- Certificate and signing warnings.
- Sensitive permissions.
- WebView findings if WebView is introduced later.

## APK or IPA Scan Workflow

1. Build the APK or IPA from a clean checkout.
2. Record the git commit, build name, build number, environment, and artifact hash.
3. Run MobSF static analysis.
4. Review high and medium findings manually.
5. Classify false positives with file-level evidence.
6. Fix confirmed P0/P1 findings before release.
7. Store the scan report with release artifacts.

## False Positive Review

For each MobSF finding, record:

- Finding ID and severity.
- Affected file path.
- Whether the finding is confirmed or false positive.
- Evidence for the decision.
- Owner and target fix version.
- Link to the release artifact that was scanned.
