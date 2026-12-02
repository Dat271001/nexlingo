# UI refinement: roadmap, reports, courses and subscriptions

## Scope and approved behavior

Implements the six-part user request on the current branch. Existing routes,
repositories, backend progress and store purchase contracts remain authoritative.
This is a presentation refinement, not a new billing or learning capability.

## Screen contracts

| Surface | Loading and refresh | Content and navigation | Empty or failure |
| --- | --- | --- | --- |
| Roadmap | One neutral skeleton pulse for summary and alternating path; reduced motion respected | Fixed CEFR header, tactile stage nodes, existing curves, current focus and peer modules | Existing retry and empty actions retained; warm refresh keeps journey |
| Speaking report | Same preparation layout during bounded automatic checks and pull refresh | Actual scores only; completed report uses unframed sections | Pending has no retry CTA or separate unavailable screen; terminal evaluation failure retains explicit retry; network failures use shared banner |
| Final assessment report | Pull refresh delegates to guarded cubit; existing generation polling preserved | Backend scores visualized without rounding, untested values excluded; evidence notes retained | Pending remains preparation; real failures use existing feedback |
| Courses | Enrolled and promoted previews scroll horizontally; independent section loading | Enrolled section always present; existing detail, catalog and request routes | Polished existing enrolled empty component; warm content retained on failures |
| Home and personalization | No new APIs or startup dependencies | No suggestion dots; reduced trailing whitespace; personalization previews have no edge fade | Existing field-level loading and fallback retained |
| Progress | Existing independent section states | Overview omits ability summary; Skills destination retains it | Existing error feedback retained |
| Course chat | Single-flight plan check at entry, account-bound handoff into destination | Eligible users go directly to inbox/exact teacher; others directly to upgrade; no lock decoration | Network failure remains at source with shared banner, entry can retry; server 9451 remains authoritative |
| Subscription | Three layout-stable plan skeletons, existing cached content and pull refresh | Basic, Premium and Pro Max always available for comparison; store pricing and backend descriptions/limits | Current, pending and unavailable actions cannot purchase; lower selection cannot initiate checkout |

## Boundaries

- Home retains its existing static course-discovery shortcut; enrolled/catalog
  data remains in Courses, without introducing new Home requests.
- Downgrade, proration, effective-date and Apple checkout behavior is not invented.
  Lower plans can link to existing supported subscription management; missing
  backend/store capability remains disabled.
- No continuous polling, synthetic progress, per-item skeleton controllers,
  new packages, commits, deployments or device installs.

## Verification

Use pinned FVM formatter, targeted analyzer and regression suites for the affected
surfaces, plus lifecycle/reduced-motion skeleton coverage. Tests cover narrow
layouts and large text. Screenshot review and device/profile FPS measurements are
not part of this test-only pass and must not be claimed as completed.

### Verified on 2026-12-02

- FVM format verification: 32 Dart files, zero formatting changes required.
- FVM targeted analysis: no issues across the modified production surfaces and
  affected tests; follow-up analysis of the added report/billing tests also clean.
- Final FVM regression run: 555 tests passed across 17 test files in 100 seconds.
  Covers roadmap, progress, reports/history, course discovery/enrollment, Home,
  personalization, chat routing/entitlements, billing and skeleton lifecycle.
- Backend score precision and untested-score exclusion verified; lower-plan
  selection opens existing management without purchase or local entitlement change.
- Git whitespace check passed. No build, device installation, screenshot capture,
  profile-mode FPS measurement, commit or deployment was performed.
