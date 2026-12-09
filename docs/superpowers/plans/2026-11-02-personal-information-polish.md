# Personal Information Polish Plan

1. Complete: inspect current page, shared AppBar, Settings row and tests.
2. Complete: remove avatar/duplicate identity; clarify fields and center title.
3. Complete: focused tests, analyzer, rendered review and verification.

## Verification

- Dart formatter completed for the touched implementation and tests.
- Scoped Flutter analyzer: no issues found.
- Profile and Settings suites: 67 tests passed.
- Production router checks: 4 tests passed (information entry, authentication,
  direct-entry Back fallback, and Settings/Profile Back destinations).
- Inspected rendered personal information at 390px/light and 320px/1.6 text
  scale/dark, plus the Vietnamese Settings index. The title is centered,
  long field values wrap, and the Settings information row has no email.
- Render artifacts: `artifacts/ui-review/personal-information-2026-11-02/`.
- `git diff --check` passed; existing generated-file line-ending warnings remain.
- No device build or full-repository CI run was performed for this scoped change.
