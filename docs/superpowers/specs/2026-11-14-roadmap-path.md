# Roadmap Path Redesign

## Approval And Boundaries

The user's attached FAST PRODUCTION brief approves direct implementation on the
current branch. Preserve backend APIs, status/access authority, module ordering,
existing learning routes and final-assessment ownership. No Home/Courses/Practice/
Progress redesign, inferred calendar progression, fake unlocks or progress.
No installed Superpowers skill is available; this spec and its plan apply the
repository workflow. UI/UX Pro Max Flutter guidance supports lazy keyed lists;
existing tokens, accessible targets and reduced motion take precedence.

## Journey And Screen Contract

Roadmap tab -> current stage on first entry -> freely scroll all stages -> stage
heading/locked node opens draggable details -> any backend-accessible supported
module opens its existing route -> refresh on return without moving the path.
Final checkpoint follows every real stage, using shared eligibility/start/resume/
report behavior. History remains available. No extra fetch when opening details.

| State | Presentation / action |
| --- | --- |
| Initial loading | Small path-shaped skeleton, stable editorial heading |
| Loaded | Compact CEFR/server percent context, ascending stages, connected nodes |
| Distant current stage | One initial indexed focus; no fixed-height assumptions |
| User scroll / rebuild / refresh / tab return | Retain manual position, no autofocus |
| Current stage far away | Compact explicit return control, reduced-motion aware |
| Empty / missing current | Empty state or start normally; never guess a current stage |
| Completed / active / available / locked | Check / blue / outline / lock + readable state |
| Locked or unsupported | Details allowed, learning route disabled, actual reason only |
| Failure / retry | Shared banner and originating retry; retained content on refresh |
| Final eligibility loading / failed / stale | Independent checkpoint, retry, no inferred eligibility |
| Long labels / small screen / large text | Natural heights, wrapping, bounded circles, SafeArea |

## Implementation Decisions

Use a lazy flattened sequence of stage headings and module nodes, not stage cards
or an enormous Column. Paint bounded local connectors meeting at each row edge;
no full-journey canvas, images, pulses or animated backgrounds. Blue marks actions
and active progress, success is quiet, unavailable nodes are neutral.

Initial navigation and explicit return require indexed variable-height scrolling.
The existing stack has no indexed-list controller. Prefer a maintained lightweight
indexed sliver over hand-rolled pixel estimates; test distant entry, cancellation
and free scrolling. Initial focus is consumed once even across version updates.
Stable keys and preserved content keep refresh from clearing the viewport.

The brief explicitly supplies optional current/target CEFR, stage progress/access/
completion/unlockCondition and module completion metadata. Extend existing nullable
DTO/domain mapping only; missing metadata is omitted, never derived from peers or
elapsed time. Preserve existing module canAccess rules; explicit stage denial must
not grant navigation. Overall percentage comes only from percentCompleted.

### Verified Unlock Contract Correction

The real response and OpenAPI 12 confirm that `unlockCondition` is an object,
not a human-readable string: `{reasonCode, prerequisiteWeek}`. Preserve it in
typed DTO/domain values at both stage and module level. Translate only the known
`PREVIOUS_WEEK_REQUIRED` reason with a positive server prerequisite, using Chặng /
Stage. Missing/unknown reasons do not fail the roadmap or grant content access.

## Verification

### Reference-Led Marker And Sheet Refinement

The user's follow-up approves visual refinement of the existing path, stage
markers and final assessment. Keep the server progression and final-assessment
state machine unchanged. Completed stages require explicit server completion;
the screenshot's completed first stage must not override its IN_PROGRESS data.

- Stage and lesson medallions use clear check/play/lock silhouettes, restrained
  depth and existing semantic colors. Reduce the gap between rail and text;
  preserve flexible heights and accessible full-row targets.
- Return-to-current becomes a 48dp icon-only floating arrow at the right, with
  the existing localized tooltip and bottom-navigation clearance. No autofocus
  or additional network request is introduced.
- The final endpoint is a distinct trophy medallion with a detail affordance,
  not a stack of labels/buttons below it. Tap opens an accessible draggable
  sheet; loading, retry, locked reason, start, resume and report actions move
  there. Opening the sheet never starts an assessment or fetches eligibility.
- Both sheets use the root Navigator so the modal surface and scrim cover the
  entire floating bottom bar. Dismissal preserves scroll position; an explicit
  action closes the sheet before navigating through the existing caller.
- Check normal, locked, loading, failure, ready, active and completed states,
  current-version report safety, nested Navigators, 320px large text, dark mode
  and reduced motion. No new business unknowns or backend contracts are added.

Only affected roadmap, optional-field mapping and final-assessment tests/analyzer.
Host renders at normal and small/large-text sizes. No full suite/project analysis,
native build, device/emulator, deployment, commits or branch changes. Actual Android
scroll performance remains a manual QA item.

## November 15 Summary And Winding Path

The new reference approves a pale illustrated level/progress card and a more
expressive winding timeline. Reuse the bundled `roadmap_mountains.png`; no new
network asset, business state or dependency. The title remains pinned while the
summary scrolls as the first indexed row. Initial distant-stage focus, explicit
return, stable keys and refresh retention must include that row without changing
server module order. Missing CEFR/count/percent fields stay absent.

Connect neighboring marker centers through shared row-edge coordinates, with
visible lateral movement instead of returning every row to one straight rail.
Accessible content uses a blue connector; server-denied content uses a neutral
dashed connector. This changes visual presentation only, not access decisions.
Stage labels, right-aligned real percentages, lesson separators and readable
counts follow the reference. Final assessment remains the icon-only endpoint and
root-level detail sheet explicitly approved in the preceding follow-up; the
reference's final text card does not override that requirement.

Verify initial stages 1/5/9, manual scrolling and retained position, unknown data,
320px large text, dark mode, painter geometry and inspected host renders. Keep
existing bottom-navigation coverage, final report/version safety and no builds.

## Stage-Only S Path And Fixed Sheets (Supersedes Prior Layout)

The latest explicit request replaces the inline lesson path with stage markers
only. Stages alternate at the left/right ends of broad S curves. Inter-stage
connectors are always dashed; solid connections belong inside stage details.
Accessible/current/completed stage emphasis is blue, with check/flag/lock shapes
preserving non-color state. Server access/completion remains authoritative.

Pin the title and a compact redesigned summary above the scrolling stage list.
Tapping any stage opens the existing authorized lesson list in a root modal;
no lesson route opens directly from the main path. Keep indexed current-stage
focus/return, free scrolling and retained refresh. The final icon-only endpoint
still opens its detail modal.

Both modals have a fixed height and no drag/resize gesture. The title/close and
optional progress stay pinned; only the body/list scrolls. The final modal has
a pinned full-width footer: disabled lock action when ineligible, busy disabled
action while loading, explicit retry on failure, and the existing start/resume/
current-report actions when permitted. Dismiss/back and root bottom-bar coverage
are unchanged. No automatic API action or guessed next lesson is introduced.

Verify stage-only rendering, exact S endpoints/dashed connectors, pinned summary,
fixed sheet chrome under scrolling/drag attempts, large lists/long text/small or
landscape viewports, root navigation, permissions and final version/report safety.
