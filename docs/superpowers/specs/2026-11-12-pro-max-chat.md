# Pro Max Teacher Chat

Current Course Detail refinement:
[Direct Course Teacher Chat](2026-11-16-course-teacher-chat.md). Its header action
opens the exact responsible teacher after Pro Max verification; non-Pro-Max
opens Premium. This supersedes shared-inbox navigation only for Course Detail,
not Courses, existing authorized conversation history or push routes.

Approved scope: the user's Fast Production Pro Max Realtime Chat prompt.
Contract: OpenAPI 12 for REST; chat_mobile_guide.md for WS envelopes/lifecycle.
Preserve the current branch, dirty Course/Roadmap work; no commit/build/device test.

## Journey and Screen Contracts

Courses or Course Detail -> Messages -> one thread per teacher -> conversation.
The latest 2026-11-13 shared-inbox request supersedes the course-only entry below.
FCM CHAT -> existing auth restoration -> authorized conversation lookup -> history.
Back uses existing GoRouter stack; no new bottom tab.

| Surface/state | Behavior |
| --- | --- |
| List initial/empty/error | Local skeleton, contacts action, shared banner/retry; no history prefetch |
| Detail initial/older | Cursor REST, lazy reverse list, stable keys; older-page insertion preserves anchor |
| Send | UUID v4 optimistic bubble immediately; REST reconciliation; failure retries same UUID |
| Timeout | Unknown outcome; reconcile after cursor before explicit same-ID retry |
| Incoming while reading history | Preserve offset; compact new-message action; no automatic read |
| Read | Debounced highest incoming ID actually visible in active foreground route; monotonic cursors |
| Restricted | Backend canSend disables composer, keeps history; 9451 offers existing Premium |
| Attachment | Existing native photo picker, signature/5 MB validation, preview/cancel/progress; reuse uploaded URL |
| Reconnect | Fresh single-use ticket, one shared socket, capped exponential delay with jitter; listener before backfill |
| Logout/switch/background | Cancel requests/timers/listeners/socket; clear account memory on switch/logout; FCM handles background |

## Contract Decisions

- REST uses counterpartId/courseNames, flat conversation fields, mine/senderAvatar,
  ticket expiresIn. No guessed readOnly or initial read flags.
- WS guide message fields differ from REST; decode that documented envelope
  separately, derive ownership from authenticated sender ID, reject target/ID mismatch.
- No GET conversation-by-ID exists. Resolve through authorized paginated list;
  never fabricate counterpart data from push payloads.
- Initial historical read receipts cannot be reconstructed: show Sent until a
  verified counterpart chat.read event. Document limitation, not a fake status.
- Course teacher identity uses teacher.id, not matching display names. Missing
  teacher identity never opens a general contact picker from a course.
- No private disk cache, typing/online status, audio/video or unsupported attachment APIs.

## UI and Verification

Existing white/neutral canvas, blue actions, compact existing AppBar, 72% bubbles
with a readable maximum width, lazy message list, native keyboard/SafeArea.
Use existing tokens, shared network-image component, icon tooltips and VI/EN ARBs.
ui-ux-pro-max Flutter guidance supports stable list identities and simple layout;
repo design/product contracts take priority. Host widget render review only.
Target tests: contracts, optimistic/retry/dedup/read/readonly, socket lifecycle,
backfill/races/logout, attachments, scroll, push routing and affected Course entries.

## Course-Only Entry Refinement (2026-11-13)

Historical refinement, superseded by Shared Teacher Inbox below.

Approved by the user's explicit request: chat belongs inside an enrolled eligible
course and opens its teacher immediately. Remove the general inbox action from
the course list; preserve existing conversation/push routes and read-only history.

| Course entry state | Behavior |
| --- | --- |
| Access denied / not enrolled | Existing authorized student course endpoint hides the entire detail |
| Inactive, ended, expired, non-Pro-Max or missing teacher | No chat entry or contact request |
| Checking permission | Hide the entry until fresh contacts confirm the exact teacher ID and canChat |
| Not allowed / missing contact | No entry; never substitute another teacher or contact picker |
| Allowed | Existing compact teacher action opens/reuses that pair conversation directly |
| Request failure | Shared banner, no false permission; resume/re-entry can recheck |
| Double tap / account change | Single-flight open; cancel scoped work, ignore late results |

