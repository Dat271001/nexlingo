# Safe Production App Size Optimization

## Scope And Git

- Date: 2026-11-05.
- Original branch: `main-dev`; working tree was clean.
- Base commit: `927d6b2c4e7d847dd30f389c63fe3ebe43cac1a9`.
- New branch: `chore/nexlingo-safe-app-size-optimization`.
- No merge, push, dependency upgrade, signing change or business/UI change.
- User-approved scope: exclude only verified-unused resources from packaging.
  Repository originals, active image bytes and all animations are preserved.

Modified files:

- `pubspec.yaml`: runtime asset declarations only.
- `test/shared/widgets/production_asset_bundle_test.dart`: asset manifest and
  loadability regression tests, including dynamic path families.
- `tool/measure_android_size.ps1`: reproducible, read-only archive measurements.
- `.gitignore`: keep local size artifacts and configuration-bearing logs private.
- This report: evidence, measurements and remaining verification boundaries.

## Audit Before Packaging Changes

Reviewed `pubspec.yaml`, locked dependency graph (`flutter pub deps --json`),
Android Gradle/flavors/properties, native plugin registration, asset consumers,
native branding generators/configuration, CI, Rive implementation and historical
`C:/Users/HP/.flutter-devtools/apk-code-size-analysis_01.json`.
CodeGraph was used before source exploration. No applicable installed Superpowers
or Flutter optimization skill was available; existing Flutter/Gradle/.NET tools
were sufficient. No extra tools or packages were installed.

The historical report has 120,075,808 native-library bytes across three ABIs
and 49,570,930 asset bytes. It is context only, not the comparable baseline for
this change. A fresh production build is used below.

### Dependency And Native Findings

| Component | Classification | Evidence / decision |
| --- | --- | --- |
| `google_mlkit_translation` | VERIFIED_REQUIRED / functionality risk | `SpeakingEntry` passes `MlKitTranslationService.new` into `SpeakingPage`; `SpeakingTranslationCubit` owns translation/disposal; the message translation action still exists. A temporarily hidden control does not prove the capability can be deleted. Keep. |
| `libtranslate_jni.so` | TRANSITIVE_REQUIRED | Plugin Gradle declares `com.google.mlkit:translate:17.0.3`; its cached AAR contains the library. `GeneratedPluginRegistrant` registers `GoogleMlKitTranslationPlugin`. Keep, no JNI exclusions. |
| `google_mlkit_commons` | TRANSITIVE_REQUIRED | Required by the translation plugin. Keep. |
| `rive` / `rive_native` | VERIFIED_REQUIRED / TRANSITIVE_REQUIRED | `NexLingoMascot` -> `MascotController.load` -> `rive.File.decode`; native plugin registered. `Factory.flutter` does not make the native runtime optional. Keep. |
| Flutter engine / Dart AOT | VERIFIED_REQUIRED | Production runtime and application code. Keep all supported ABIs. |
| Cupertino font | VERIFIED_REQUIRED | `progress_skill_link.dart` uses `CupertinoIcons` via Flutter; absence of a direct package import is not evidence of non-use. Existing font tree shaking remains enabled. |
| `go_router_builder` | NOT_BUNDLED as application code | Build-time generator, no runtime import/native plugin. Keep rather than change dependency classification for negligible package-size benefit. |
| Other direct runtime dependencies | VERIFIED_REQUIRED | Imports include generated API/DI code and platform interfaces; no safe unused native package found. No dependencies removed. |
| Development generators/test tools | NOT_BUNDLED | Not runtime assets/native production plugins. Keep tools and lockfile unchanged. |

Plugin graph also retains audio session/recording/playback, permissions, image
picker, Firebase Core/Messaging/Crashlytics, Play Billing, secure storage,
preferences, cache SQLite, connectivity, file opening, URL launching, package
info and path-provider/JNI integrations. No native dependency was excluded.

