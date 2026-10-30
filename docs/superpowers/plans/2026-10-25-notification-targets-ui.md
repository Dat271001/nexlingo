# Notification Targets And Compact Controls

- [x] Inspect backend contract, routes, account guards and affected UI/components.
- [x] Implement typed targets, event deduplication and nonblocking inbox taps.
- [x] Refine Skills icons and bounded Grammar dropdown menus.
- [x] Add regression tests, format/analyze and inspect rendered widgets.

## Verification

- 266 tests passed: Notifications, NotificationScope, all Skill Practice,
  Progress page, and app router tests, using default CI test fonts/settings.
- Formatter: 26 scoped files unchanged; `git diff --check` passed.
- `fvm flutter analyze --no-pub lib test`: no issues found.
- Rendered dropdowns reviewed at 320/390px and 2x text; Skills detail links
  reviewed at 390px and 320px/2x text. Captures are under the ignored local
  `artifacts/ui-review/notification-controls-2026-10-25/` directory.
- Live Firebase delivery, device builds and remote CI were not run. Existing
  signed-out cold pushes still use inbox-only fallback for account safety;
  authenticated pending pushes retain their targets. MATERIAL remains without
  a destination because the app has no class-material screen.
