# Course Live Sessions

## Approved Scope

The user requests online lessons directly on Course Detail instead of inside
the course-roadmap tab, including a clear empty state. This is a presentation
change to the existing weeks/join-live flow, not a new schedule or permission.
No installed Superpowers skill is available; this spec and the adjacent plan
record the workflow. UI/UX Pro Max empty-state guidance is advisory: keep a
truthful message without inventing a scheduling action. The user's follow-up
removes the section-header refresh button and requests a cleaner empty state.

## Journey And Contract

My courses -> authorized Course Detail -> Online lessons below course identity,
above the tab row -> explicit Join -> existing authorized meetingUrl -> external
application/browser. Back and the existing assignments/material routes remain.

| State | Presentation and behavior |
| --- | --- |
| Detail authorization | Load weeks only after detail succeeds; deny protected content on access loss |
| First schedule read | Small section skeleton; other detail content remains usable |
| Online lessons | Render published-week LIVE_SESSION activities in backend order, independent of selected tab |
| No online lessons | Single video symbol in the heading, with a muted localized message aligned below the title; no duplicate icon or refresh button; never infer empty from a failed read |
| Warm refresh/error | Retain prior schedule and shared error banner; keep existing roadmap pull-refresh and error-only Retry, without a section-header refresh button |
| Join | Existing LIVE_NOW/non-ended guards, single-flight POST, returned HTTP(S) URL opened externally, refresh weeks |
| Other statuses | Retain upcoming/ended/cancelled labels, schedule time and disabled action |
| Course roadmap | Show non-live activities only; omit live-only weeks rather than duplicating lessons |
| Small/large text | Natural-height rows/cards, wrapping labels, existing readable max width and nested scrolling |

The tab row is a pinned outer sliver, with overlap reserved inside the body.
This keeps it reachable after a tall header without shrinking a fixed Column
below its minimum height or covering the first assignment/material row.

Use the existing shared AppBar, semantic colors, typography, section spacing,
NexLingoSkeleton and activity cards. No new artwork, endpoint, timer, polling,
offline cache, local schedule eligibility or business status. No material
unknowns block this relocation; backend remains authoritative for LIVE_NOW.

## Verification

Cover immediate visibility on the default tab, shared one-time schedule read,
no duplicated live activity inside the roadmap, empty/loading/retry, access
denial, disabled/ended join, duplicate taps and external URL handoff. Run only
affected tests and scoped analyzer, and inspect widget captures; no app build.
