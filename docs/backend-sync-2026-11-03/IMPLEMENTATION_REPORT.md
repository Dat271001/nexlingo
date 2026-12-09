# Backend sync implementation report — 2026-11-03

## Baseline

- Clean `main-dev`, fetched `origin/main-dev`, both at `067a1aaaef81869c9681fbb9250c6b707e9f7d7c`.
- Working branch: `feature/nexlingo-backend-sync-2026-11-03`, created from origin/main-dev. No push/merge/deploy/version changes authorized or performed.
- Supplied Big Update v2, OpenAPI 10, all five dated mobile changelogs, notification and classroom guides inspected.
- CodeGraph is available and used for source/call-path/impact inspection. Installed Superpowers/UI specialist skills were not found; use repository product/design/spec workflow. No skill execution is claimed.
- Flutter/Dart: explicit FVM SDK `C:/Users/HP/fvm/versions/3.44.2/bin/`; local `.fvm/flutter_sdk` directory is unusable and PATH points to another SDK.

## Scope and progress

See [AUDIT_MATRIX.md](AUDIT_MATRIX.md). Matrix created before application edits. Existing aligned features were preserved. User confirmed automatic login after registration OTP, superseding the earlier success-card/login flow.

Implemented phases: auth/session; final report/options/error recovery and notifications; pronunciation details/TTS/rate limits and Placement query fix; GENERAL goal text. No dependency/version change or Home/header redesign.

## Phase B — authentication

- Verified registration now uses the same guarded token/session establishment as login/OAuth and routes using the returned onboarding snapshot. Registration/resend remain anonymous. Existing six-cell OTP is reused.
- Email-only errors 1006, 1012–1017, 2002/2003 have typed localized recovery. JSON `data.retryAfterSeconds` supplements Retry-After. Expired pending registration permits registering again; a revoked reset grant cannot be reused. Resend countdown is visible. Successful password recovery returns the verified email to Login.
- `flutter pub get`: passed with SDK 3.44.2, no dependency changes.
- Initial authentication/network/router run: 487 passed, two old assertions expected a bare Resend label; updated them for the required countdown. Focused auth rerun: 36 passed. Router registration/reset rerun (`--name 'registration|Register verifies|Forgot password'`): 3 passed. Additional revoked-grant/expired-registration tests and auth render run: 22 passed.
- Render command: `flutter test --no-pub test/features/authentication/presentation/bloc/email_otp_flow_test.dart test/features/authentication/presentation/forgot_password_page_test.dart --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/backend-sync-2026-11-03/auth`. Inspected Vietnamese 320px/2x OTP render: wrapping email, countdown, controls readable without overflow. Live email delivery not exercised.
- Changed Dart formatted only. Final analyzer/regression/build results are below.

## Phase C — final assessment and notifications

- Added only documented skipped/placementSkipped/inTest/lowEvidence flags; missing or skipped evidence does not produce a CEFR comparison. Existing pending/report content and session lifecycle remain intact.
- Added optional next-roadmap settings using OpenAPI `NextRoadmapRequest`: CEFR, 5–120 daily minutes, documented focus skills. Unknown achieved CEFR does not produce a guessed target. The dialog returns settings only on explicit confirmation, validates before submission, wraps labels/errors, and scrolls on small screens.
- Codes 4000/4001/5104 are definite rejections and permit corrected explicit submission. Existing 5103/ambiguous-response reconciliation and version/readiness checks remain unchanged.
- FINAL_REPORT routes to a positive assessmentId; FINAL_TEST routes to eligibility. FCM preserves these intents through signed-out cold start, then uses authenticated report/eligibility retrieval. Existing duplicate suppression and account replacement clearing remain in force.
- No new report-history tab: existing Progress history is a daily activity timeline; report list repository support was already present.

## Phases D/E — pronunciation, Placement and learning goals

