# Personal Information Polish

1. Complete: inspect current profile update/selection flow and design contracts.
2. Complete: account-keyed editor owns the shared scaffold and AppBar edit icon;
   one information frame, locked email, avatar-overlay action and existing Save.
3. Complete: native iOS authorization gate and denial handling; retain Android's
   scoped system picker. Preserve upload/API/session behavior.
4. Complete: scoped analyzer, 83 profile tests, 3 router tests, render review and
   large-text label correction. Device permission-dialog QA remains manual.

See [spec and evidence](../specs/2026-11-04-personal-information-polish.md).

Follow-up requested by user:
1. Complete: full-body loading and avatar preparation before simultaneous reveal.
2. Complete: matching information frames, gray read-only email without lock icon.
3. Complete: explicit Android Photo Picker opt-in and installation error mapping.
4. Complete: 87 profile tests, 3 router tests, scoped analyzer and rendered review.
5. Complete: new Android APK contains ImagePickerPlugin; see build-exit caveat in
   spec. Reinstall/device picker verification still needs user confirmation.
