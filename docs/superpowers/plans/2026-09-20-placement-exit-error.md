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

## September 22 Resume Via Start

- [x] Inspect status routing, placement lifecycle, API and existing regressions.
- [x] Record the user's explicit PLACEMENT_TEST -> start policy and state contract.
- [x] Route resume and start once per new placement view; retain explicit retry.
- [x] Test restoration, rebuild suppression, server question identity and failures.
- [x] Run focused checks, analyzer, formatter/diff and inspect a fixture render.

September 22 verification: account-setup directory, placement-test directory,
SessionBloc and router file **171/171 PASS**, 45s. Resume-only capture selection
**3/3 PASS**, 2s. Tests cover restored auth/status entry, one automatic start,
pending/rebuild suppression, backend question/session identity and index,
destroyed/recreated view fetching the next server response without old drafts,
explicit error retry, existing completion/result, first-time explicit Start and
unknown-state guards. No start request is issued from the resolver itself.

Analyzer `fvm flutter analyze --no-pub`: no issues, 18.6s. Formatter seven Dart
files: zero changes; diff check PASS. Inspected the 360dp VI fixture showing
Question 7/12 at `artifacts/ui-review/placement-resume-sep22/placement-resumed-question.png`.

## Completed Start Identity Fix

- [x] Inspect the supplied terminal response, DTO, both mappers and result owner.
- [x] Reproduce null-identity parsing and retain active-identity validation tests.
- [x] Accept terminal identity absence and guard all question mutations.
- [x] Verify focused placement/onboarding tests, analyzer, formatter and diff.

September 22 completed-response verification:

- Regression first failed against the original parser using a completed start
  envelope with null session/question/submitted IDs. It passes after the fix.
- Placement and onboarding directories: PASS 106/106 (12s), covering API JSON
  parsing, both repositories, active null/zero/negative identity rejection,
  completed result and GET-only retry, existing answer/audio/completion flows.
- Placement-named router selection: PASS 3/3 (4s); this is a filtered run,
  not a claim that the complete router file or full suite was rerun.
- Completed null-ID result widget capture: PASS 1/1 (2s). Inspected
  `artifacts/ui-review/placement-completed-sep22/placement-completed-without-ids.png`.
  Its A2/8-of-12 values are the existing test result fixture, not the user's
  live B2/2-of-2 response or a new physical/backend result.
- `fvm flutter analyze`: no issues (88.7s). Formatter: thirteen affected Dart
  files, zero changes. `git diff --check`: PASS. DTO serializer regenerated with
  a build filter; generated content delta is nullable response session parsing.
- Existing dedicated GET-result authority retained. An embedded completion
  result skips Complete; a failed result read can only retry GET. No fake IDs.

No physical kill/restart, live start POST or backend session-reuse certification;
no new persistence of unsent answers/audio. No full suite, APK, commit/push,
branch switch or backend/environment edits. Earlier UI WIP is preserved.

## September 26 Shared Intro Notification

- [x] Confirm active setup routes and shared overlay notification contract.
- [x] Replace inline intro feedback with the shared presenter; preserve retries.
- [x] Update focused geometry, dismissal, retry and resume regressions.
- [x] Run focused tests, inspect renders, format, analyze and check diff.

Verified September 26: placement view and shared notification files PASS 46/46
(10s final run; capture-enabled run also 46/46). Analyzer: no issues (151.5s).
Formatter: two files, zero remaining changes. Diff check PASS. The regression
first reproduced the missing shared banner; lifecycle coverage also caught and
fixed synchronous overlay notification during subtree disposal. Cleanup now runs
after the locked teardown and checks notification identity before dismissal.

Inspected VI Start-error captures at 347dp/1.0 and 320dp/1.6 under
`artifacts/ui-review/placement-notification-sep26/`. Shared overlay text and close
control fit; the transient overlay covers top content as elsewhere in the app,
without changing intro geometry. Existing Start/Skip actions remain reachable.
No physical-device, full-suite, APK or live-API verification was performed.
