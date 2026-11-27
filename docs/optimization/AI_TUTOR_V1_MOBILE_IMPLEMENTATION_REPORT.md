# AI Tutor V1 Mobile Implementation

Date: 2026-11-26. Implemented on the existing branch; no commit or push.

## Delivered Journey

- Practice -> NexLingo AI -> paginated conversations -> new/existing chat.
- Ask, ordered streaming, stop, retry, Markdown, copy, citations and learning actions.
- Course material READY -> Ask AI -> material-bound conversation and summary.
- Native PDF/DOCX/PPTX/TXT picker -> streamed upload -> document status -> summary.
- Confirmed conversation deletion; retained content during refresh and recovery.
- All subscription plans can enter. Error 9512 updates the entry and is refreshable.
- Shared blue AppBar, existing theme/tokens, shared AppNotification error banner,
  localized English/Vietnamese text, keyboard-safe composer and accessible buttons.

## Implementation Map

| Area | Files |
| --- | --- |
| Domain and API | `lib/features/ai_tutor/domain/tutor.dart`, `data/tutor_mapper.dart`, `data/tutor_repository_impl.dart` |
| State and streaming | `presentation/bloc/tutor_chat_cubit.dart`, `tutor_list_cubit.dart`, `tutor_stream_reducer.dart` |
| Chat, history and workspace | `presentation/pages/` |
| Message, timeline, composer and status UI | `presentation/widgets/` |
| Source routing and entry | `presentation/navigation/` |
| Floating panel and draggable bubble | `presentation/overlay/` |
| App integration | `lib/app/router/tutor_routes.dart`, `app_router.dart`, DI network module and generated registration |
| Shared socket | `lib/features/chat/data/chat_realtime_service.dart` |
| Learning entry points | Practice page, classroom material entity/mapper/tile, grammar catalog initial filter and route |
| Dependencies/localization | `pubspec.yaml`, lockfile, EN/VI ARBs and generated localizations |
| Tests | `test/features/ai_tutor/` repository, reducer, cubit, shared-socket and widget tests |

Feature-first domain/data/presentation boundaries remain intact. Cubits own state,
not navigation or dialogs. Repositories use the existing authenticated Dio, token
refresh coordinator and session revision. `file_selector` adds native document
selection; the existing Markdown renderer is reused. `markdown` is declared
directly for typed citation syntax rather than relying on a transitive dependency.

## REST And Realtime

Under `/api/v1/tutor`: GET/POST conversations, GET/DELETE conversation, GET/POST
conversation messages, POST message cancel, POST conversation attachments and
GET document. Messages use `beforeId` with size 30; conversations use page/size 20.

The existing shared socket dispatches `tutor.delta`, `tutor.citations`,
`tutor.actions`, `tutor.done`, `tutor.error`, and `tutor.document` to a separate
typed stream. Teacher `chat.*` routing, connection ownership and ticket acquisition
are unchanged. Tutor does not create a second socket or contact an AI provider.

## Correctness And Performance

- Each new send gets a UUID. Uncertain retry retains both UUID and payload;
  explicitly retrying a FAILED answer creates a new UUID. Double submission is blocked.
- Early events are buffered, then associated with acknowledged message IDs.
  Unknown events never create visible messages or cross conversation boundaries.
- Delta sequence starts at one; gaps are buffered and duplicates ignored.
  Terminal content replaces partial text. Late metadata remains accepted.
  Conflicting terminal states/content trigger authoritative REST reconciliation.
- REST streaming snapshots are not concatenated with deltas without a known sequence
  baseline. Version guards prevent in-flight REST from overwriting newer events.
- UI publishes batches at 48 ms. Completed Markdown widgets are retained between
  message updates. Lists are lazy, and reading history does not force scrolling.
- Orphan buffers are limited to 16 message IDs, 128 events/64 KiB per ID and a
  30-second validity window. Expired buffers are discarded on subsequent access.
  Delta gaps are bounded; oversized streams fall back to REST.
- History uses a 300-message moving window, not a permanent history cutoff.
  Older pages remain reachable; the latest-message button reloads the newest window.
  Conversations retain at most 200 entries while paging; pull refresh returns to page one.
- A 15-second inactivity watchdog starts bounded recovery, with at most three
  automatic REST attempts and backoff. Healthy known deltas reset the watchdog.
  Exhaustion shows a check-again state instead of endless polling.
- Background/covered routes stop polling. The document sheet remains part of the
  active journey, so READY updates and summary work while it is open.
- Other-device terminal events are coalesced into REST reads. REST establishes
  membership because V1 events contain no conversation ID.
- Upload streams bytes instead of loading whole files. Limits: 10 MiB and three
  attachments; XLSX is rejected. Ambiguous uploads reconcile before another attempt.

## Security And Privacy

Requests use the shared private-payload logging flag. Raw provider errors are not
shown. Conversation/document identity checks reject conflicting IDs. Auth revision
checks and cancellation prevent late results restoring a previous account's state.
Logout clears content, drafts and event buffers. No private chat/document cache was
introduced. Denied conversation/document responses remove related visible content.

External Markdown links require HTTPS, a host and no embedded credentials; images
are not fetched from arbitrary Markdown URLs. Rendering does not execute HTML.
Source/action IDs resolve only through existing supported learning routes. No AI
action changes XP, mastery, grades, access rights or learning progress.

