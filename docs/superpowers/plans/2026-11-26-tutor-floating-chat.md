# Floating Tutor Implementation

- [x] Inspect Tutor flow, shared header, shell, connection ownership and UX rules.
- [x] Add shell-owned floating surface and Home/Practice launch actions.
- [x] Reuse chat/list in a drawer workspace; retain drafts on minimize.
- [x] Animate response waiting with reduced-motion/lifecycle handling.
- [x] Add regression tests and inspect compact/large-text renders.
- [x] Format, analyze, verify and record limitations.

## Verification Results
- Formatter: 25 relevant Dart files, zero pending changes.
- `flutter analyze --no-pub lib test`: no issues.
- 395 tests passed: Tutor, Home page, seasonal header, shared connection boundary,
  and app/router. Includes 11 new floating-chat tests.
- Inspected rendered Home action, compact chat/drawer/keyboard and wide dark
  chat in `artifacts/ui-review/tutor-floating/`. Fixed inherited white toolbar
  icons on a light surface and removed duplicate keyboard insets during review.
- System Back, reduced motion, dragging bounds, first entry, drawer selection,
  close/reopen, minimize draft retention, session cleanup and pre-ack/streaming
  waiting are covered with fake repositories/events.
- No APK build, real-device/backend session, full-suite rerun or remote CI run
  in this UI iteration. Earlier V1 verification is documented separately.
