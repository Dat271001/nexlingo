# Release Guide

## Branches and Toolchain

Phase 1 ships Google Play **Closed Testing**, never public production.
No workflow merges branches or changes app behavior.

```text
feature/* -> PR -> main-dev -> PR -> main-staging -> PR -> main
                   CI              CI + Closed Testing    CI + manual gate
```

- Flutter: exact version from `.fvmrc` (currently 3.44.2), with its bundled Dart.
- Java: Temurin 17, matching Android's configured Java target.
- Production application ID: **app.nexlingo**.
- Play testing uses the **production** flavor, NOT `staging` (which is a
  different app, `app.nexlingo.staging`).
- External actions are pinned to immutable SHAs; review updates deliberately.

## Workflows

### CI: ci.yml

`Flutter CI` replaces `flutter_ci.yml`; do not keep both. It runs on PRs
targeting and pushes to main-dev, main-staging and main. New runs cancel
outdated CI for the same PR/ref.

Steps: checkout, Java/Flutter, pub get, build_runner, generated diff check,
tracked-file formatting, analyze, native Rive setup, full tests, then the
existing intentional development profile APK smoke build. CI has no Play or
signing secrets. Formatting never recursively traverses the repository:

```bash
git ls-files -z '*.dart' | xargs -0 -r dart format --output=none --set-exit-if-changed
```

Tests use `pipefail` and `tee flutter-test.log`, preserving failure exit status.
Logs upload even after test failure and stay for 14 days. If an earlier step
fails before tests start, there is no log to upload. Profile APKs are retained
14 days; they are not Play release candidates.

### Closed Testing: cd-closed-testing.yml

Automatic deployment follows successful `Flutter CI` completion on
main-staging. Before accessing the staging environment, the gate verifies
the run's workflow ID/path, repository, successful conclusion, **push** event
(not PR/fork), branch, and exact SHA against current main-staging.

CD checks out that verified SHA, restores dependencies/generated code, restores
the existing key/config, builds a signed production AAB, saves it as an
artifact, rechecks CI/head/version ordering, then uploads with
`status: completed`. Play review/publishing controls may still delay delivery;
a successful upload is not a review approval.

Deployments share a concurrency group with `cancel-in-progress: false`.
GitHub may replace pending runs and does not guarantee FIFO order. A final
guard rejects runs older than a newer CD run, even if that newer run failed.
Stale branch SHAs cannot upload. Do not edit the same Play track manually
while an upload is active.

Manual retry: Actions > Closed Testing CD > Run workflow, select
**main-staging**, and enter `ci_run_id` from the successful **push CI** URL
`.../actions/runs/<id>` for its current SHA. Prefer a fresh dispatch over
rerunning an older workflow. PR run IDs and stale commits are rejected.

### Production: cd-production.yml

Manual dispatch only. Choose **main** and supply a successful push CI run ID
for the exact current main SHA. The production environment requests configured
reviewer approval. Preflight rejects PR/fork CI, failures, other branches and
stale SHAs. It only records a summary: **no build, no Play credentials,
no upload, no public release**, even after approval. Merging main runs CI only.

## GitHub Settings: One-Time Setup

1. Settings > Actions > General: enable Actions and allow the pinned actions
   from `actions/*`, `subosito/flutter-action` and
   `r0adkll/upload-google-play`. Keep default GITHUB_TOKEN read-only.
   CI uses contents read; CD adds actions read. No write permission is needed.
2. Settings > Environments: create **staging** and **production**.
   Add the six secrets and track variable below to **staging**.
3. Add staging reviewers if desired. Under deployment branches/tags, allow
   **main-staging and the repository default branch**: automatic workflow_run
   executes from the default branch, although checkout uses the independently
   verified staging SHA. Protect both branches; do not allow arbitrary refs.
4. Restrict production deployments to **main**. Enable Required reviewers and
   prevent self-review where your GitHub plan supports it. No production
   secrets are needed in this phase. Approval alone cannot publish.
5. Settings > Rules > Rulesets (or Branches > Branch protection): protect
   main-dev, main-staging and main. Require PRs, reviews, resolved conversations,
   up-to-date branches, and GitHub Actions check **Format, Analyze, Test, Build**.
   Select the actual check after its first run registers it. Disallow force
   pushes/deletion and avoid bypasses. Review workflow changes carefully.
