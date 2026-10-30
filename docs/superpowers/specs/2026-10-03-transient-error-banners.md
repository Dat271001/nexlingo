# Transient Error Banners

Update 2026-10-26: banner Retry below is superseded by
[Billing Banner Feedback](2026-10-26-billing-banner-feedback.md). Recovery now
belongs only to the originating page; error banners have no action callbacks.

Approved direction: the user's request to stop inserting error cards into page
content and use the existing app banner for a few seconds instead. Existing
notification host is the app's Material-styled overlay, with 4.5s error expiry.
No suitable Superpowers/UI specialist skill is installed; repository UX/component
rules apply. This supersedes earlier inline API-error presentation contracts.

## Journey And State Contract

| Surface/state | Presentation | Recovery |
| --- | --- | --- |
| Profile or retained-data read failure | Banner; no inserted error card/gap | Existing pull refresh and banner retry |
| Login/register/password mutation failure | Banner; retain form and input | Existing submit action |
| Placement answer submission failure | Banner, no blocking error dialog; keep answer/recording | Existing Submit and Close/exit confirmation; never auto-resubmit |
| Vocabulary/IPA/Speaking read or action failure | Shared banner, no red/error panel | Existing retry, replay, recording or refresh controls |
| First read failure with no content | Banner, retain Back and a quiet retry action | Same existing request, no automatic mutation |
| Hidden/offstage/disposed screen | No stale notification or action | Notify when visible only if not yet reported |
| Rebuild with same failure | Do not repeat or extend timeout | A later failed attempt may notify again |
| Field validation, learning feedback, pending report | Preserve in-context semantics | Not transport/operation error notifications |

Do not change repositories, auth semantics, retries, backend states or saved data.
Error text stays localized. Banner remains accessible, dismissible and uses shared
tokens; it overlays rather than resizing page content. Retry actions must not run
after the originating widget is disposed. Preserve supported recovery controls
after the banner expires to avoid dead ends.

## Plan

- [x] Inspect shared banner, Profile, auth and feature error surfaces.
- [x] Add lifecycle-aware shared error feedback without inline message layout.
- [x] Migrate Profile and other operation errors; retain validation/status content.
- [x] Update docs, format, focused tests/analyze and inspect a rendered example.

## Verification (2026-10-04)

- Formatted changed Dart files; `git diff --check` passed.
- 236 focused widget tests passed: shared feedback/notifications/state widgets,
  Profile, Login/Register/password change, IPA detail/practice, Speaking history,
  vocabulary catalog and Placement.
- Verified expiry, unchanged content geometry, repeat suppression, retry,
  hidden tabs/routes, stale callbacks and replacement notification ownership.
- Profile banner retry and expiry render checks also passed. Inspected
  `artifacts/ui-review/error-banners-2026-10-04/profile-error-banner.png` and
  `profile-error-expired.png`: banner overlays the header temporarily; account
  actions retain their position and no persistent error card remains.
- `fvm flutter analyze`: no errors/warnings; exits 1 for eight pre-existing info
  lints in `profile_external_links_test.dart` and `roadmap_page_test.dart`.
- No full test suite, APK build, device run, commit or push.
