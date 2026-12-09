# Personal Information Controls And Photo Access

The user explicitly requests a single compact information frame, an AppBar edit
icon, an avatar-overlay image action, white editable fields and gray read-only
fields. This is a presentation/permission follow-up to the existing November 4
profile update contract, not a new profile API. No specialist skill is installed.

Journey: Settings -> personal information -> AppBar Edit or avatar icon -> local
draft -> explicit Save -> existing upload then PUT -> canonical session identity.
Name/phone are editable; email is not. Avatar selection from view mode enters
editing; cancellation keeps existing identity. Keep existing discard protection.

| State | Behavior |
| --- | --- |
| Loading | Full-body loading until profile and avatar preparation finish; reveal content together |
| View | Centered avatar with 48dp overlay action; one information frame |
| Edit | Matching name/phone/email frames; editable fields white, email gray without lock icon; Save/Cancel below |
| Picking/saving | Busy indicator, duplicate taps/back blocked by current Cubit |
| Failure | Shared banner, draft retained; retry on originating action |
| Photo permission | iOS check/request native Photos authorization; accept limited access |
| Denied/restricted | Do not launch picker; localized banner, settings guidance when permanent |
| Android photo access | Native picker grants selected-file access; no broad storage permission |
| Accessibility | Tooltips, semantic labels, 48dp touch targets, large text/keyboard safe |

Android's system picker is the permission-grant surface for a one-off avatar.
Do not add READ_MEDIA_IMAGES/READ_EXTERNAL_STORAGE just to force an unrelated
permission dialog. iOS enables the existing permission_handler Photos macro and
keeps NSPhotoLibraryUsageDescription. Explicitly enable Android Photo Picker;
promote its already-resolved platform packages to direct dependencies. No camera.

Android follow-up: the connected API 34 device's installed debug APK does not
contain ImagePickerPlugin. A native rebuild/reinstall is required; hot reload
cannot register the new plugin. MissingPlugin/channel errors must not be reported
as denied photo permission. No broad media/storage permission is introduced.

Plan: refactor page-owned scaffold for AppBar action/state; compact information
frame and avatar action; testable native authorization gate; localized errors;
format/analyze, profile/router tests and rendered light/dark small-screen review.

## Previous Verification (Before Follow-Up)

- Scoped analyzer: `flutter analyze --no-pub lib/features/profile test/features/profile`
  passed with no issues. Changed Dart files formatted.
- Profile suite: 83 passed, including native permission ordering, granted/limited,
  denied/permanently denied/restricted, scoped Android selection, overlay entry,
  duplicate selection, existing save/retry and draft-discard behavior.
- Production router tests matching `Profile information`: 3 passed.
- Inspected `artifacts/ui-review/profile-polish-2026-11-04/personal-view-false.png`,
  `personal-edit-false.png`, and `personal-edit-true.png`. The 320px/1.6 dark
  render exposed a truncated floating phone label; labels now wrap above inputs.
- Native permission dialogs/gallery were not exercised on physical iOS/Android
  devices. iOS Photos macro requires a native rebuild/pod install on macOS;
  no iOS compilation is claimed from Windows. No live profile upload performed.

## Android And Unified Loading Follow-Up

- Profile suite: 87 tests passed, including full-body loading before revealing
  fields, matching input decoration, missing native plugin/channel handling and
  explicit Android Photo Picker opt-in.
- Scoped analyzer: no issues. Profile information router tests: 3 passed.
- Reviewed light view and 320px/1.6 dark edit renders under
  `artifacts/ui-review/profile-unified-2026-11-04/`; labels and values wrap,
  fields share outlines/padding, and email alone has the read-only fill.
- Android Gradle reported `Built app-production-debug.apk`; inspected its DEX
  entries and confirmed ImagePickerPlugin is packaged (absent from the previously
  installed APK). The outer shell returned exit 1 despite the successful artifact
  message, so this is artifact verification, not a clean build-exit claim.
- No reinstall without user confirmation; no photo selection/upload on device yet.
