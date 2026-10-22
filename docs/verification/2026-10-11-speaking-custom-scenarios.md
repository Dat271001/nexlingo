# Speaking 2.0 verification

## Scope and provenance

Branch: `feat/speaking-custom-scenarios-ux`, based on local `main-dev` at
`61e06f4`. The pre-existing dirty Speaking/audio work is preserved. No fetch or
fast-forward over that dirty tree, commit, push, merge, deploy, device launch,
release build, workflow, signing, Firebase or environment edits.

Sources: user master prompt, `mobile_api_changelog_2026-10-10.md`, and
`D:/api-docs.json`. No installed Superpowers or UI specialist was available;
the repository product/design workflow was followed directly.

## Correctness and changes

- Reproduced a stale pending SSE snapshot replacing finalized text. Stream
  upserts now protect terminal text and preserve identical turn identity,
  including nested feedback data. Authoritative report/retry snapshots still
  replace content rather than appending text.
- Resume retains the same backend session and its real turns, resets transient
  processing failures, and connects read-only SSE immediately for pending work.
  Recovery feedback is bounded; report/active reads have a timeout and late
  results cannot launch mutation retries. Wrong report IDs cannot replace the
  selected conversation.
- Wider chat bubbles, translation below each bubble, pinned text and mic inputs.
  Drafts survive recording/cancellation; send has in-button feedback and duplicate
  submission prevention. Reduced-motion mode also applies to the send spinner.
- Existing prepared audio, authenticated no-store media, autoplay claims,
  independent translation cache, transcript-first STT and zero-turn End behavior
  remain covered by regression tests. No new TTS or translation provider.
- Owned scenario list/detail/editor/delete, pagination and existing Speaking
  Start flow; built-in search uses the backend title query. Mutations are not
  automatically replayed by token refresh. Cancellation and account revision
  checks prevent stale owner results.
- AI suggestions are explicit, quota-consuming requests with a 60-second
  receive timeout. Preview can be applied or edited; it never autosaves.
  Invalid/rejected responses retain the form. Validation, counters, unsaved exit,
  exclusive submission and localized temporary notifications are implemented.
- Usage comes from the backend; null daily allowance remains unlimited.
  Nullable turn limits flow through start/report/recover/active and SSE. Unique
  student IDs determine remaining turns; 8116 blocks resubmission and permits
  review/End. Empty hints are valid and cached without invented usage increments.

## Executed focused verification

- Recovery/parser regressions: 28 passed (`build/speaking-v2-recovery.log`).
- Speaking feature plus shared audio repository: 278 passed
  (`build/speaking-v2-targeted-final.log`).
- Additional custom Start/conflict and search regressions plus page tests:
  36 passed (`build/speaking-v2-entry.log`).
- Custom scenario UI journey, rejected suggestions, unsaved exit, quotas,
  goal/hint limits, keyboard and responsive layouts: 10 passed with real test
  fonts (`build/speaking-v2-custom-capture.log`).
- Router tests passed in the combined journey run; the only failure in that
  run was a notification timer cleanup in a new form test, fixed and rerun in
  the successful custom/page batches above.

## Rendered review

Inspected 390px and 320px/1.6 chat/translation renders in
`artifacts/ui-review/speaking-2026-09-13/rendered/`, plus custom list/editor,
preview and keyboard renders at 320px/1.6 and 390px; English dark detail at
720px/1.6 in `build/speaking-v2-captures/`. Message content clears the composer;
form content and actions remain scrollable with large text and keyboard insets.
These are widget renders, not physical-device or live-backend measurements.

## Initial full verification (before compact UX follow-up)

- One full `fvm flutter analyze` invocation completed. It reported one test lint
  (missing braces), now fixed, and ten info diagnostics from an orphan generated
  Flutter listener in `build/fcm_test_temp/flutter_tools.ce2351ec/`. These are
  local generated files, not repository source. Removing that verified stale
  directory was blocked by execution policy. No exclusions, extra dependencies,
  or workflow changes were introduced to hide diagnostics. The full analyzer was
  not repeated, respecting the one-full-pass instruction.
- Follow-up `fvm dart analyze <all 59 changed Dart files>`: exit 0, **No issues
  found** (`build/speaking-v2-final-focused-analyze.log`).
- One full `fvm flutter test --reporter expanded`: exit 0, **1,937 passed**, no
  failures, 4m15s (`build/speaking-v2-full-tests.log`). TEMP/TMP used the existing
  local `build/fcm_test_temp` directory for Windows test-runtime compatibility.
- `fvm dart format --output=none --set-exit-if-changed <changed Dart files>`:
  exit 0, 59 files, zero changes. Earlier changed-file formatting completed too.
- `git diff --check`: passed. Workflow, Android, Firebase, pubspec and lockfile
  remain unchanged.

Ready for PR review into `main-dev`, with the local generated-file analyzer
caveat above. Remote CI has not run; no claim of CI success or physical-device
latency is made. Existing dirty work remains intact and uncommitted.