6. Bootstrap the new workflow definitions onto the **default branch** via a
   reviewed PR before expecting automatic CD: GitHub only triggers workflow_run
   when its workflow file exists there. Keep definitions on the development
   and staging branches as well. An initial merge to main (if default) cannot
   auto-publish. Do not rename branches or change the branch model.

### Staging Secrets and Variables

| Type | Name | Value |
| --- | --- | --- |
| Secret | `ANDROID_UPLOAD_KEYSTORE_BASE64` | Base64 of the EXISTING upload keystore bytes |
| Secret | `ANDROID_STORE_PASSWORD` | Existing store password |
| Secret | `ANDROID_KEY_PASSWORD` | Existing key password |
| Secret | `ANDROID_KEY_ALIAS` | Existing upload key alias |
| Secret | `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Full service-account JSON key, NOT base64 |
| Secret | `PRODUCTION_ENV_BASE64` | Base64 of the existing production env file bytes |
| Variable | `PLAY_CLOSED_TRACK` | Exact Play API ID for the closed track |

Use `alpha` or a configured custom closed track's **API identifier**, not its
display label. The guard permits letters/digits/underscore/hyphen and rejects
production, beta/open, internal, internalsharing, multi-track lists and
form-factor-prefixed tracks. There is no default target.
`PLAY_RELEASE_STATUS` is not used; the workflow explicitly uses completed.

The existing `.env.production` remains ignored/untracked. It must contain
a valid HTTPS `API_BASE_URL` or `BACKEND_BASE_URL` fallback in the existing
config format. Keep private build inputs in secrets, but never embed server
credentials in Flutter defines: compiled values are extractable from the app.
Do not enable temporary diagnostic logging for a distributed release.

To prepare base64 on Windows without printing secrets to the terminal, use
trusted local paths and paste into the corresponding GitHub secret editor:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes('D:/secure/existing-upload-key.jks')) | Set-Clipboard
# Paste into ANDROID_UPLOAD_KEYSTORE_BASE64, then repeat for configuration:
[Convert]::ToBase64String([IO.File]::ReadAllBytes('.env.production')) | Set-Clipboard
# Paste into PRODUCTION_ENV_BASE64; clear the clipboard afterward.
Set-Clipboard -Value ''
```

Never attach keys/passwords to logs or issues. Rotate an exposed service-account
key. Upload-key changes require Play's reset process, not silently generating
a replacement identity.

## Play Console: One-Time Setup

1. Create Nexlingo in your developer account. Its production package must be
   **app.nexlingo**, not the dev/staging variants.
2. Enable/accept **Play App Signing**. Register the existing upload certificate
   and verify its fingerprint against the upload keystore. CI never generates
   a new key or falls back to debug signing.
3. Testing > Closed testing: create/select the track, record its exact API ID,
   add a tester email list or Google Group. Configure PLAY_CLOSED_TRACK in GitHub.
   Share the opt-in URL when the release is available.
4. Complete required setup: store listing, app access, content rating, target
   audience, ads declarations, data safety, privacy policy, countries and any
   developer-account/app-specific requirements displayed in Play Console.
5. **Upload the first signed production AAB manually** and complete the initial
   closed release/setup. The upload action requires the package to exist in
   Play already. Keep this bootstrap code below the first CI code: current
   pubspec build number is 1, CI starts at 101. Use the build command below
   with build number 1 and existing local signing/config. These are manual
   instructions, not commands executed by this task.
6. In Google Cloud, enable **Google Play Android Developer API**, create a
   service account and its JSON key. Do not grant broad project-owner access.
   Put the complete JSON in the staging environment secret.
7. Play Console > Users and permissions > Invite new user: enter that service
   account email. Grant access only to Nexlingo, with permissions to view app
   information and **release apps to testing tracks**, plus track management
   if required. Do NOT grant public production release permission. This is a
   second guard against accidental public publishing.
8. Resolve first-release/draft/setup requirements before CD. If Play rejects
   completed, finish setup/review in Console; do not target production or
   weaken CI. Availability remains subject to Play review and publishing controls.

