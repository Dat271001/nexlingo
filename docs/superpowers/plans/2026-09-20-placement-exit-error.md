# Placement Exit/Error Implementation

- [x] Inspect resolver, session/router, placement owner, logout actions and count mapping.
- [x] Implement authoritative login routing and shared confirmation/error flows.
- [x] Add focused regressions for routing, exit, retained answers/audio and logout.
- [x] Run formatter, analyzer, focused tests and diff check; report manual checks.

Final focused selection: account setup, session, login, onboarding, placement,
settings, router and authentication repository: PASS 202/202 (28s).
Analyzer: no issues (13.6s). Formatter and diff check pass. No full suite,
APK, device automation or commit. Real EN/VI dialogs, system Back, recording
exit and backend errors remain manual checks, not a claimed physical pass.

## September 21 Visual Follow-Up

Apply the user-approved four-screenshot delta: equal logout action slots, compact
unframed Placement recording with circular icon controls, Continue copy, and
smaller setup headings. Preserve backend setup routing and recorder state owners.
Strengthen action geometry tests, drive recording/retake/submission/result with
fakes, inspect EN/VI phone/large-text captures, then run the focused setup/logout/
localization selection and analyzer. No full suite, APK or device mutation.

Verified September 21: focused selection PASS 118/118 (17s), analyzer no issues
(16.4s), formatter and diff check pass. The final focused run regenerated 32
EN/VI fixture PNGs at 347dp/1.0 and 320dp/1.6 in
`artifacts/ui-review/setup-controls-sep21`. Inspected logout alignment, recording
active/ready, result and goal layouts; no overlap observed in sampled renders.
The test font lacks some IPA glyphs in pronunciation captures; those PNGs do not
certify device phonetic-font rendering. No device or full-suite result is claimed.
Existing recordings, submission/retake guards, result authority and setup callback
are covered by focused regressions. Production changes remain uncommitted.