## Contract limitations

The API has no dedicated user-role or AI-gender/voice fields and no translation
endpoint. These were not invented. The existing Premium page has static
duration offers, not subscription API models; payment semantics are unchanged.
The compact UX follow-up removes quota read/display from Speaking; explicit
quota failures use the existing Premium destination without inventing trial
expiry, subscription tiers or purchase behavior.
No sub-second STT/TTS or improved translation accuracy is claimed. Remote CI
has not run because committing/pushing is explicitly out of scope.

## Compact UX follow-up

- Removed automatic `/me/ai-usage` calls on discovery, list, editor and mutation
  completion. Tests assert zero usage reads across navigation and failed writes.
- Errors 6001/8117 from explicit Suggest/Create open Upgrade/Later. Upgrade
  pushes the existing Premium route; Later and returning from Premium preserve
  draft text. No automatic write retries, trial-expiry claims or billing edits.
- Discovery now has the illustrated create card, System/My tabs and All/Ongoing
  filters. Owned pages are loaded lazily, retained across tab changes, refreshed
  when returning from an editor/detail. Resume remains in the matching list,
  not a separate card above discovery. Existing conflict/report flows remain.
  Legacy owned-list links redirect to `Speaking?tab=mine`; no separate list page.
- Editor fits its default fields and create action on the reviewed 390px render.
  Accepted AI suggestions fill the editable form without preview or autosave.
  Advanced options have no dividers/grey pressed state; external labels do not
  clip. No input counters; existing limits are enforced with shared warning
  feedback, including required fields. Busy states prevent duplicate actions.
- Level menu uses field width, rounded outline, scrollable options above/below
  the field without covering its label or AppBar. Explicit Profile selection
  reads the existing learner profile and fills its real CEFR; subsequent picks
  reuse the same editor value. Missing profile data never invents a level.

Executed after the follow-up:

- `fvm flutter test --no-pub test/features/speaking
  test/app/router/app_router_test.dart --reporter expanded`: **365 passed**
  (`build/speaking-compact-final-tests.log`).
- Last discovery-state/editor render regression: **49 passed**
  (`build/speaking-compact-final-ui.log`).
- Final menu geometry and custom editor journeys with real fonts/captures:
  **14 passed** (`build/speaking-compact-menu-verified.log`).
- Focused analyzer for Speaking/router/tests: **No issues found**, including
  a final focused check after the menu adjustment.
- Changed-file format check: **61 files, zero changes**. `git diff --check`
  passes. No full suite, release build, device run, commit or push in this follow-up.

Inspected updated discovery, compact editor, AI-filled form, expanded advanced
fields and level menus in `build/speaking-v2-captures` at 390/1.0 Vietnamese,
320/1.6 Vietnamese and 720/1.6 English dark. Small-menu options scroll instead
of covering the field or AppBar. These are widget renders, not device evidence.

## Detail-first / voice-only follow-up

- One compact card component for system, owned and ongoing scenarios, with
  single-line ellipsis titles and a corner Ongoing label. Existing Start/Resume
  only runs after the detail CTA; Back from details performs no session write.
  Details share supported context, role, CEFR and goal presentation; owned
  details retain edit/confirmed delete. No new endpoint or chat owner.
- Blue personalization card, rounded primary System/My tabs without grey ink.
- Removed text entry and Choose another from chat. Errors now use the shared
  timed notification without inline system-error bubbles or retry actions.
  Failed recovery hides voice controls, retains real turns and preserves Back/
  End, including zero-student End. Recovery can restore voice controls later.
- Fixed scroll-follow state when composer resizing changes viewport height:
  new replies remain followed unless the user actually scrolls through history.
  Existing history and translation-scroll assertions remain intact.

Verification:

- `fvm flutter test --no-pub test/features/speaking/presentation/speaking_page_test.dart
  test/features/speaking/presentation/custom_scenario_pages_test.dart
  test/app/router/app_router_test.dart --reporter expanded`: **152 passed**,
  `build/speaking-detail-final-tests.log`.
- Speaking/custom page tests with `--dart-define=SPEAKING_CAPTURE=true`:
  **52 passed**, `build/speaking-detail-rendered-final.log`.
- Final corner-badge adjustment: **6 detail/card/journey tests passed** with
  real-font captures, `build/speaking-detail-card-verified.log`.
- Scoped analyzer (Speaking presentation, generated l10n and both changed test
  files): **No issues found**, `build/speaking-detail-analyze-final.log`.
- Formatter check: **13 files, zero changes**. `git diff --check` passes.

Reviewed updated 390px and 320px/1.6 Vietnamese cards/details, 720px/1.6 English
dark discovery, plus ongoing-card/detail and shared resume-error banner renders.
Captures: `build/speaking-v2-captures` and
`artifacts/ui-review/speaking-2026-09-13/rendered`. These are widget renders,
not device/remote-CI verification. No full suite, build, commit or push.