Release packaging already uses Flutter's default R8 minification/resource
shrinking (`FlutterPlugin.kt` in the pinned SDK; confirmed by production
`mapping.txt`, `usage.txt` and `resources.txt`). Keep these defaults, ProGuard,
min/target SDK, signing, Firebase and billing configuration unchanged. Existing
native debug-symbol bundle metadata is retained; it is not an installed runtime
library and must not be counted twice in native totals. Supported production
ABIs remain `arm64-v8a`, `armeabi-v7a`, `x86_64`.

### Resource Findings And Dynamic References

- No byte-identical duplicates found among repository assets (SHA-256 audit).
- `LearningArtwork.assetPath` constructs paths from a finite enum: retain all
  ten values, including XP/mastery/assignment and pronunciation artwork.
- Home banners use three local `_BannerData.image` values, not backend paths.
  The old game banner is no longer in this list.
- Practice cards explicitly use `*_wide.png`; Speaking still uses
  `practice_speaking.png`. The old vocabulary/pronunciation images are unused.
- `HomeSeasonPresentation.artwork` builds four seasonal paths: retain all four.
- `CourseCoverResolver` uses a six-item local list and fallback: retain all six.
- Game feedback dynamically chooses `game_correct.wav` / `game_incorrect.wav`:
  retain both and keep the audio implementation unchanged.
- No runtime `AssetManifest` enumeration, native Flutter-asset lookup or
  background loader was found that consumes the proposed exclusions. Asset
  loading entry points, generated/native registration and dynamic resolvers
  were reviewed in addition to literal searches.
- Native launcher/splash XML and density variants stay untouched. They are
  separate Android resources, not consumers of the duplicated Flutter assets.
- `assets/rive/image.png` is VERIFIED_REQUIRED: loading/error/reduced-motion
  fallback and Premium artwork. `nexlingo_mascot.riv` is active. Keep both.
- SVG icons and their license remain. No custom font declarations were removed.
- Test fixtures/design sources are not Flutter asset declarations. The two
  accidentally bundled README files are source documentation only.

## Reproduction

Run from the repository root with the pinned FVM SDK, the same local
`.env.production`, existing signing identity and installed Android toolchain:

```powershell
fvm flutter build appbundle --release --flavor production -t lib/main_production.dart --dart-define-from-file=.env.production
Copy-Item build/app/outputs/bundle/productionRelease/app-production-release.aab artifacts/app-size-optimization/baseline.aab
./tool/measure_android_size.ps1 -Archive artifacts/app-size-optimization/baseline.aab -Output artifacts/app-size-optimization/baseline.json
# Apply the pubspec-only runtime packaging change; repeat the identical build.
fvm flutter build appbundle --release --flavor production -t lib/main_production.dart --dart-define-from-file=.env.production
./tool/measure_android_size.ps1 -Archive build/app/outputs/bundle/productionRelease/app-production-release.aab -Output artifacts/app-size-optimization/optimized.json -BaselineReport artifacts/app-size-optimization/baseline.json
```

The measurement script reads ZIP entries, reports compressed archive size and
uncompressed component sizes, and hashes each entry for before/after comparison.
It does not change either archive. These reports are not Flutter DevTools AOT
symbol-level reports. No extra `--analyze-size`/single-ABI build is substituted
for the actual production AAB comparison. Native totals include `libapp.so`;
Dart AOT is also shown separately and must not be added to those totals again.
Google Play device-download size cannot be inferred from the universal AAB.

Local logs/reports/binaries are ignored under `artifacts/app-size-optimization/`:
build logs can contain environment configuration and should not be published.

## Verified Exclusions

All entries below are VERIFIED_UNUSED **at runtime**. Only their Flutter asset
declarations are removed; the files stay at their original repository paths.
Thus native generators, design history and the approved brand source survive.