## Contract Decisions

- Source: `mobile_changes_2026-11-25_ai_tutor.md`, `api-docs (15).json` and the
  November 25 implementation notes. V2 documents describe future capabilities only.
- Question length is the safer documented 1,000 characters despite Swagger's 4,000.
- Valid 2xx responses are accepted, including 201/202, with envelope validation.
- Nullable JsonNode citations/actions are parsed into typed models; invalid optional
  metadata is ignored. Unknown enum values do not crash the client.
- Missing content in `tutor.error` preserves partial text and requests reconciliation.
- `EXERCISE_ITEM` citation IDs are not assumed to be exercise IDs. They show source
  metadata until the backend contract identifies a reliable destination.
- `OPEN_EXERCISE` uses the existing exercise resolver. Grammar uses the existing
  grammar catalog filtered by grammar-point ID. Material links require course context.
- V1 has no original-file URL for attachments. No invented download/page endpoint is used.
- V1 has no sequence baseline for REST snapshots, feature-config endpoint, message
  recovery endpoint or attachment idempotency contract; none was invented.

V2 changes should primarily extend the mapper/repository, typed events and source
dispatcher. Feedback, voice, image upload, rename and other unsupported capabilities
are deliberately absent.

## Original V1 Verification

- Dependency resolution and localization generation completed.
- Full build_runner generation completed; DI registration is generated, not handwritten.
- CI-style format check of tracked Dart files plus new Dart files passed.
- `flutter analyze --no-pub lib test`: clean. An unscoped local analyze also scans
  ignored `artifacts/ui-review/rive-mascot/profile_fixture.dart`, which has two existing
  unused-field warnings; that unrelated fixture and analyzer rules were not changed.
- Full `flutter test --no-pub --reporter expanded`: 3,554 tests passed. Final isolated
  Tutor rerun after additional lifecycle/pagination guards: 67 tests passed.
- Final Android development profile APK built successfully (89-second incremental
  run): `build/app/outputs/flutter-apk/app-development-profile.apk`.
- Inspected rendered chat at 320 px/1.6 text, 390 px/1.0 and 800 px/2.0 dark; also
  inspected prompts and document processing sheet. Captures are under
  `artifacts/ui-review/ai-tutor-v1/` and use the repository's test font helper.
- Widget tests cover keyboard clearance, preserving history scroll position, shared
  errors, disabled states, material aiStatus and READY updates inside the open sheet.
- No live provider call, real-device performance measurement or iOS build was run.
  Windows cannot perform the Xcode build. GitHub Actions was not executed here.

Build warnings concern existing Firebase/Rive Kotlin Gradle plugin migration and
Java source/target 8 deprecation. No dependency upgrade or CI suppression was made
to hide those warnings. The profile APK is a smoke-test artifact, not a size-optimized
production release package.

## Device QA

1. Install a rebuilt app, since the native document-picker plugin is new.
2. Open Practice -> NexLingo AI on a free account and a paid account.
3. Ask a question, stop mid-answer, retry a failed answer and reopen its history.
4. Toggle airplane mode during a send; retry once and confirm one message pair.
5. Background/resume during streaming; confirm final text and no endless loading.
6. Upload each supported file type, cancel the picker, reject oversized/XLSX files,
   observe PROCESSING -> READY in the sheet, then summarize.
7. Test material access revoked, truncated/expired documents, and 9512 -> restored service.
8. Open vocabulary/grammar/exercise/material actions and return to the same conversation.
9. Check simultaneous sessions on two devices and normal teacher chat alongside Tutor.
10. Log out during upload/streaming, log in as another learner and verify no old content.
11. Try large system text, keyboard, TalkBack/VoiceOver, long titles and long histories.

## Clean Chat Refactor (2026-11-27)

- Split page composition, side effects, timeline, composer, documents and message
  rendering into focused components. Existing REST/WS contracts stay unchanged.
- Token batches update only the affected message selector. The list delegate,
  previous message widgets, composer and toolbar do not rebuild for text-only
  deltas; stable keys retain row state when new messages are appended.
- Cache immutable sorted reducer snapshots until a message changes. Keep Markdown
  widgets until content, citations or inherited rendering dependencies change.
- Retain the history controller across drawer opens and keep cached rows visible
  during refresh. Keep private data in memory only, with existing session cleanup.
- Bubble dragging updates only the bubble; minimize retains draft/chat state.
  Lower panel/bubble elevation, neutral learner bubbles, unframed AI answers and
  compact prompt rows avoid extra decorative rendering.
- New regression coverage checks snapshot caching/immutability, streaming rebuild
  isolation, row-state preservation, retained drawer refresh and isolated dragging.
- Tutor suite: 85 tests passed. Rendered conversation, empty prompts, history drawer
  and keyboard states inspected at 320/390 px light and 800 px dark, including
  1.6x/2x text, under `artifacts/ui-review/tutor-clean-2026-11-27/`.
- Related Home, seasonal hero, chat connection boundary and router regression
  suites: 317 tests passed (402 tests across the two scoped runs).
- Final `flutter analyze --no-pub lib test`: no issues. Scoped formatter checks
  passed; six render/isolation tests passed again after test lint cleanup.
- This refactor does not include a fresh APK/iOS build or real-device raster
  measurement. Earlier V1 build/full-suite results above are historical, not reruns.