Course metadata is only a visibility prerequisite, not an authorization grant.
The backend contacts/canSend checks remain authoritative. End dates are inclusive
calendar dates; no new entitlement or conversation-per-course rule is introduced.
Use the existing action and header layout, not a new card or messaging tab.
The UI specialist search did not provide relevant mobile-specific guidance;
repository navigation and component rules take priority.

## Shared Teacher Inbox (2026-11-13, Latest Approved Request)

One student-teacher pair has one conversation across all courses. All plans see
the Messages entry in Courses and Course Detail. An entry checks the existing
backend current-plan reader: insufficient plans open Premium directly, never a
red error banner. Unknown/network failures do not pretend the plan is insufficient.

| Surface/state | Behavior |
| --- | --- |
| Any plan / course | Same visible Messages entry, no per-course entitlement visibility rule |
| Basic or Premium | Explicit tap opens existing Premium route, no chat mutation/banner |
| Pro Max | Opens full-page teacher inbox; backend still owns contact/send eligibility |
| Inbox | Merge authorized conversations and contacts by counterpart ID, not course |
| Existing pair | One row with avatar/name/preview/time/unread; open that conversation |
| New eligible teacher | Same row style; create pair only on explicit tap, no bottom sheet |
| PLAN_REQUIRED / 9451 | Premium navigation without red banner, including stale eligibility |
| Other access failure | Existing shared banner/retry; retain permitted history |
| Refresh / account switch | Deduplicate rows and work; retain list during refresh, cancel stale results |

Keep backend conversation ordering; append contacts without a loaded thread.
Never fetch message histories for previews or create conversations to populate
the inbox. Existing read-only/FCM routes remain authorized and unchanged.
Use compact full-width rows, dividers, existing typography and lazy lists, with
large-text-safe trailing metadata. No new bottom navigation tab or fake online state.

## Direct Entry and Scoped Realtime (Latest Refinement)

User-approved: preserve backend inbox order, enter a selected conversation
immediately, remove top-right refresh, compact/round the composer and use a
paperclip for the existing image attachment operation. No arbitrary file API.

Socket activation belongs to visible Courses/Messages routes, not app startup.
Keep session identity separate from connection activation: leaving the area or
backgrounding disconnects without ending the authenticated chat session. Route
leases share one socket across course/inbox/detail transitions; direct CHAT push
entry also activates it. Returning reconnects with a new ticket and backfills.

Known account-bound backend conversation snapshots render the header immediately;
authorized message REST still gates loading and the composer. Unknown/deep-link
IDs retain authorized lookup. Do not locally reorder inbox rows from message times.

The receiver currently drops any unparseable frame silently. Normalize numeric
wire IDs and decode text/UTF-8 frames; for an authenticated recognized chat signal
that cannot supply a complete message, invalidate the authorized REST view rather
than invent message fields. Queue overlapping invalidations so none is lost during
a fetch. No healthy-connection polling. Fixed diagnostic messages cover connection,
decode/fallback and reconnect only; no payload, URLs, IDs, tickets or raw errors.
Live teacher-web/student-mobile delivery still requires backend/device verification.

## Outgoing Bubbles And Composer (2026-11-16)

Approved user refinement: outgoing bubbles use the same framed shape as incoming,
with pale blue fill and no sender name/avatar. The latest outgoing message shows
its time inside the bubble and its delivery/read status underneath; successful
older outgoing messages omit both metadata rows. Pending/failed deliveries keep
their actionable status/retry so an older failure is not hidden.

The composer has a subtle rounded outline while unfocused and a primary outline
on focus. Send is inside that outline, keeps its 48dp target and enables only for
non-whitespace text with valid length and current send permission. An attachment
can be added to that text; the composer requires text before sending, as explicitly
requested. Repository/backend image-only capability is unchanged. Clearing the
accepted draft disables Send immediately. Preserve read-only/loading gates,
attachment preview/cancel, optimistic UUIDs, retries, viewport anchors and reads.

Verify empty/whitespace gating, outgoing latest status, retained failed retry,
successful send/clear and the existing small-screen/large-text/dark captures.

Verification: 52 relevant tests across chat widgets/navigation/inbox/messaging
and shared image-boundary checks pass. Scoped analyzer reports no issues;
formatter and diff whitespace checks pass. Inspected 390px/1x VI and 320px/2x
EN dark renders in `artifacts/ui-review/chat-composer-2026-11-16/`.
Logs: `artifacts/chat-composer-tests.log` and `artifacts/chat-composer-analyze.log`.
No app build or device run.
