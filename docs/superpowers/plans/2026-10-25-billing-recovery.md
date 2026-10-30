# Billing Recovery

- [x] Inspect native purchase contract, product/account guards and existing UI.
- [x] Preserve typed errors and refresh offers before explicit checkout.
- [x] Add localized, centered-icon purchase recovery sheet.
- [x] Verify tests, analyzer, formatting and rendered phone/large-text states.

## Verification Results

- `fvm dart format lib/app/app.dart lib/features/premium test/features/premium`:
  clean.
- `fvm flutter analyze --no-pub lib test`: no issues.
- `fvm flutter test --no-pub test/features/premium`: 117 passed (run with
  navigation-capture defines to render the recovery sheet).
- `fvm flutter test --no-pub test/app/router/app_router_test.dart`: 107 passed.
- Reviewed rendered Vietnamese light 390px, Vietnamese 320px at 2x text, and
  English dark 390px. Centered icon and readable, scrollable content/actions.
  Captures: `artifacts/ui-review/billing-recovery-2026-10-25/`.
- Scoped `git diff --check`: clean. No release build or real purchase performed.

The user confirmed USB installation and has not added, or is unsure of, their
Google account in License testing. Owner must verify this and package/base-plan
configuration before device checkout can be confirmed. The existing backend
contract's rejection of license-test purchases is unchanged; test entitlement
acceptance must be coordinated with backend separately.

## Duplicate Sheet Follow-up

- [x] Trace native checkout and app-owned error presentation.
- [x] Separate native checkout failures from preflight/backend errors; native
  failures get inline recovery, never a second app modal.
- [x] Add regression coverage and verify formatting, analyzer and renders.

Follow-up verification (2026-10-26): all 124 premium tests passed; after the final
inline surface adjustment all 35 premium page tests passed again. Scoped analyzer
(`lib/features/premium test/features/premium`) is clean. Reviewed new inline error
captures at 390px light/dark and 320px with 2x text; text can scroll within the
bounded feedback area without opening another route. Refresh/restore never starts
another purchase. Native checkout on a physical device still requires owner retest.