| File (under `assets/` unless noted) | Original bytes | Evidence / affected surface |
| --- | ---: | --- |
| `images/home_banner_games.png` | 1,266,924 | Home has exactly three local banner entries: vocabulary, speaking, pronunciation. No fourth game banner or dynamic source consumes this image. |
| `images/practice_pronunciation.png` | 1,496,329 | Practice explicitly uses `practice_pronunciation_wide.png`. Not a `LearningArtwork` enum value or other runtime reference. |
| `images/practice_vocabulary.png` | 1,493,464 | Practice explicitly uses `practice_vocabulary_wide.png`. Not a dynamic artwork value or other runtime reference. |
| `logo/logo_app_source.png` | 1,255,087 | Input to `tool/generate_branding.py` only. Preserve approved source. |
| `logo/generated/nexlingo_app_icon.png` | 229,633 | Launcher generator input, native generated resources remain. |
| `logo/generated/nexlingo_adaptive_foreground.png` | 183,135 | Adaptive launcher generator input; native density resources remain. |
| `logo/generated/nexlingo_monochrome.png` | 25,799 | Themed launcher generator input; native resources remain. |
| `logo/generated/nexlingo_splash_android12.png` | 32,071 | Native splash generator input; Android 12 drawable resources remain. |
| `logo/README.md` | 2,624 | Branding instructions, no runtime reader. |
| `images/seasons/README.md` | 5,842 | Artwork documentation, seasonal enum only loads `.jpg`. |
| `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (Flutter duplicate only) | 13,772 | No Dart consumer; original native launcher resource remains packaged by Android. |
| **Total file payload** | **6,004,680** | Excludes small manifest/signature overhead; not an estimate of Play download size. |

Risk control: preserve all source binaries; restrict runtime changes to pubspec
declarations; test actual bundled assets including every dynamic artwork family;
compare retained ZIP entry hashes. No resampling, conversion, new asset loader,
remote image dependency or UI fallback is introduced.

When adding root-level image artwork later, add its explicit `pubspec.yaml`
entry. Do not restore the broad `assets/images/` or `assets/logo/` declarations:
they would re-bundle the preserved source-only files. The regression test fails
if a repository asset has neither a bundle entry nor an explicit reviewed
source-only classification.

## Baseline Comparison

Both builds used Flutter 3.44.2 / Dart 3.12.2 and the production command above.
Values below are bytes; component sizes are uncompressed ZIP entry sizes.

| Metric | Before | After | Difference |
| --- | ---: | ---: | ---: |
| Production AAB archive | 176,629,801 | 171,335,734 | -5,294,067 |
| Native libraries, all three ABIs | 141,384,596 | 141,384,596 | 0 |
| ARM64 native libraries | 48,594,112 | 48,594,112 | 0 |
| Flutter assets, including manifest/fonts | 49,637,170 | 43,631,439 | -6,005,731 |
| Dart AOT (`libapp.so`, all three ABIs) | 40,323,436 | 40,323,436 | 0 |
| Estimated Play download size | Not measured | Not measured | Not available |
| APK size | Not built for this comparison | Not built for this comparison | Not available |

AAB: **168.447 MiB -> 163.398 MiB**, a **5.049 MiB / 2.997%** reduction.
The 11 excluded file payloads total 6,004,680 uncompressed bytes; Flutter's
asset manifest also shrank by 1,051 bytes. ZIP compression and signatures account
for the different final archive delta. This is not a Play download-size claim.

SHA-256:

- Baseline: `70c73cafa111844d1bc786d6e2b325e1d9d56a485e45c58bb2790977c765337f`.
- Optimized: `a3eb7747e85c61f24e849a54e24a37aa0fa20c66554ebf68f20e5b418c723f7b`.

Archive comparison: 11 removed entries, no added entries, 436 byte-identical
entries and six changed entries. Every retained image/audio/Rive/font entry,
every native library (including Dart AOT), DEX, native drawable and Android
manifest is byte-identical. Changed entries are `AssetManifest.bin`,
`base/assets.pb`, `base/resources.pb` and three signing manifest/signature files.
The generated resource table has the same byte length but a different hash;
no semantic equivalence claim is made for that protobuf without device review.
Native debug-symbol metadata remains unchanged. Neither active image quality
nor supported ABI coverage was reduced.

## Validation Results

| Check | Result / evidence |
| --- | --- |
| Baseline regression test (before exclusion) | Expected failure: detected the 10 source-only `assets/` files; dynamic-family preservation test passed. `asset-test-before.log`. |
| Complete Flutter suite | **3,034 passed**, exit 0, `flutter test --no-pub --concurrency=2 --reporter expanded`; `tests.log`. |
| Runtime asset checks | Both new tests pass; every retained repository runtime asset loads nonempty bytes; dynamic enums/resolvers and mascot fallback remain. |
| Native Rive widget tests | Real binary/state machine loads; enum modes, lifecycle pause/resume, reduced-motion fallback and disposal tests pass in the full suite. |
| Broad regression coverage | Router, auth, classes, roadmap, Home, vocabulary/game audio, translation service, notifications, billing, profile and shared-widget tests are included in the passing suite. They are not live production-service tests. |
| `flutter analyze` (whole local directory) | Two pre-existing `unused_field` warnings in ignored `artifacts/ui-review/rive-mascot/profile_fixture.dart` (`_vocabulary`, `_homeKey`). Not modified or suppressed. `analyze.log`. |
| `flutter analyze --no-pub lib test tool` | **No issues**, exit 0; `analyze-source.log`. |
| `dart format --output=none --set-exit-if-changed lib test tool` | Passed: 856 files, zero changes; `format.log`. The initial all-paths invocation exceeded Windows command length, so directory arguments were used instead. |
| `git diff --check` | Passed. |
| Production baseline build | AAB generated; repeat confirmation returned exit 0 (`baseline-confirm-build.log`). Initial PowerShell invocation reported exit 1 despite successful Gradle/output, so the explicit native-exit confirmation was run. |
| Production optimized build | **Passed**, exit 0; `optimized-build.log`. Same flavor, entrypoint, defines, signing, ABI list and flags. |
| Archive integrity | All entries decompressed/hashed successfully by `measure_android_size.ps1`; before/after reports retained locally. |
| CI/CD | Local validation above; hosted CI not triggered and no automatic push/merge. Existing built-in Kotlin migration warnings retained, not hidden. |

The pinned SDK already tree-shakes fonts (Cupertino 2,040 bytes; Material
28,188 bytes in the build log). No dependency upgrade was attempted to silence
the existing Kotlin/Gradle migration warning. No symbol upload was enabled.

## Performance And Runtime Boundaries

No runtime code, decoded image sizes, caches, initialization order, rendering,
network requests, retry policy, backend contract or learning behavior changes.
This is a packaging exclusion, not a performance rewrite. Static equivalence
is not a measured startup/FPS/memory claim.

A physical Android 14 device is visible, but it is not automatically reinstalled
with production or used for account-mutating scenarios. Device startup, frame
timings, memory, push delivery, purchases and live backend flows require an
explicitly controlled before/after session; report them as NOT EXECUTED unless
measured. Existing widget/native-Rive tests can still validate bundled assets.

## Final Conclusion

Removed only unused runtime packaging of three obsolete illustrations, native
branding generator inputs, two documentation files and one duplicated Flutter
launcher bitmap. All source assets remain in the repository. No dependency or
feature was intentionally removed, and no active resource was transformed.

The production AAB is 5.049 MiB smaller, the full 3,034-test suite passes, and
production builds successfully. Retained executable and visual resource hashes
support the narrow scope of the change; they do not replace physical-device
performance measurement. Startup/FPS/memory/battery measurements and real-device
production smoke checks are **NOT EXECUTED**, so zero measured regression is
not claimed. Release QA should still cover launcher/splash, onboarding, Home,
Practice, seasonal/course artwork, mascot states, game audio, Speaking,
notifications, authentication and Play purchases on supported devices.
