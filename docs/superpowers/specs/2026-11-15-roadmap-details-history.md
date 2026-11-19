# Roadmap Details And History Polish

## Approval And Goal

The user's explicit follow-up approves implementation: improve sheet typography,
hide counts/percent/prerequisite copy for locked stages and lessons, distinguish
History from Details, and make both history screens compact and professional.
UI/UX Pro Max advice is adapted to Flutter: restrained type hierarchy, native
linear layout, accessible full-row actions and lazy scrolling. No web breadcrumb,
new design system, decorative icon plates or invented learning states.

## Journey And Contracts

Roadmap -> stage sheet -> existing permitted lesson route -> retained roadmap.
Roadmap -> History -> selected version's Details -> expand stored stages -> Back
to the same list. History remains read-only and in backend order. The existing
version route/repository/Cubit and snapshot counts remain authoritative.

| Surface / state | Contract |
| --- | --- |
| Stage sheet | Fixed header with stage label/topic and real unlocked progress; only body scrolls |
| Locked stage or lesson | Show title and Chua mo / Not yet available only; no counts, percentage, or prerequisite instructions; no lesson action |
| Unlocked lesson | Clear title, readable state/counts, small active progress indicator; existing route guard |
| History list | Native branded AppBar; unframed version rows, optional CEFR/date/current flag and real progress |
| History details | AppBar says Details, compact summary then expandable stage content; stored counts only, no learning CTA |
| Initial load | Existing skeleton, stable AppBar |
| Empty | Existing localized empty state and pull refresh |
| API failure | Shared banner and originating Retry; preserve warm content |
| Long list / long text | Lazy version/stage/lesson rows, natural text heights, readable width, SafeArea and large-text wrapping |
| Exit | Root sheet dismissal and native Back retain current route ownership |

No backend/API/domain changes, inferred completion, historical lesson access,
new persistence, package, branch change, commit, push or native build. The latest
locked-presentation requirement supersedes prerequisite text in earlier specs.

## Verification

Verify locked metrics are absent without changing denial; eligible peers still
navigate. Check correct History/Details titles, version selection, real snapshot
counts, expansion, back, loading/empty/retry, retained refresh, small/large text,
dark mode and rendered hierarchy. Keep final eligibility/session/version tests.

## Curve, Summary And Assessment Follow-Up

The user approves a visual-only refinement: deeper S curves, a shorter gap from
stage titles to their markers (right-side labels align toward their markers),
and a compact summary with artwork in a separate reserved slot, never under
text. Remove the redundant journey sentence. Preserve pinned summary/path-only
scrolling, stage ordering, focus, locked-copy simplification and existing routes.

Stage, lesson and assessment touches use a restrained brand-blue overlay rather
than gray. Individual lesson panels have compact bordered surfaces, clear title/
state/count hierarchy and the existing solid internal connection. The assessment
endpoint uses a brighter blue/white medal; its fixed sheet gains a full-width
illustrated overview band and a structured status/reason area. Only confirmed
state/report data is shown; no new scores, completion logic or eligibility rule.

Verify exact curve/marker joins, title gaps, non-overlapping art/text, blue touch
feedback, framed lesson interactions and small/large-text fixed sheet layout.

## Goal Card Reference Follow-Up

The user's supplied image approves replacing only the pinned summary card:
localized Your goal heading, contrasting current/target level badges joined by
an arrow, mountain artwork on the right, full-width progress bar, completion
percentage below left and completed/total modules below right. Reuse existing
artwork and semantic theme roles. Artwork remains decorative and clear of the
level text; large text may stack the footer values. Missing API metadata remains
omitted, not inferred. No routes, loading/retry behavior or learning rules change.

Verify authoritative values, partial/missing metadata, image rendering, pinned
layout, small/short screens, large text and light/dark localized renders.