- Canonical protected TTS URLs now use existing authenticated Dio byte download/temp-file playback, never a token query parameter. Token refresh uses the existing interceptor; session revisions guard late results and temporary-file cleanup.
- IPA still submits query exampleWordId plus multipart audio. Added real-file size/nonempty/MIME validation (WAV/WEBM/OGG, <=5 MiB), nullable syllables/levels and phoneme correction fields. Existing semantic color/null-stress behavior retained.
- Placement pronunciation now sends sessionId/questionId/submissionId in query and audioFile in multipart as declared by OpenAPI. Final pronunciation already used that shape. Separate assessment syllable/phoneme detail DTOs do not assume IPA-only level/color fields; answer reveal rules unchanged.
- IPA 429 shows backend context and supplied retry seconds. Accepted practice invalidates only stats/summary/learningProgress in the shared cache, in addition to existing IPA invalidation. Rejected submissions do not invalidate these summaries; unrelated profile cache stays fresh. No client-side streak/XP awards.
- GENERAL goals now expose optional max-200 text; other goals omit this field. Existing form, enum, repository and validation reused.
- Existing Classroom, Reading/Listening/Grammar, Google OAuth and premium code preserved and covered by regression tests.

## Final validation

Commands below use `flutter`/`dart` as shorthand for the `.bat` executables in `C:/Users/HP/fvm/versions/3.44.2/bin/`. Logs and captures are local ignored artifacts; this report and tests are committed.

| Command / check | Result |
| --- | --- |
| `flutter pub get` | Passed; no dependency changes |
| `dart format --output=none --set-exit-if-changed <changed Dart files only>` | **54 files, 0 changed**, exit 0; final check scoped to branch diff, no unrelated formatting |
| `flutter analyze --no-pub lib test` | No issues found; `artifacts/backend-sync-analyzer-final.log` |
| `flutter analyze --no-pub` | Nonzero solely from four pre-existing findings in ignored `artifacts/ui-review/rive-mascot/profile_fixture.dart`: two unused fields, one unused import, one prefer_const_constructors. Kept unrelated fixture unchanged; `artifacts/backend-sync-analyzer-root.log` |
| `dart analyze test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart test/features/final_assessment/next_roadmap_options_test.dart` | No issues found after final test additions |
| `flutter test --no-pub test/features/final_assessment test/features/notifications test/features/pronunciation test/features/onboarding test/features/placement_test test/features/goal_survey test/features/classroom test/features/skill_practice test/features/progress test/features/premium test/core/network test/features/authentication test/app/notification_scope_test.dart test/app/router/app_router_test.dart` | **1,445 passed**; `artifacts/backend-sync-regression.log` |
| `flutter test --no-pub test/features/vocabulary/presentation/learning_overview_test.dart test/features/home test/features/final_assessment/final_assessment_pages_test.dart` | **249 passed**, including reported CI 320px/1.6 EN/VI cases and new skipped-report assertions; `artifacts/backend-sync-home-layout-regression.log` |
| `flutter test --no-pub test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart` | **32 passed**, including accepted/rejected summary invalidation; `artifacts/backend-sync-ipa-cache-final.log` |
| `flutter test --no-pub test/features/final_assessment/next_roadmap_options_test.dart --dart-define=NAVIGATION_CAPTURE=true --dart-define=NAVIGATION_CAPTURE_DIR=artifacts/ui-review/backend-sync-2026-11-03/final-dialog` | **3 passed** after final validation/layout fix; screenshots inspected |
| `git diff --check` | Passed |

Test counts are per run and overlap; they are not a sum of unique tests. Focused intermediate results (including 146 final/notification tests and 7 IPA/dialog render tests) were superseded by the broader runs above.

### Rendered review and performance

- Inspected OTP at 320px/2x Vietnamese, next-roadmap options/validation/scrolled skills at 320px/1.6 EN/VI, and IPA results/actions at 320px/1.6 with light/dark widget coverage. Corrected clipped option labels and validation error wrapping/stale validation during review.
- Captures: `artifacts/ui-review/backend-sync-2026-11-03/{auth,updated,final-dialog}/`. IPA text remains raw Unicode in DTO/widget assertions; the Flutter test Roboto subset lacks a few IPA glyphs (for example ʊ/ʌ). Full platform-font glyph rendering needs device review; no claim that the screenshot verifies those glyphs.
- Reused existing controllers, disposal, session-scoped caches, submit locks and audio lifecycle. Added no build-time fetch, uncontrolled polling, global repaint loop or dependency. No device frame-time/FPS measurement was performed, so 60fps is not claimed.

### Production build

