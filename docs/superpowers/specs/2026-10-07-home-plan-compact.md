# Compact Home Plan Card

User-approved visual reference: rounded blue card, title/target icon above a
progress ring, minutes and compact white CTA; less space before Continue
Learning, with a Roadmap shortcut beside that heading. No new business behavior.

Home still opens Today Plan from the full blue card or its CTA. The Roadmap
shortcut switches to the existing Roadmap tab. Backend progressPercent remains
the ring value; completedMinutes/budgetMinutes are displayed only when present.
No sample 2/3 count or invented on-track classification. Empty/completed/loading,
initial failure/retry and retained-data refresh states remain supported.

Reuse theme, radius/spacing/metrics, Material determinate progress and existing
localization. Natural heights and stacked actions for narrow/large-text layouts;
48dp touch targets. No additional state owner, API calls or animation package.

Plan: update card and section spacing/shortcut; add metric/layout/navigation
regressions; generate EN/VI localization; format, analyze, focused/full tests;
inspect widget captures and confirm CI/signing/dependency files unchanged.

## Verification

- `fvm flutter gen-l10n` and
  `fvm dart run build_runner build --delete-conflicting-outputs`: passed.
  All 16 tracked generated Dart files retained identical hashes on regeneration.
- Pinned Dart formatter over all 577 tracked Dart files: passed. The navigation
  capture helper was normalized by the formatter; no substantive Git diff.
- `fvm flutter analyze --no-pub`: no issues found.
- Targeted Today Plan, Home and router widget files: 216 tests passed.
- `fvm flutter test --no-pub --reporter expanded`: 1,776 tests passed.
- `git diff --check`: passed.
- Four opt-in Home capture tests passed with actual fonts; inspected Vietnamese
  390px, dark 430px, and the scrolled plan card at 320px / 2x text. Compact card
  geometry uses real fonts rather than synthetic Ahem glyph widths. Existing
  responsive tests still exercise synthetic fonts, EN/VI and large text.
- Captures: `artifacts/ui-review/home-plan-compact-2026-10-07/`. Flutter test
  shadow outlines are not evidence of runtime shadow appearance.
- Geometry regression verifies <=200dp card height at 390px / normal text,
  aligned ring/CTA, a 12dp section gap, and >=48dp CTA touch height.
- Router regression verifies the shortcut selects Roadmap, keeps the bottom
  navigation, introduces no pushed route, and can switch back to Home.
- No CI, signing, native platform or dependency configuration changes. No APK
  build, device test, commit, push or hosted CI/CD pipeline was run.
