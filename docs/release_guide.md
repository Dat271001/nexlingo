# Android releases

Use reviewed PRs through `main-dev`, `main-staging`, then `main`.
The required check keeps its historical name, **Format, Analyze, Test, Build**.
It no longer builds an APK. PRs have no deployment job or signing credentials.

- **Development:** documentation-only diffs finish the check after checkout.
  Other changes validate the FVM lockfile, generate code, format and analyze.
  CI runs tests in affected features and their consumers, or the full suite
  for shared infrastructure, changes outside features, missing tests or unknown impact.
- **Staging:** full CI on PRs and pushes. Only a successful push to
  `main-staging` can release the production-flavor AAB to Play Internal Testing.
  Re-run the failed jobs for the current commit after fixing environmental issues.
- **Production:** merging to `main` runs full CI but never publishes.
  In Actions, dispatch **Production Gate** on main, enter `PUBLISH` and the
  successful **push** CI run ID for the current main SHA. This authorizes a
  completed production release, not a draft. Check Play availability and
  managed publishing settings before dispatching.

## Configuration

Restrict the staging environment to main-staging and production to main.
Set these environment secrets from the authorized release vault in each:
`ANDROID_UPLOAD_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`,
`ANDROID_KEY_ALIAS`, `PRODUCTION_ENV_BASE64`, `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`.
Never put credentials in a PR or logs. Use the existing upload key for
`app.nexlingo`. The Play account must have the corresponding track release
permission. Complete first-time application setup and tester enrollment in
Play Console. The old PLAY_CLOSED_TRACK variable is not used.

## Release identity

The release name identifies the complete Git tree, production configuration
bytes, upload keystore and key alias. Identical Internal candidates are
promoted by Play versionCode; differing inputs require a new signed build.
The allocator uses time and the highest current track code, under one shared
deployment queue. A duplicate current release is skipped. Drafts and active
rollouts on the target track must be resolved manually; stale branch heads
and invalidated Play edits are not retried blindly. Recover by running CI and
releasing the current head, never by lowering versionCode.

No workflow builds, signs or publishes iOS.