`flutter build appbundle --release --flavor production -t lib/main_production.dart --dart-define-from-file=.env.production`

Final production build **passed, exit 0** (221.4 seconds; Flutter reports 162.7 MB), from code commit `dee88c1a6e648678d4de734a433fa89e888847a9`. Same production flavor/entrypoint/defines, no version override; secrets were not printed. Log: `artifacts/backend-sync-production-build-final.log`.

- Artifact: `build/app/outputs/bundle/productionRelease/app-production-release.aab`.
- SHA-256: `41b7355c3f784ac0a3335aa00f90a0daa9019cf1179fae03ec2dd5f10306891f`.
- `java -jar <temp>/nexlingo-backend-sync-bundletool-1.18.3.jar validate --bundle=build/app/outputs/bundle/productionRelease/app-production-release.aab`: **exit 0**. Official Google bundletool release download verified against its published SHA-256. Log: `artifacts/backend-sync-bundle-validation.log`.
- Bundletool manifest inspection: package `app.nexlingo`, versionName `1.0.0`, versionCode `1`, matching unchanged `pubspec.yaml` version `1.0.0+1`.
- Existing plugin Built-in Kotlin migration / Java 8 deprecation and web-only asset skip warnings do not fail the build. Device installation/AAB-derived UI equivalence was not exercised.

## Personal information follow-up (2026-11-04)

- Confirmed supplied OpenAPI exposes `POST /api/v1/upload-image`: multipart
  `file`, images up to 5 MB, URL in `data.url`. This follow-up checks upload
  availability; it does not add an image picker.
- Personal information now loads `GET /api/v1/users/me` and edits name/optional
  phone via `PUT /api/v1/users/me`, retaining the current avatar URL. Email stays
  read-only. Backend-returned identity updates profile cache/session and secure
  display information without reverting refreshed credentials.
- Existing shared form/buttons, banners, discard dialog and responsive app bar
  are reused. Failed saves retain drafts; pending saves block duplicate submits
  and Back. Account changes invalidate late results.
- Validation: 155 profile/auth/data tests and 3 production router tests passed;
  full `lib test` analyzer and final focused analyzer passed. Formatting and
  diff checks passed. Light/dark rendered captures reviewed, including 320px
  width at 1.6 text scale. Logs: `artifacts/profile-update-tests-final.log`,
  `artifacts/profile-update-router-final.log`,
  `artifacts/profile-update-analyzer-final.log`.
- See [implementation contract and verification](../superpowers/specs/2026-11-04-personal-information-update.md).
  No live backend write or device performance result is claimed for this follow-up.

## Local commits

- `f585fb6` — auth/session and email recovery (includes initial audit/spec).
- `5381ca9` — assessment settings/evidence/notifications and shared EN/VI upgrade labels.
- `77d2a3c` — pronunciation contracts/results/TTS/cache and Placement multipart identifiers.
- `dee88c1` — optional GENERAL goal text.
- Final documentation commit records audit/verification on the same feature branch. Nothing was pushed or merged.

## Backend ambiguities and internal-test checklist

OpenAPI resolved shorthand TTS/profile/upload/IPA paths and multipart locations. No fake endpoint was introduced. `mobile_api.md` and `final_assessment_mobile_guide.md` were absent; flexible report JSON nesting and deployed completion replay/5101 semantics remain NEEDS_VERIFICATION, not passed.

Before recommending a Play rollout:

1. Exercise real registration delivery/wrong/expired/resend limits → auto-login, Google login, reset → prefilled login, logout/relogin and revoked-token refresh.
2. Check protected TTS after access-token rotation, actual WAV/WEBM/OGG acceptance, microphone/player lifecycle and AI 429 on Android.
3. Force-close/resume Final Test; verify real PENDING/skipped/low-evidence report examples, ownership failure, next-roadmap 5103/ROADMAP_GENERATING, and backend-confirmed readiness refresh.
4. Open FINAL_REPORT/FINAL_TEST from foreground/background/cold signed-out states and switch accounts; confirm no wrong-account report content.
5. Install an AAB-derived production APK set on a test device, compare with the same-flavor APK, review EN/VI large text and full IPA glyphs, measure frame pacing, and exercise Play test purchases. No device installation, purchase or store upload is claimed by this change.
