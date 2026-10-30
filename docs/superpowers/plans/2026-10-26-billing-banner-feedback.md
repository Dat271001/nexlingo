# Billing Banner Plan

## Follow-Up: Native Checkout Owns Errors

- [x] Record user's approval to suppress duplicate app feedback for store errors.
- [x] Preserve typed errors, recovery flags and button unlock without a banner.
- [x] Keep preflight/restore/verification errors visible; no new app sheet.
- [x] Add regression checks for repeated callbacks and subsequent app failures.
- 127 premium tests passed; native Google Play UI is unchanged and cannot be
  restyled by Flutter. No real purchase or APK build performed for this update.

- [x] Inspect billing journey, shared feedback, relevant specs and recovery controls.
- [x] Remove old purchase error UI, consolidate banners and paint busy state first.
- [x] Remove banner Retry plumbing app-wide while keeping page recovery controls.
- [x] Update tests/docs, format/analyze, inspect rendered banner/loading states.

## Verification

- Scoped formatter: 32 files, no remaining changes; `git diff --check` clean.
- `fvm flutter analyze --no-pub lib test`: no issues.
- Repository-wide analyze reports one unrelated, ignored local fixture error:
  `artifacts/ui-review/rive-mascot/profile_fixture.dart:219` lacks HomePage's
  required `progressRepository`. Left this local artifact unchanged.
- 527 regression tests passed across billing, shared notifications, Home,
  Profile, Progress, Roadmap, account setup, Speaking history and IPA practice.
- 70 tests also passed with render capture enabled for billing/shared banners.
  Inspected loading, preflight/store error captures at 390px, 320px/2x text and
  dark mode under `artifacts/ui-review/billing-banner-2026-10-26/`.
- Verified single banner, no error modal/inline panel/action, first-frame busy
  state, duplicate-tap lock, on-page recovery and account-reset ownership.
- No APK build, real Google Play purchase or remote CI run performed.
