# Staging Firebase Client

Configured file: `android/app/src/staging/google-services.json`.
Downloaded unchanged from Firebase CLI on 2026-10-31 for:

- Project: `englishapp-97a3e`
- Android package: `app.nexlingo.staging`
- Display name: `NexLingo Staging`
- Firebase App ID: `1:644463890163:android:f080b437fde6699054f186`

It contains the matching registered Android client.
Google Services already selects this flavor-specific location automatically.

An authorized owner must open Firebase Console, project `englishapp-97a3e`,
Project settings > General > Your apps. Select the existing Android staging app
if present; otherwise add an Android app with package `app.nexlingo.staging`.
Download its unmodified `google-services.json` to this directory. Do not rename
a production client's package, invent `mobilesdk_app_id`, or replace other clients.
Enable/check Crashlytics for that staging app in the Console.

The missing-client blocker is resolved. Device/dashboard verification is still
pending; configuration validation is not proof of event delivery. Root production
config is not a fallback that can make this package valid. No placeholder JSON
or manually altered identifiers are used. Preserve the downloaded client keys
under the repository's existing Firebase client configuration policy; do not
print them in logs or change server-side key restrictions without approval.

Run `:app:processStagingDebugGoogleServices` from `android` to validate. Use
`--flavor staging -t lib/main_staging.dart` for device verification; the existing
Closed Testing workflow builds **production**, not this staging application.
See `docs/audits/SECURITY_REMEDIATION_RESULT.md` for privacy and verification gates.
Synthetic dashboard events require explicit approval before transmission.
