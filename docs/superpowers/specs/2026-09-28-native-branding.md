# Native Mobile Branding

Approved scope: user's production icon/splash brief and explicit approval for
deterministic pixel extraction instead of AI redrawing. Original source remains
untouched. No suitable UI specialist or Superpowers skill is available here.

## Contract

Entry: launcher icon -> OS launch screen -> existing Flutter startup/router.
Purpose: recognizable NexLingo branding before Flutter's first frame.
Native actions/data/errors: none; no spinner, network dependency, timer or
retained splash. Native removal follows the existing Flutter lifecycle.
Affected surfaces: Android legacy/adaptive/themed launcher, iOS AppIcon,
Android pre-12 and 12+ splash, iOS LaunchScreen. App UI/routes are not redesigned.
Light/dark: white splash in both. Shapes/scales: padding protects N and cap in
launcher masks; splash stays compact. No new product or backend behavior.

## Implementation And Verification Plan

1. Inspect source, manifests/themes, asset catalogs and package support.
2. Extract original mark, derive opaque master, transparent adaptive foreground,
   monochrome and blue splash silhouettes; document reproducible generation.
3. Generate Android/iOS resources with flutter_launcher_icons 0.14.4 and
   flutter_native_splash 2.4.8, scoped to mobile only.
4. Inspect mask previews, alpha/safe-circle bounds, iOS catalog slots, XML/plist
   resource references, white dark-mode splash and unchanged original hash.
5. Run Flutter analyzer and diff whitespace validation. Device cold-launch QA
   remains manual; desktop previews do not prove native runtime appearance.

## Verification

- Source SHA-256 unchanged; no AI output included in the project.
- Original N/cap contours and shading retained via deterministic pixel masking.
- Adaptive foreground radius 303.1px and monochrome radius 302.5px fit within
  the 312.9px safe circle. Android 12 splash radius 213.2px is below 384px.
- Five Android density sets and all 25 iOS AppIcon catalog slots validated.
- Rendered previews inspected for circle, squircle, rounded-square, teardrop,
  iOS and 320/390/430px splash footprints; N/cap remain visible.
- flutter_launcher_icons 0.14.4 overwrites the unrelated Xcode Swift asset-symbol
  boolean. The documented finalizer restores that exact setting after generation.
- No application Dart, boot logic, routes or product UI layout changed.
- `fvm flutter analyze`: no issues (88.2s). `git diff --check`: clean, including
  a separate whitespace scan of new text files. No Dart formatting needed.
- No full suite, APK build, device profiling, commit, push or merge performed.
