# Profile And Settings Separation Plan

1. Complete: inspect Profile, Settings, account flows, routes and product/design.
2. Complete: move account actions and their state to Settings; simplify Profile.
3. Complete: update state/navigation tests, analyzer, rendered review and fixes.

Verification: 243 standard scoped tests pass (Profile, Settings, Progress,
shared AppBar and full router); 50 Profile/Settings journey capture tests pass.
Targeted analyzer clean; formatter and diff whitespace checks pass. Inspected
compact Profile and Settings at 390px VI, 320px/2x text and EN dark. Captures:
artifacts/ui-review/profile-settings-2026-11-02.

The optional full-router capture run exposes two Home tab geometry failures at
430px with NAVIGATION_CAPTURE enabled (expected bottom 932, actual 905.4).
The standard router suite passes. Home is unchanged by this refinement; this
capture-only issue was not hidden by changing assertions or production code.
No device build, live backend call, commit or push performed.
