# Adaptive Today Plan Implementation

- [x] Inspect clean main-dev, fetch/fast-forward and create feature/adaptive-today-plan.
- [x] Inspect product context, Home, router, destination flows and API contract.
- [x] Record approved scope and Assignment exception in spec.
- [x] Add typed models, DTOs, authenticated API/data source and Result repository.
- [x] Add account-scoped Cubit with in-memory last-good-data and request ownership.
- [x] Replace only Home's placeholder plan; add dedicated localized responsive page.
- [x] Wire safe typed navigation, exact roadmap/scenario entry and return refresh.
- [x] Add focused data/state/navigation/widget tests and rendered captures.
- [x] Format/codegen/analyze, focused and full tests, review diff and safety boundaries.

Final verification: analyzer clean; 300 focused tests passed, plus the added
session-expiry regression; 14 rendered/widget checks passed; full suite passed
1,771 tests. `git diff --check` clean. No CI/CD/signing/configuration changes.
See spec for local Windows Rive runtime and deterministic mini-game test notes.
