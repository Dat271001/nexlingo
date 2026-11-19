# Courses Dashboard

Approved by the user's Fast Production attachment and subsequent visual correction.
The latest correction prioritizes the supplied mockup: branded book AppBar,
soft canvas, clearly framed course items and compact request cards. It supersedes
the attachment's white-header direction, not its backend/data-safety rules.
Current branch stays unchanged; no commits, builds, device or full-suite runs.

## Evidence And Boundaries

Inspected OpenAPI 12, existing Courses/use cases/repository/mapper, enrollment
sheet, router, ChatInboxCubit and connection boundary. Catalog, available and
enrolled endpoints remain separate. CourseResponse provides thumbnailUrl but no
learning-progress fields: map the real thumbnail and omit progress. No generated
category imagery or fake counts. UI/UX specialist mobile touch guidance applies;
web-only breadcrumbs are rejected. No installed Superpowers skill was found;
this task-local spec/plan records the approved workflow.

## Journey And Screen Contract

| State / surface | Presentation and behavior |
| --- | --- |
| Main Courses | Shared default blue book AppBar, compact intro and three navigable summary counts; one vertical sliver scroll, no tabs |
| Active enrolled | First two active, non-ended items in backend order, horizontal carousel with circle indicators; continue opens existing authorized detail |
| More enrolled / ended | Secondary all-enrolled entry with existing paginated dataset; no new learning access |
| Requests | AppBar action opens the paginated request history; badge counts pending/waitlisted loaded requests, plus sign for partial pages; no request list on the overview |
| Discovery | Real catalog first page, at most three horizontal previews; backend CTA only; explicit view=catalog opens the paginated collection |
| Legacy explore entry | Opens the unified dashboard, including enrolled/request state and scoped chat, not the old isolated list |
| No enrolled or pending | Introduction and summary values then discovery; no empty learning/request blocks |
| Pending only | Introduction and summary values, requests then discovery; no large empty placeholder |
| Missing image/progress | Actual CEFR level tile replaces missing photo; text-first if level is also missing. Omit unavailable progress rather than inventing content |
| Initial loading | Section-local loading; independent requests, no whole-page blocking gate |
| Partial/warm failure | Other sections and previous valid data remain; shared error banner and local retry |
| Empty discovery | Compact centered book symbol, clear empty title and supporting message; shared across dashboard and catalog, no invented course or enrollment CTA |
| Enrollment | Existing confirmation and duplicate guards; accepted server request updates requests immediately, refresh only related datasets |
| Cancellation | Existing server mutation through request details; disable duplicate submits, refresh affected datasets |
| Long content | Natural heights, constrained readable width, large-text wrapping and vertical previews, lazy secondary lists |
| Exit / return | Native Back and existing GoRouter paths; main scroll retained while secondary routes are open |
| Floating chat | Courses-scoped 56dp control, drag threshold, safe edge snap, reduced-motion support, retain position across rebuild/rotation, hide with keyboard |
| Chat authorization | Reuse existing inbox and backend unread count; historical conversations can open read-only; otherwise existing access/upgrade flow with explicit Pro Max tooltip/lock |

No new socket/repository, entitlement inference from labels, local progress,
catalog eligibility guess, or bulk catalog download. Existing detail screens and
Home course components remain outside the redesign.

Reference-led follow-up: reuse existing NexLingoCard levels/radii and semantic
colors. Section icons distinguish learning, requests and discovery; pending rows
use a restrained warm accent. Actual optional course thumbnails stay distinct
from decorative introductory artwork. No fake counters or progress. At large
text, decorative artwork yields space to readable text and actions wrap.

## Verification

## Latest Reference And Chat Interaction Correction

User approved the complete reference composition: always-visible compact intro,
three navigable summary counts, enrolled previews with circular indicators,
compact pending rows and horizontal discovery tiles. Use nexLingoAppBar with
its shared default height, without a local AppBar override. Counts use confirmed
API totals where available; filtered counts on partial pages are lower bounds
with a plus sign. Missing counts are unknown, not zero. Course progress and
thumbnails still require actual backend values.

Messages entry pushes the inbox immediately. Access checking/loading/retry live
inside that destination; insufficient plans replace it with Premium, while
authorized historical conversations remain readable. A known thread pushes
detail immediately; a new contact opens an account-bound destination which
resolves/creates the pair there. Back/account changes invalidate pending
navigation. Returning retains inbox rows and scroll position while REST quietly
updates them in backend order. Only actual pagination displays a footer loader.
Incoming messages show the sender avatar at the left and sender name/time inside
the bubble, using server data or an identity-matched conversation fallback.

2026-11-16 compact enrolled refinement: the whole course card opens existing
detail, with a leading actual thumbnail or CEFR tile, title/teacher and a
separated CEFR/status/date footer. There is no detached continue button or fake
progress. GET student/courses is paginated; mobile supports several active
courses and preserves backend order, with See all for the remaining enrollments.
The schema does not document a one-active-course rule. Request details/history
move to the shared AppBar action; pending summary remains a second shortcut.
The scoped chat control uses the existing filled message-with-dots symbol,
white rim and restrained elevation, retaining badges, dragging and tap behavior.


Target only changed Courses, mapper/Cubit, routes and chat-button behavior.
Cover adaptive states, CTA actions, partial errors, enrollment/cancel, pagination,
retained scroll, tap/drag/edge bounds/unread/read-only, long localized text and
light/dark renders. Device gesture/keyboard/backend timing remain manual QA.

Rendered review follow-up: headings stack see-all when the title cannot fit
beside it. Primary action content reserves the chat control's docked edge, and
changes that clearance on a side change. Keyboard visibility is passed from
above Scaffold so body inset removal cannot leave the control visible or reset
its position. Reads begun before a confirmed mutation cannot erase its returned
request; explicit access denials are never suppressed by that guard.