See the [upload action's prerequisites and inputs](https://github.com/r0adkll/upload-google-play),
Google's [track/status reference](https://developers.google.com/android-publisher/tracks)
and [service-account setup](https://developers.google.com/android-publisher/getting_started).

## Signing, Build and Traceability

CD writes the existing key to `android/app/upload-keystore.jks` and generates
`android/key.properties` with `storeFile=upload-keystore.jks`. Store paths
resolve relative to android/app, preserving the current Gradle convention.
The template is `android/key.properties.example`; absolute local paths remain
supported (use forward slashes on Windows). Real local signing files are
not modified.

Missing secrets/track fail before build. Base64, service-account JSON and
HTTPS config are validated without printing values. Existing Gradle release
validation rejects missing/unreadable signing configuration; Gradle validates
password/alias as well. There is no unsigned or debug fallback.

CD builds:

```bash
flutter build appbundle --flavor production --release \
  -t lib/main_production.dart \
  --dart-define-from-file=.env.production \
  --build-name="$BUILD_NAME" --build-number="$BUILD_NUMBER"
```

BUILD_NAME is the pubspec version; BUILD_NUMBER follows the strategy below.
For a manual build, prefix with `fvm` and supply explicit values.

Output: `build/app/outputs/bundle/productionRelease/app-production-release.aab`.
Only this AAB is saved in
`nexlingo-production-<full SHA>-<version code>-closed`, retained for 30 days.
Saving happens before Play upload so a Play failure still leaves the candidate.
The Actions summary records branch, SHA, version name/code, source CI ID,
CD run number/attempt/URL and track. Play notes record short SHA, version and
code. An artifact alone does not prove upload success; inspect the Play step.

An always-run cleanup removes temporary signing properties/keystore,
production env and service-account JSON from the ephemeral runner. None is
uploaded. Existing ignores cover `.env.production`, `android/key.properties`,
`*.jks` and `*.keystore`.

## Version Codes and Promotion

**versionCode = Closed Testing CD github.run_number * 100 + run_attempt**.

Run 1 attempt 1 is 101; attempt 2 is 102; run 2 starts at 201.
Attempts 1-99 are allowed; Android's 2,100,000,000 limit is enforced.
Skipped/failed runs consume numbers; gaps are harmless.

Serialized uploads and the pre-upload newer-run guard reject historical reruns
that would publish lower codes. Prefer fresh dispatches. A newer rejected or
cancelled run can supersede an older candidate too; dispatch again for the
currently tested staging head. Run numbers belong to this workflow: do not
delete/recreate/reset it, introduce another publisher, or manually upload
arbitrary larger codes without migrating above Play's highest used code.

Phase 2 should **promote the exact QA-approved Closed Testing artifact and
version code**, not rebuild the main merge commit with a competing counter.
The main merge SHA can differ from staging; future approval must link the
approved staging SHA/artifact to that merge. Public promotion is intentionally
not implemented. Any future separately built releases need a coordinated
cross-track numbering strategy.

GitHub's [workflow_run reference](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_run)
explains default-branch behavior and privileged-run security. CD does not
restore PR-populated caches or consume PR-provided artifacts.

## First Safe Deployment

1. Complete GitHub/Play setup, including the initial manual Play upload.
2. Ensure workflows exist on the default branch and main-staging.
3. Review/merge feature -> main-dev, pass CI; PR main-dev -> main-staging.
4. Merge after PR checks. Wait for **push CI on the resulting staging SHA**,
   not just PR merge-ref CI. Avoid changing staging during this deployment.
5. Approve staging if configured. Verify SHA/code in CD's summary and the
   matching closed release in Play; finish any Play review/publish requirement.
   Have an opted-in tester install it.
6. If bootstrap missed the automatic trigger, manually dispatch from
   main-staging with that successful push CI run ID. Never bypass the gate.
7. After QA, PR staging -> main. Production remains preflight-only pending
   explicitly approved Phase-2 work.

## iOS and Recovery

iOS remains manual on macOS/Xcode; this task adds no iOS CI/CD. Configure
bundle ID, signing team/provisioning outside git, validate through TestFlight,
and include `-t lib/main_production.dart --dart-define-from-file=.env.production`
for production builds. Preserve symbols when obfuscation is enabled.

Do not attempt a Play downgrade by re-uploading a lower code. Halt a bad
release where Play permits, then ship a corrected candidate with a greater
code. Check backend compatibility before reusing older application code.
Archive approved AABs/traceability separately if needed beyond the 30-day
GitHub retention window.
