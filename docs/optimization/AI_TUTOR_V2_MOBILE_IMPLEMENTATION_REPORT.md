# AI Tutor V2 Mobile Implementation

Date: 2026-11-27. Extends the existing uncommitted V1/refactor on the current
branch; no branch switch, commit or unrelated changes reverted.

## Delivered

- Server configuration controls availability, question length and attachment
  types/size/count. No plan-specific Tutor quota constants remain in production.
- Per-message REST reconciliation starts after five silent seconds or reconnect,
  with a bounded retry budget and manual recovery. Background pauses recovery.
- Conversation-scoped WebSocket events retain sequencing, deduplication and early
  event buffering. Final content/citations/actions are authoritative, including
  empty arrays. Lagging snapshots do not restart finalized responses.
- Submitted exercise answers launch an editable Tutor question with actual
  attempt/item IDs. Error 9515 offers explicit continuation without context.
- Removed documents retain history, disable mutations and offer a new chat.
  Citation labels reflect PAGE, SLIDE, SHEET or SECTION; supported source actions
  navigate to existing vocabulary, grammar, exercise and material screens.
- TUTOR_DAILY usage appears unobtrusively above the composer and refreshes after
  sends and terminal/failure responses. Missing usage is not shown as unlimited.
- Subscription-limit dialogs show reset information and an upgrade action only
  for an explicit backend upgrade target. Rate limits use the shared app banner
  and server cooldown, without an upgrade prompt.
- Billing descriptions use server-rendered product text unchanged, replacing the
  hardcoded quota/benefit comparison. Nullable tutorDailyLimit is supported by the
  existing billing product model without deriving entitlements from it.
- Existing floating chat, drawer, Markdown rendering, cached history and narrow
  rebuild selectors remain intact. No new dependency or client-side AI algorithm.

## Main Files

- `lib/features/ai_tutor/domain/tutor.dart`
- `lib/features/ai_tutor/data/tutor_mapper.dart`, `tutor_repository_impl.dart`
- `lib/features/ai_tutor/presentation/bloc/tutor_chat_cubit.dart`,
  `tutor_stream_reducer.dart`
- `lib/features/ai_tutor/presentation/widgets/tutor_chat_context.dart`,
  `tutor_limit_dialog.dart`, composer, timeline, message and status widgets
- `lib/features/ai_tutor/presentation/pages/` and `navigation/tutor_presentation.dart`
- `lib/app/router/tutor_routes.dart`
- `lib/features/skill_practice/presentation/exercise_result_view.dart`
- `lib/features/premium/{domain,data,presentation}/` billing model and descriptions
- `lib/l10n/arb/app_{en,vi}.arb` and generated localization output
- `test/features/ai_tutor/tutor_v2{,_widgets}_test.dart`, updated Tutor and billing tests

## Verification

The initial focused Tutor, billing and skill-practice run passed 303 tests.
The full-suite run passed 3,602 tests. After the last guards and the new
result-navigation regression were added, the focused Tutor, premium-page and
exercise-widget rerun passed all 181 tests. Counts are from separate runs.
Render captures are local under `artifacts/ui-review/tutor-v2/` (not committed).
Reviewed context/quota, removed-document light/dark, narrow/large-text states and
server-description billing UI; corrected dialog typography after rendered review.

The final code-generation run completed and `flutter analyze --no-pub lib test`
reported no issues. All six V2 widget tests passed again with render capture
enabled; the Vietnamese limit dialog was visually checked at 320 px / 1.6x.
The development profile APK is at `build/app/outputs/flutter-apk/app-development-profile.apk`.
GitHub Actions was not run locally; unscoped local analysis also includes an
ignored, unrelated render fixture with two pre-existing unused-field warnings.

## Contract Boundaries

- Supplied November 26 changelogs supersede the older Tutor schemas in local
  `api-docs (16).json`. No new backend behavior is inferred from those old schemas.
- The current app purchases through Google products, not subscription-plan CRUD.
  Descriptions come from that existing endpoint. Tutor allowance comes from
  config/usage, not a fabricated per-plan table or descriptionTemplate.
- The existing material viewer does not accept a page/slide/sheet offset.
  Locations are displayed; material actions select the correct material. No
  unsupported attachment URL, file deletion or page-aware viewer was invented.
- Upgrade navigation uses the existing premium screen; there is no new purchase
  or automatic plan selection. Prices and checkout still use the native store.
- No live backend/provider session, iOS build or real-device raster profiling was
  performed. Render and rebuild tests are not device frame-time measurements.

## Real-Device Checklist

1. Verify dynamic limits/config disabled state on real basic and paid accounts.
2. Ask about a submitted question, edit the prompt and verify only IDs are sent.
3. Test 9515, remove context explicitly, then send a general question.
4. Disconnect during send/streaming; resume/reconnect, verify no duplicates and
   bounded recovery. An uncertain retry keeps its clientMessageId.
5. Test stop, partial failure/refund and authoritative final citations/actions.
6. Upload types permitted by current config, including XLSX only when enabled;
   observe processing/READY/FAILED/NO_TEXT, summarize and open source references.
7. Remove a bound material server-side, reopen chat and verify read-only history.
8. Exercise limit errors with/without upgradeTo and cooldown JSON/header fallback.
9. Switch accounts during upload/recovery; verify no previous messages or quota.
10. Check keyboard, accessibility text scale, TalkBack/VoiceOver and dark mode.
