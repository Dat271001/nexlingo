# Pro Max Chat Mobile Integration

Date: 2026-11-12; shared-inbox refinement: 2026-11-13.
Branch: `feat/progress-premium-wow-redesign` (unchanged).
Scope: teacher-student REST + WebSocket + existing FCM integration. Existing
uncommitted Course/Roadmap work was preserved. No commit, push, build or device test.

## IMPLEMENTED

- Feature-first domain contracts, DTO mapping, authenticated Dio repository,
  singleton realtime service, inbox/detail Cubits and GoRouter routes.
- Every plan sees the same Messages entry in Courses and Course Detail. The
  existing backend current-plan reader sends insufficient plans directly to
  Premium, without a red banner. Unknown/network errors do not imply an upgrade.
- The full-page inbox merges conversations and authorized contacts by teacher ID:
  one pair across all courses, compact avatar/name/preview/date/unread rows,
  backend thread ordering, new teachers appended, no contact-selection sheet.
  Pair creation happens only on explicit selection, never when rendering rows.
- Compact conversation list, backend ordering, pagination, avatar/preview/time,
  local loading, empty/error/retry states; no message-history prefetch for previews.
- Lazy chat history, date separators, bounded bubbles, multiline VI/EN composer,
  image preview, small delivery indicators, keyboard/SafeArea and read-only strip.
  Existing shared AppBar, images, localization and MaterialBanner are reused.
- Immediate optimistic UUID v4 messages; same UUID on retry; REST/WS/server-ID
  reconciliation; uncertain timeouts reconcile before explicit retry. Uploaded
  image URLs are reused; rate-limit failures do not automatically resend.
- Older cursor pagination, stable keys/visible anchor, near-bottom autoscroll and
  a new-message action while reading history. Read requests debounce the highest
  incoming message actually visible in the active foreground route.
- Image selection reuses the native picker/permission flow; validates signature
  and 5 MB size, supports preview/removal, upload progress/cancel, fullscreen
  viewing and unavailable-image fallback. No unsupported attachment APIs.
- Backend `canSend` controls sending, not the current course or a guessed plan.
  Errors 9451-9457 have explicit handling; permitted read-only history remains.
  Unavailable conversations clear stale protected content. Existing Premium route
  is offered where appropriate; mobile never grants eligibility itself.
- `CHAT` pushes are validated, wait for authentication, open authorized REST data
  and deduplicate navigation. Foreground pushes invalidate the relevant chat and
  unread count; they do not enter the announcement inbox or create OS duplicates.
- Account-scoped memory and request cancellation prevent late responses after
  logout/account switch. Private chat payloads, image URLs and tickets are redacted
  from network logs; no private message/draft history is persisted to disk.

## Confirmed Contracts

Verified against local `api-docs (12).json`; `chat_mobile_guide.md` supplies WS
envelopes. These are contract checks, not successful live-backend validation.

| Endpoint under `/api/v1` | Request / mapping |
| --- | --- |
| `GET /chat/contacts` | `counterpartId`, `courseNames`, `canChat`, `conversationId` |
| `GET /chat/conversations` | `page=0&size=20`; flat counterpart fields, `canSend`, `currentPage/content` |
| `POST /chat/conversations` | JSON `counterpartId`; one conversation per pair, not per course |
| `GET /chat/conversations/{id}/messages` | `before` / `after`, `size=30`; ascending list |
| `POST /chat/conversations/{id}/messages` | JSON `clientMessageId`, `content`, `attachmentUrl` |
| `POST /chat/conversations/{id}/read` | JSON `lastReadMessageId` |
| `GET /chat/unread-count` | `data.unreadCount`; authoritative reconciliation |
| `POST /realtime/ticket` | `data.ticket`, `data.expiresIn` |
| `POST /upload-image` | Multipart `file`; `data.url` |

REST messages use `mine` / `senderAvatar`; the WS guide uses a different message
shape. The mapper handles those separately and derives WS ownership from the
authenticated sender ID. It rejects invalid/cross-conversation or wrong-target data.

## Realtime Lifecycle

One shared socket for visible Courses/Messages routes in the authenticated session,
not during app startup. Route leases preserve it across course/inbox/detail hand-offs.
Leaving that area or backgrounding stops transport without ending the chat session.
Every connection attempt requests a new
single-use ticket, deriving `/api/v1/ws?ticket=...` from the configured backend
origin; the primary JWT is never placed in the URL. No ticket persistence/logging.
Frame subscription precedes the connected event and REST backfill. Event-ID,
message-ID and client-UUID deduplication cover duplicate/out-of-order delivery.
Reconnect backfills from the last confirmed REST cursor, not a later live event.
Retries use capped exponential backoff (1/2/4/8 seconds up to 30 seconds, jitter).
Background/logout cancels listeners, reconnect timers and sockets; foreground or
network restoration reconnects. Late old-socket callbacks cannot close a new one.
There is no healthy-connection polling loop. Unread reconciliation is event-driven.
Recognized incomplete message events request authorized REST recovery rather than
silently disappearing; overlapping invalidations queue a subsequent fetch. Numeric
wire IDs and text/UTF-8 frames are accepted without guessing message content.
Debug-only fixed lifecycle/decode logs never contain frame text, IDs, URLs or tickets.

## Files Changed

- New implementation: `lib/features/chat/{domain,data,presentation}/` and
  `lib/app/router/chat_routes.dart`.
- Integration: app scope/router/DI, classroom entity/mapper/pages/routes, notification
  target/parser/FCM/navigation scope, network log privacy and VI/EN localization.
- Tests: `test/features/chat/`; affected classroom, notification, logging, app scope
  and DI tests. Design and plan: `docs/superpowers/*/2026-11-12-pro-max-chat.md`.

`ChatInboxCubit` owns shared teacher rows and account-bound single-flight plan
checks, reusing the same BillingRepository as checkout. The temporary course-only
visibility controller has been removed. Existing FCM/conversation routes retain
backend-authorized read-only history. Both inbox and detail use focused navigation
without an overlapping bottom bar. Course detail's tab controller also initializes
before rendering, so an access-denied first load can be safely dismissed.

## TESTED

- Initial 2026-11-12 verification: **180 related tests passed**, including contract mapping, optimistic/retry/dedup,
  unknown send outcome, reconnect gap, logout, read cursors, permissions, images,
  scroll preservation, Course entry, FCM navigation and private logging.
  Evidence: `artifacts/chat-targeted-tests-final.log`.
- Scoped Flutter analyzer: **21 targets, no issues**.
  Evidence: `artifacts/chat-scoped-analyze-final.log`.
- Host widget renders inspected: conversation list and detail at 390 px, plus
  320 px with 1.6x VI and 2.0x EN/dark text. No observed overflow in these captures.
  Evidence: `artifacts/ui-review/chat-2026-11-12/`.
- Targeted formatter and `git diff --check` checked. No full-project analyzer/suite,
  emulator, physical-device test or application build was run.

Historical course-only entry verification (superseded): **82 chat/classroom tests passed**,
including newly denied/non-member/expired/missing-teacher cases, exact teacher
selection, mismatched backend counterpart rejection and safe single-flight open.
Scoped analyzer: **5 targets, no issues**. Formatter: 8 affected Dart files clean.
Host Course Detail renders inspected at 390 px / 1.0x and 320 px / 1.6x VI.
Evidence: `artifacts/chat-course-entry-tests.log`,
`artifacts/chat-course-entry-analyze.log`, `artifacts/ui-review/chat-2026-11-13/`.

Shared-inbox verification (2026-11-13): **221 targeted tests passed**,
including all-plan entry visibility, Basic/Premium upgrade without red banners,
9451 from contacts/open/detail, one thread per teacher across multiple courses,
new-pair creation only on tap, duplicate-tap/late-navigation protection, account
changes, existing message/realtime/push behavior and billing integration.
Host renders reviewed at 390 px / 1.0x VI, 320 px / 1.6x VI and 320 px / 2.0x
EN/dark. Evidence: `artifacts/chat-shared-inbox-tests.log` and
`artifacts/ui-review/chat-shared-inbox-2026-11-13/`.
Scoped analyzer: **9 targets, no issues**; formatter: **24 Dart files clean**;
`git diff --check` passed. Analyzer evidence: `artifacts/chat-shared-inbox-analyze.log`.

Latest direct-entry/scoped-realtime verification (2026-11-13): **232 targeted
tests passed**. Existing conversation rows render the account-bound header without
a redundant inbox metadata fetch; message REST still gates composition. Backend
inbox order is preserved. Both top-right refresh buttons are removed, while
pull-to-refresh/error retry remain. The compact rounded composer keeps a 48 px
minimum touch height and a paperclip for the existing image attachment flow.

Added coverage proves no socket connection on session binding/app startup,
visible Courses/Messages activation, route hand-off and disconnect without ending
the session. A real `dart:io` WebSocket connected to a loopback test server delivers
a teacher message directly to the open student conversation. Incomplete recognized
events recover through authorized REST, including overlapping invalidations.
Numeric wire IDs, binary UTF-8 frames, foreign-target rejection and private debug
logs are covered. This local transport test is not a live-backend/device test.

Scoped analyzer: **6 targets, no issues**; formatter: **23 Dart files clean**;
`git diff --check` passed. Final host renders inspected at 390 px / 1.0x VI and
320 px / 2.0x EN/dark; no observed overflow in those captures. Evidence:
`artifacts/chat-realtime-final-tests.log`,
`artifacts/chat-realtime-final-analyze.log`, and
`artifacts/ui-review/chat-realtime-2026-11-13/`.

## VERIFIED_NO_CHANGE

Existing Dio token refresh, subscription route, photo-picker permission mechanism,
shared image caching and Android FCM gateway are reused; no new dependency.
The existing Firebase gateway enables push on Android only. This work does not
claim to enable iOS push or change the app's platform configuration.

## BLOCKED_BY_BACKEND

- Initial historical read receipts: OpenAPI has no counterpart read cursor or
  per-message read flag. Show Sent until a verified counterpart `chat.read` event;
  do not fabricate historical Read after relaunch. Backend must expose an initial
  cursor if that behavior is required.
- No authorized GET-conversation-by-ID endpoint exists. This is **not a functional
  blocker**: push/deep-link resolution pages the authorized conversation list.
  A future detail endpoint would avoid that extra lookup for large inboxes.

## NEEDS_DEVICE_TEST

- Eligible Pro Max learner/teacher pair, shared teacher across multiple courses,
  expiry/read-only, revoked membership and all real business error responses.
- Two real accounts exchanging messages/read events; REST-before-WS and WS-before-
  REST; airplane mode, reconnect, background/foreground and account switching.
- Real server ticket/WS envelope and unread counts under concurrent messages.
- Native photo permissions/cancel, supported formats, oversized images, upload
  cancellation/failure/retry and fullscreen remote-image rendering.
- Android foreground/background/terminated CHAT notifications with restored auth,
  duplicate taps and disabled notification permission. iOS push requires the
  existing platform Firebase/APNs integration to be enabled separately.
- Long real histories, older-page anchors, keyboard, large text and weak networks.

No physical-device or live-backend success is claimed by this report.
