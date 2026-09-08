# Pronunciation Learning IPA Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use
> superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use
> checkbox (`- [ ]`) syntax for tracking.

**Goal:** Migrate Nexlingo's production Pronunciation Learning runtime from
the old pronunciation backend/local exercise model to the verified IPA
backend while preserving shared Placement audio behavior.

**Architecture:** Follow the approved spec exactly. Production Pronunciation
uses one PronunciationLearningRepository domain contract backed by the new
IPA API through the existing authenticated Dio stack. Reusable
recorder/playback/permission infrastructure remains backend-independent and
must not regress Placement Test.

**Tech Stack:** Flutter, Dart, BLoC/Cubit, Retrofit/Dio, Freezed/json
serialization where already used by the repository, AutoRoute/current router,
existing audio/permission infrastructure, Flutter test.

**Spec:**
docs/superpowers/specs/2026-09-01-pronunciation-learning-ipa-migration-design.md

## Global Constraints

- Backend facts are verified against `https://english-app-backend-production.onrender.com/v3/api-docs` with verification date 2026-09-01.
- `/practice/pronunciation` renders the new IPA-backed Pronunciation Home.
- Production Pronunciation uses one `PronunciationLearningRepository` domain contract backed by `/api/v1/ipa/phonemes/*`.
- Use the existing authenticated Dio/token/session stack; do not add a second Dio, auth interceptor, token manager, or session stack.
- Remove production reachability of old Dialogue, global history, old attempt detail, and old local sentence-exercise runtime.
- Dialogue Pronunciation Practice is temporarily unavailable in the migrated Pronunciation Learning module because the current IPA OpenAPI exposes no verified dialogue contract.
- Do not keep the old Dialogue backend reachable from production and do not invent a Dialogue IPA API.
- Remove the old global pronunciation history UX from production because the verified IPA backend only provides per-phoneme history.
- Preserve shared recorder, playback, microphone permission, generic audio file, error/loading, and reusable shared UI infrastructure when still useful.
- Preserve Placement Test recording/playback behavior.
- Presentation must not own Dio, raw response bytes, auth headers, MIME conversion, or temporary-file creation/cleanup.
- Media preparation stays below presentation and may live in the most appropriate existing repository/media abstraction.
- Real audio -> verified TTS fallback -> unavailable gracefully.
- Learner recording temp lifecycle and TTS temp lifecycle are separate.
- Practice Result remains state inside the Practice route, not a result route.
- Practice submission sends only query `exampleWordId` and multipart part `audio`.
- Valid `exampleWordId` and valid recorded audio file are practice execution-critical; display word text is not automatically submission-critical.
- Do not send old practice metadata such as `target_text`, `exercise_id`, `dialogueId`, `turnId`, or `attemptId`.
- One explicit learner Submit creates at most one active scoring POST.
- Do not automatically retry pronunciation scoring POST requests.
- Do not invent pass/fail, CEFR movement, mastery transitions, correction guidance, XP, streaks, or learning metrics not returned by the backend.
- Unknown backend enum values preserve raw values and are not guessed into existing known values.
- Use defensive nullability mapping because OpenAPI schemas do not mark all fields as required.
- App-owned labels, buttons, helper text, validation, empty states, retry labels, and errors use the existing localization system.
- Backend-owned educational content is rendered only from verified backend fields and must not be locally machine-translated or invented.
- No production runtime path may call `/api/v1/pronunciation/assess`, `/api/v1/pronunciation/dialogues`, or `/api/v1/pronunciation/attempts`.
- Do not change Authentication, Placement Test, App Onboarding, Goal Survey, token refresh, or account setup behavior except compile/import adjustments required by the Pronunciation migration.
- Do not create a feature-flag framework solely to keep the old runtime alive.
- Use existing `ThemeData`, `AppColors`, `AppColorScheme`, `AppTypography`, `AppSpacing`, `AppRadius`, responsive helpers, and shared state widgets where they fit.
- Do not create shared abstractions such as `AppCard`, `AppButton`, or `AppScaffold` without demonstrated reuse or a clear product-level pattern.
- Rendered-state verification must cover 320x568, normal phone, `TextScaler` around 1.6, and 1024x768.
- Physical-device E2E must record real IPA contract evidence without logging tokens or raw audio contents.

---

## Existing File -> Action Inventory

### KEEP

- `lib/features/pronunciation/domain/repositories/audio_recording_repository.dart`: shared recording contract used by Placement Test and new IPA Practice.
- `lib/features/pronunciation/domain/repositories/audio_playback_repository.dart`: shared playback contract used by Placement Test and new Pronunciation media playback.
- `lib/features/pronunciation/domain/repositories/permission_repository.dart`: shared microphone permission contract.
- `lib/features/pronunciation/domain/entities/recorded_audio.dart`: shared learner recording value used by Placement Test and new IPA Practice.
- `lib/features/pronunciation/domain/entities/audio_format.dart`: current standard audio format, verified by tests and physical E2E before relying on production upload acceptance.
- `lib/features/pronunciation/domain/entities/playback_state.dart`: shared playback state.
- `lib/features/pronunciation/domain/entities/microphone_permission_status.dart`: shared permission state.
- `lib/features/pronunciation/data/repositories/audio_recording_repository_impl.dart`: keep behavior unchanged unless production IPA upload rejects the current format.
- `lib/features/pronunciation/data/repositories/audio_playback_repository_impl.dart`: keep behavior unchanged; wrap media preparation below presentation instead of creating one player per card.
- `lib/features/pronunciation/data/repositories/permission_repository_impl.dart`: keep behavior unchanged.
- `lib/app/di/modules/pronunciation_module.dart`: keep third-party `AudioRecorder` and `AudioPlayer` registration.
- `lib/app/di/modules/network_module.dart`: keep existing authenticated Dio stack; add new IPA API registration through this module.
- `lib/shared/widgets/app_loading_indicator.dart`, `lib/shared/widgets/app_empty_state.dart`, `lib/shared/widgets/app_error_state.dart`, `lib/shared/widgets/app_section_header.dart`: reuse for Pronunciation states.
- `lib/shared/notifications/app_notification.dart`, `lib/shared/notifications/app_notification_banner.dart`, `lib/shared/notifications/app_notification_data.dart`: reuse for action-scoped failures where meaningful content remains.
- `lib/core/responsive/app_breakpoints.dart`, `lib/core/responsive/content_constraints.dart`, `lib/core/responsive/device_class.dart`, `lib/core/responsive/responsive_builder.dart`, `lib/core/responsive/responsive_info.dart`: use existing responsive helpers.
- `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`, `test/features/placement_test/presentation/placement_test_view_test.dart`, `test/features/onboarding/presentation/onboarding_page_test.dart`, `test/features/onboarding/data/onboarding_repository_impl_test.dart`: keep and run as regression coverage if shared audio files change.

### MODIFY

- `lib/app/router/app_router.dart`: replace old Pronunciation route tree with the new IPA route hierarchy, keep stable entry `/practice/pronunciation`, and keep GoRouter/session behavior unchanged.
- `lib/app/di/modules/network_module.dart`: add `PronunciationLearningApi`, remote data source, repository, media temp store registrations using existing authenticated backend Dio.
- `lib/app/di/injection.config.dart`: generated by build_runner after new injectable registrations and old injectable registrations are removed.
- `lib/features/home/presentation/home_page.dart`: retarget Home pronunciation CTA to new Pronunciation Home and remove production Dialogue/global History navigation.
- `lib/features/practice/presentation/practice_page.dart`: retarget Pronunciation entry to new Pronunciation Home and remove old Dialogue/global History actions; localize touched hardcoded copy.
- `lib/features/pronunciation/presentation/widgets/recording_controls.dart`: change only if needed to remove dependency on old `PronunciationPracticeStatus`; keep behavior compatible with Placement-related stubs/tests.
- `lib/features/pronunciation/presentation/widgets/recoverable_error_panel.dart`: reuse or narrow compatibility changes for new practice errors.
- `lib/features/pronunciation/presentation/widgets/reference_audio_player.dart`: reuse or refit to semantic playback actions without owning Dio/temp files.
- `lib/features/pronunciation/presentation/widgets/upload_progress_panel.dart`: reuse for IPA submitting state where it still fits.
- `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`: add app-owned IPA labels, actions, empty/error/retry/accessibility copy; remove or stop using obsolete old flow copy only where touched.
- `lib/l10n/generated/app_localizations.dart`, `lib/l10n/generated/app_localizations_en.dart`, `lib/l10n/generated/app_localizations_vi.dart`: generated by `fvm flutter gen-l10n`.
- `pubspec.yaml`: remove `assets/data/pronunciation_exercises.json` only after old local exercise source is deleted and no code/test reference remains.
- `docs/product/PRODUCT.md`, `docs/product/USER_FLOWS.md`: update after implementation with verified IPA runtime evidence and Dialogue blocker.
- `docs/product/COMPONENTS.md`: update only if reusable Pronunciation component families materially change.
- `test/app/router/app_router_test.dart`: migrate route assertions to new IPA routes and verify old production routes no longer instantiate old API-backed screens.

### CREATE

- `lib/features/pronunciation/domain/entities/backend_localized_text.dart`
- `lib/features/pronunciation/domain/entities/ipa_audio_source.dart`
- `lib/features/pronunciation/domain/entities/ipa_enums.dart`
- `lib/features/pronunciation/domain/entities/ipa_example_word.dart`
- `lib/features/pronunciation/domain/entities/ipa_phoneme.dart`
- `lib/features/pronunciation/domain/entities/ipa_practice_history_item.dart`
- `lib/features/pronunciation/domain/entities/ipa_practice_result.dart`
- `lib/features/pronunciation/domain/entities/ipa_bookmark.dart`
- `lib/features/pronunciation/domain/entities/ipa_mastery.dart`
- `lib/features/pronunciation/domain/entities/ipa_minimal_pair.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_rule.dart`
- `lib/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart`
- `lib/features/pronunciation/data/api/pronunciation_learning_api.dart`
- `lib/features/pronunciation/data/api/pronunciation_learning_api.g.dart`
- `lib/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart`
- `lib/features/pronunciation/data/dto/pronunciation_learning_dtos.dart`
- `lib/features/pronunciation/data/dto/pronunciation_learning_dtos.g.dart`
- `lib/features/pronunciation/data/media/pronunciation_tts_temp_file_store.dart`
- `lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_home_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_library_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_practice_event.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_practice_state.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_history_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_rules_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/minimal_pairs_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_home_screen.dart`
- `lib/features/pronunciation/presentation/screens/ipa_library_screen.dart`
- `lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart`
- `lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart`
- `lib/features/pronunciation/presentation/screens/ipa_history_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart`
- `lib/features/pronunciation/presentation/screens/minimal_pairs_screen.dart`
- `lib/features/pronunciation/presentation/screens/ipa_mastery_screen.dart`
- `lib/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart`
- `lib/features/pronunciation/presentation/widgets/ipa_audio_button.dart`
- `lib/features/pronunciation/presentation/widgets/ipa_bookmark_button.dart`
- `lib/features/pronunciation/presentation/widgets/ipa_example_word_card.dart`
- `lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart`
- `lib/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart`
- `lib/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart`
- `test/features/pronunciation/domain/entities/backend_localized_text_test.dart`
- `test/features/pronunciation/domain/entities/ipa_enums_test.dart`
- `test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart`
- `test/features/pronunciation/data/dto/pronunciation_learning_dto_test.dart`
- `test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart`
- `test/features/pronunciation/data/media/pronunciation_tts_temp_file_store_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_home_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/ipa_library_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/ipa_detail_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart`
- `test/features/pronunciation/presentation/bloc/ipa_history_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_rules_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/minimal_pairs_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/ipa_mastery_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_playback_cubit_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_home_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_rule_detail_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_learning_widget_test_app.dart`

### DELETE LATER

Delete these exact files only after Task 15 reference checks prove no production or migrated test references remain:

- `assets/data/pronunciation_exercises.json`
- `lib/features/pronunciation/data/api/pronunciation_assessment_api.dart`
- `lib/features/pronunciation/data/api/pronunciation_assessment_api.g.dart`
- `lib/features/pronunciation/data/data_sources/exercise_local_data_source.dart`
- `lib/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl.dart`
- `lib/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart`
- `lib/features/pronunciation/data/repositories/pronunciation_dialogue_repository_impl.dart`
- `lib/features/pronunciation/data/repositories/pronunciation_exercise_repository_impl.dart`
- `lib/features/pronunciation/data/dto/assessment_model_dto.dart`
- `lib/features/pronunciation/data/dto/assessment_model_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/assessment_model_dto.g.dart`
- `lib/features/pronunciation/data/dto/assessment_response_dto.dart`
- `lib/features/pronunciation/data/dto/assessment_response_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/assessment_response_dto.g.dart`
- `lib/features/pronunciation/data/dto/attempt_detail_response_dto.dart`
- `lib/features/pronunciation/data/dto/attempt_detail_response_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/attempt_detail_response_dto.g.dart`
- `lib/features/pronunciation/data/dto/attempt_list_item_dto.dart`
- `lib/features/pronunciation/data/dto/attempt_list_item_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/attempt_list_item_dto.g.dart`
- `lib/features/pronunciation/data/dto/attempt_list_response_dto.dart`
- `lib/features/pronunciation/data/dto/attempt_list_response_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/attempt_list_response_dto.g.dart`
- `lib/features/pronunciation/data/dto/exercise_dto.dart`
- `lib/features/pronunciation/data/dto/exercise_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/exercise_dto.g.dart`
- `lib/features/pronunciation/data/dto/probabilities_response_dto.dart`
- `lib/features/pronunciation/data/dto/probabilities_response_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/probabilities_response_dto.g.dart`
- `lib/features/pronunciation/data/dto/pronunciation_audio_quality_dto.dart`
- `lib/features/pronunciation/data/dto/pronunciation_audio_quality_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/pronunciation_audio_quality_dto.g.dart`
- `lib/features/pronunciation/data/dto/pronunciation_content_match_dto.dart`
- `lib/features/pronunciation/data/dto/pronunciation_content_match_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/pronunciation_content_match_dto.g.dart`
- `lib/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.dart`
- `lib/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto.g.dart`
- `lib/features/pronunciation/data/dto/pronunciation_dialogue_dto.dart`
- `lib/features/pronunciation/data/dto/pronunciation_dialogue_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/pronunciation_dialogue_dto.g.dart`
- `lib/features/pronunciation/data/dto/pronunciation_error_response_dto.dart`
- `lib/features/pronunciation/data/dto/pronunciation_practice_context_dto.dart`
- `lib/features/pronunciation/data/dto/pronunciation_practice_context_dto.freezed.dart`
- `lib/features/pronunciation/data/dto/pronunciation_practice_context_dto.g.dart`
- `lib/features/pronunciation/domain/entities/assessment_model.dart`
- `lib/features/pronunciation/domain/entities/assessment_probabilities.dart`
- `lib/features/pronunciation/domain/entities/assessment_result.dart`
- `lib/features/pronunciation/domain/entities/difficulty_level.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_attempt_status.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_audio_quality.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_classification.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_content_match.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_dialogue.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_exercise.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_failure_details.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_practice_context.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_practice_target.dart`
- `lib/features/pronunciation/domain/entities/pronunciation_submission_session.dart`
- `lib/features/pronunciation/domain/mappers/pronunciation_attempt_detail_mapper.dart`
- `lib/features/pronunciation/domain/repositories/pronunciation_assessment_repository.dart`
- `lib/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart`
- `lib/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart`
- `lib/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart`
- `lib/features/pronunciation/domain/services/dialogue_partner_speech_service.dart`
- `lib/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_detail_event.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_detail_state.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_event.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_event.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_state.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_state.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_event.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_event.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_state.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_state.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_event.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_state.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_history_event.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_history_event.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_history_state.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_history_state.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_practice_bloc.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_practice_event.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_practice_event.freezed.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart`
- `lib/features/pronunciation/presentation/bloc/pronunciation_practice_state.freezed.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_attempt_detail_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_dialogue_detail_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_dialogue_list_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_exercise_list_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_history_screen.dart`
- `lib/features/pronunciation/presentation/screens/pronunciation_practice_screen.dart`
- `lib/features/pronunciation/presentation/widgets/assessment_result_card.dart`
- `lib/features/pronunciation/presentation/widgets/attempt_detail_card.dart`
- `lib/features/pronunciation/presentation/widgets/attempt_summary_tile.dart`
- `lib/features/pronunciation/presentation/widgets/classification_badge.dart`
- `lib/features/pronunciation/presentation/widgets/content_match_banner.dart`
- `lib/features/pronunciation/presentation/widgets/phoneme_feedback_chip.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_colored_text.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_detailed_feedback_section.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_exercise_card.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_exercise_filter.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_history_card.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_score_card.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_technical_details.dart`
- `lib/features/pronunciation/presentation/widgets/pronunciation_word_feedback_card.dart`
- `test/features/pronunciation/data/api/pronunciation_assessment_api_contract_test.dart`
- `test/features/pronunciation/data/data_sources/exercise_local_data_source_test.dart`
- `test/features/pronunciation/data/dto/assessment_response_dto_test.dart`
- `test/features/pronunciation/data/dto/attempt_dto_test.dart`
- `test/features/pronunciation/data/dto/exercise_dto_property_test.dart`
- `test/features/pronunciation/data/dto/exercise_dto_test.dart`
- `test/features/pronunciation/data/dto/pronunciation_detailed_feedback_dto_test.dart`
- `test/features/pronunciation/data/dto/pronunciation_dialogue_dto_test.dart`
- `test/features/pronunciation/data/dto/pronunciation_error_response_dto_test.dart`
- `test/features/pronunciation/data/dto/pronunciation_freezed_dto_contract_test.dart`
- `test/features/pronunciation/data/repositories/pronunciation_assessment_repository_impl_test.dart`
- `test/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl_test.dart`
- `test/features/pronunciation/data/repositories/pronunciation_exercise_repository_impl_test.dart`
- `test/features/pronunciation/domain/entities/pronunciation_classification_property_test.dart`
- `test/features/pronunciation/domain/entities/pronunciation_classification_test.dart`
- `test/features/pronunciation/domain/entities/pronunciation_practice_target_test.dart`
- `test/features/pronunciation/domain/entities/pronunciation_submission_session_test.dart`
- `test/features/pronunciation/domain/services/pronunciation_attempt_analysis_coordinator_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_detail_bloc_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_dialogue_bloc_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_dialogue_session_bloc_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_freezed_state_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_history_bloc_test.dart`
- `test/features/pronunciation/presentation/bloc/pronunciation_practice_bloc_test.dart`
- `test/features/pronunciation/presentation/widgets/assessment_result_card_test.dart`
- `test/features/pronunciation/presentation/widgets/phoneme_feedback_chip_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_attempt_detail_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_colored_text_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_dialogue_detail_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_exercise_list_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_history_screen_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_modern_result_components_test.dart`
- `test/features/pronunciation/presentation/widgets/pronunciation_practice_screen_test.dart`

### ISOLATE

- `lib/features/pronunciation/presentation/widgets/recording_controls.dart`, `reference_audio_player.dart`, `recoverable_error_panel.dart`, and `upload_progress_panel.dart`: isolate any old-status assumptions behind small generic props if they are still reusable for IPA; delete only if new IPA-specific widgets make them dead and Placement tests remain green.
- Old Superpowers specs/plans under `docs/superpowers/specs/2026-07-*` and `docs/superpowers/plans/2026-07-*`: keep as historical documentation; do not treat old `/api/v1/pronunciation/*` design as current product truth.
- `artifacts/physical-e2e/`: untracked runtime evidence directory from prior work; do not modify during implementation unless physical E2E explicitly writes new evidence there after automated verification.

## Plan-Time OpenAPI Revalidation

Planning re-read `https://english-app-backend-production.onrender.com/v3/api-docs`
on 2026-09-01. The IPA endpoint set and schemas still match the approved
spec:

- `GET /api/v1/ipa/phonemes`
- `GET /api/v1/ipa/phonemes/{id}`
- `POST /api/v1/ipa/phonemes/{id}/bookmark`
- `GET /api/v1/ipa/phonemes/{id}/history`
- `GET /api/v1/ipa/phonemes/bookmarks`
- `GET /api/v1/ipa/phonemes/mastery`
- `GET /api/v1/ipa/phonemes/minimal-pairs`
- `POST /api/v1/ipa/phonemes/practice`
- `GET /api/v1/ipa/phonemes/rules`
- `GET /api/v1/ipa/phonemes/rules/{id}`
- `GET /api/v1/ipa/phonemes/tts/stream`

OpenAPI still marks IPA DTO properties as optional. The implementation must use
defensive domain mapping and must not infer required fields beyond execution
needs.

## Execution Setup

- [ ] Confirm the executor is on the approved implementation base branch after the plan is approved: `git branch --show-current`.
- [ ] Record the immutable base SHA before creating or checking out the implementation branch: `IMPLEMENTATION_BASE="$(git rev-parse main)"`.
- [ ] Create execution isolation with `superpowers:using-git-worktrees` if the selected execution workflow requires it.
- [ ] Use branch name `feat/pronunciation-learning-ipa-migration` unless the user selects a different name during execution approval.
- [ ] Before each code task, read the approved spec and the task block being executed.
- [ ] For new public APIs, create only compile-ready inert signatures needed for the focused behavioral RED; missing symbols or broken imports do not count as RED.
- [ ] Each task must commit only after focused verification, task self-review, and no unexpected dirty files.

## Task 0: Planning Artifact Handoff Into Implementation Worktree

**Why this task exists**

The approved spec and this plan are currently untracked in the main checkout.
A fresh implementation worktree created from `main` will not contain them
unless the executor explicitly copies and commits them first.

**Files**

- Copy into implementation worktree: `docs/superpowers/specs/2026-09-01-pronunciation-learning-ipa-migration-design.md`
- Copy into implementation worktree: `docs/superpowers/plans/2026-09-01-pronunciation-learning-ipa-migration.md`
- Do not copy: `artifacts/physical-e2e/`

**Interfaces**

- Consumes: approved untracked spec and approved untracked plan from
  `D:\Flutter_Projects\nexlingo`.
- Produces: first implementation-branch commit containing only the approved
  spec and plan.

- [ ] **Step 1: Use the worktree skill**

Announce:

```text
I'm using the using-git-worktrees skill to set up an isolated workspace.
```

Use `superpowers:using-git-worktrees` after implementation approval and before
Task 1. Detect whether execution is already in an isolated linked worktree.
If already isolated, reuse it and do not create another worktree. If not
isolated, prefer the platform/native worktree mechanism when available. Use
git-worktree fallback only when no native mechanism exists. For a project-local
`.worktrees` or `worktrees` fallback, verify that directory is git-ignored
before creating it. Do not hardcode
`D:\Flutter_Projects\nexlingo_worktrees\pronunciation-learning-ipa-migration`
unless that location is explicitly selected by the execution owner.

The intended implementation branch name is:

```text
feat/pronunciation-learning-ipa-migration
```

- [ ] **Step 2: Record base SHA**

From `D:\Flutter_Projects\nexlingo`, run:

```bash
git checkout main
git pull --ff-only
IMPLEMENTATION_BASE="$(git rev-parse main)"
git status --short
```

Expected: `git status --short` shows only the already-known untracked plan/spec
and `artifacts/physical-e2e/`, or shows no untracked files if the user committed
the planning artifacts before execution approval.

- [ ] **Step 3: Create isolated implementation worktree**

Use the worktree location and mechanism selected by
`superpowers:using-git-worktrees`. If the skill chooses git-worktree fallback,
the fallback branch name remains `feat/pronunciation-learning-ipa-migration`.
Before using a project-local fallback directory, run:

```powershell
if (Test-Path -LiteralPath '.worktrees') {
  git check-ignore -q .worktrees
  if ($LASTEXITCODE -ne 0) { throw '.worktrees is not git-ignored.' }
}
if (Test-Path -LiteralPath 'worktrees') {
  git check-ignore -q worktrees
  if ($LASTEXITCODE -ne 0) { throw 'worktrees is not git-ignored.' }
}
```

Do not manually run `git worktree add` as the primary path when the skill can
create or select the isolated workspace.

- [ ] **Step 4: Copy only the approved planning artifacts**

Run:

```powershell
$sourceRoot = 'D:\Flutter_Projects\nexlingo'
$worktreeRoot = (Get-Location).Path
Copy-Item -LiteralPath "$sourceRoot\docs\superpowers\specs\2026-09-01-pronunciation-learning-ipa-migration-design.md" -Destination "$worktreeRoot\docs\superpowers\specs\2026-09-01-pronunciation-learning-ipa-migration-design.md"
Copy-Item -LiteralPath "$sourceRoot\docs\superpowers\plans\2026-09-01-pronunciation-learning-ipa-migration.md" -Destination "$worktreeRoot\docs\superpowers\plans\2026-09-01-pronunciation-learning-ipa-migration.md"
```

Do not copy `artifacts/physical-e2e/`.

- [ ] **Step 5: Verify copied content matches approved source**

Run:

```powershell
$sourceRoot = 'D:\Flutter_Projects\nexlingo'
$worktreeRoot = (Get-Location).Path
$specSource = Get-FileHash -Algorithm SHA256 "$sourceRoot\docs\superpowers\specs\2026-09-01-pronunciation-learning-ipa-migration-design.md"
$specTarget = Get-FileHash -Algorithm SHA256 "$worktreeRoot\docs\superpowers\specs\2026-09-01-pronunciation-learning-ipa-migration-design.md"
$planSource = Get-FileHash -Algorithm SHA256 "$sourceRoot\docs\superpowers\plans\2026-09-01-pronunciation-learning-ipa-migration.md"
$planTarget = Get-FileHash -Algorithm SHA256 "$worktreeRoot\docs\superpowers\plans\2026-09-01-pronunciation-learning-ipa-migration.md"
if ($specSource.Hash -ne $specTarget.Hash) { throw 'Copied spec does not match approved source.' }
if ($planSource.Hash -ne $planTarget.Hash) { throw 'Copied plan does not match approved source.' }
```

- [ ] **Step 6: Commit only the planning artifacts**

From the isolated implementation worktree selected by
`superpowers:using-git-worktrees`, run:

```bash
git status --short
git add docs/superpowers/specs/2026-09-01-pronunciation-learning-ipa-migration-design.md docs/superpowers/plans/2026-09-01-pronunciation-learning-ipa-migration.md
git diff --cached --name-only
git commit -m "docs: add pronunciation IPA migration design and plan"
```

Expected cached files:

```text
docs/superpowers/plans/2026-09-01-pronunciation-learning-ipa-migration.md
docs/superpowers/specs/2026-09-01-pronunciation-learning-ipa-migration-design.md
```

- [ ] **Step 7: Initialize SDD workspace and ledger**

Execution uses `superpowers:subagent-driven-development`. After entering the
isolated worktree and after the planning-artifact commit, initialize this
plan's SDD workspace:

```bash
scripts/sdd-workspace docs/superpowers/plans/2026-09-01-pronunciation-learning-ipa-migration.md
```

Create or check the plan-owned `progress.md`. Its first line must be:

```markdown
# SDD ledger — plan: docs/superpowers/plans/2026-09-01-pronunciation-learning-ipa-migration.md
```

Then:

- read the complete approved spec;
- read the complete approved plan;
- create execution todos from Task 0 through Task 20;
- perform the required pre-flight plan conflict scan;
- write the producer/consumer/shared-file table into the ledger;
- record any execution rulings in the ledger before Task 1.

After execution starts, the ledger and git history are the recovery source of
truth. Do not rely only on conversation context to remember completed tasks.

- [ ] **Step 8: Run clean execution baseline before Task 1**

Run:

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test
git status --short
```

Expected:

- dependency setup succeeds;
- analyzer is clean;
- baseline tests pass;
- working tree is clean after the planning-artifact commit and SDD workspace
  setup.

If this baseline fails before implementation, do not attribute the failure to
the IPA migration. Record the exact pre-existing failure. Use the Superpowers
workflow to investigate or obtain an execution ruling before changing unrelated
code. Do not silently fix unrelated baseline defects inside Task 1.

- [ ] **Step 9: Confirm setup did not copy artifacts**

Run:

```powershell
git status --short
if (Test-Path -LiteralPath 'artifacts/physical-e2e') { throw 'physical E2E artifacts were copied during setup.' }
```

Expected: clean working tree after the planning-artifact commit and no
`artifacts/physical-e2e/` directory in the implementation worktree.

## Task 1: IPA Domain Contract Foundation

**Why this task exists**

Create the backend-safe domain language that every data, state, and UI task can
share without leaking DTOs or old pronunciation entities into the new IPA flow.

**Files**

- Create: `lib/features/pronunciation/domain/entities/backend_localized_text.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_audio_source.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_enums.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_example_word.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_phoneme.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_practice_history_item.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_practice_result.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_bookmark.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_mastery.dart`
- Create: `lib/features/pronunciation/domain/entities/ipa_minimal_pair.dart`
- Create: `lib/features/pronunciation/domain/entities/pronunciation_rule.dart`
- Create: `lib/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart`
- Test: `test/features/pronunciation/domain/entities/backend_localized_text_test.dart`
- Test: `test/features/pronunciation/domain/entities/ipa_enums_test.dart`

**Interfaces**

- Consumes: `Result<T>`, `AppFailure`, `RecordedAudio`.
- Produces:

```dart
final class BackendLocalizedText {
  const BackendLocalizedText({this.en, this.vi});
  final String? en;
  final String? vi;
  String? resolve(String languageCode);
}

final class UnknownEnumValue<T> {
  const UnknownEnumValue(this.rawValue);
  final String rawValue;
}

sealed class IpaPhonemeTypeValue {
  const IpaPhonemeTypeValue();
  factory IpaPhonemeTypeValue.fromRaw(String? rawValue);
  String? get backendValue;
  String? get rawValue;
}

sealed class PronunciationRuleCategoryValue {
  const PronunciationRuleCategoryValue();
  factory PronunciationRuleCategoryValue.fromRaw(String? rawValue);
  String? get backendValue;
  String? get rawValue;
}

sealed class IpaMasteryStatusValue {
  const IpaMasteryStatusValue();
  factory IpaMasteryStatusValue.fromRaw(String? rawValue);
  String? get backendValue;
  String? get rawValue;
}

sealed class IpaCefrLevelValue {
  const IpaCefrLevelValue();
  factory IpaCefrLevelValue.fromRaw(String? rawValue);
  String? get backendValue;
  String? get rawValue;
}

final class IpaPhoneme {
  const IpaPhoneme({
    required this.id,
    required this.symbol,
    required this.type,
    required this.name,
    this.isCommonVietnameseError,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.cefrIntroLevel,
  });
  final int id;
  final String symbol;
  final IpaPhonemeTypeValue type;
  final BackendLocalizedText name;
  final bool? isCommonVietnameseError;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final IpaCefrLevelValue? cefrIntroLevel;
}

final class IpaExampleWord {
  const IpaExampleWord({
    required this.id,
    this.word,
    this.ipaTranscription,
    this.audioUrl,
    this.ttsUrl,
  });
  final int id;
  final String? word;
  final String? ipaTranscription;
  final String? audioUrl;
  final String? ttsUrl;
}

final class IpaPhonemeDetail {
  const IpaPhonemeDetail({
    required this.phoneme,
    required this.examples,
    this.videoMouthUrl,
    this.pronunciationTip,
  });
  final IpaPhoneme phoneme;
  final List<IpaExampleWord> examples;
  final String? videoMouthUrl;
  final BackendLocalizedText? pronunciationTip;
}

final class IpaPracticeHistoryItem {
  const IpaPracticeHistoryItem({
    required this.id,
    this.word,
    this.ipaTranscription,
    this.overallScore,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    this.scoreColor,
    this.practicedAt,
  });
  final int id;
  final String? word;
  final String? ipaTranscription;
  final num? overallScore;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final String? scoreColor;
  final DateTime? practicedAt;
}

final class IpaBookmarkState {
  const IpaBookmarkState({required this.phonemeId, required this.isBookmarked});
  final int phonemeId;
  final bool isBookmarked;
}

final class IpaBookmark {
  const IpaBookmark({
    required this.phonemeId,
    required this.symbol,
    this.type,
    this.name,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.isCommonVietnameseError,
    this.cefrIntroLevel,
    this.pronunciationTip,
    this.bookmarkedAt,
  });
  final int phonemeId;
  final String symbol;
  final IpaPhonemeTypeValue? type;
  final BackendLocalizedText? name;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final bool? isCommonVietnameseError;
  final IpaCefrLevelValue? cefrIntroLevel;
  final BackendLocalizedText? pronunciationTip;
  final DateTime? bookmarkedAt;
}

final class IpaPracticeResult {
  const IpaPracticeResult({
    this.overallScore,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    required this.phonemeScores,
  });
  final num? overallScore;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final List<IpaPhonemeScore> phonemeScores;
}

final class IpaPhonemeScore {
  const IpaPhonemeScore({
    required this.phoneme,
    this.accuracyScore,
    this.color,
  });
  final String phoneme;
  final num? accuracyScore;
  final String? color;
}

final class IpaMasterySummary {
  const IpaMasterySummary({
    this.totalPhonemes,
    this.masteredCount,
    this.learningCount,
    this.needsPracticeCount,
    this.unlearnedCount,
    this.overallMasteryPercent,
    required this.phonemes,
  });
  final int? totalPhonemes;
  final int? masteredCount;
  final int? learningCount;
  final int? needsPracticeCount;
  final int? unlearnedCount;
  final num? overallMasteryPercent;
  final List<IpaPhonemeMastery> phonemes;
}

final class IpaPhonemeMastery {
  const IpaPhonemeMastery({
    required this.id,
    required this.symbol,
    required this.status,
    this.name,
    this.type,
    this.averageScore,
    this.maxScore,
    this.practiceCount,
    this.isCommonVietnameseError,
  });
  final int id;
  final String symbol;
  final IpaMasteryStatusValue status;
  final BackendLocalizedText? name;
  final IpaPhonemeTypeValue? type;
  final num? averageScore;
  final num? maxScore;
  final int? practiceCount;
  final bool? isCommonVietnameseError;
}

final class IpaMinimalPair {
  const IpaMinimalPair({
    required this.id,
    this.title,
    this.description,
    this.phoneme1Id,
    this.phoneme1Symbol,
    this.word1,
    this.ipa1,
    this.audio1Url,
    this.phoneme2Id,
    this.phoneme2Symbol,
    this.word2,
    this.ipa2,
    this.audio2Url,
  });
  final int id;
  final String? title;
  final String? description;
  final int? phoneme1Id;
  final String? phoneme1Symbol;
  final String? word1;
  final String? ipa1;
  final String? audio1Url;
  final int? phoneme2Id;
  final String? phoneme2Symbol;
  final String? word2;
  final String? ipa2;
  final String? audio2Url;
}

final class PronunciationRule {
  const PronunciationRule({
    required this.id,
    required this.category,
    required this.title,
    this.summary,
    this.orderIndex,
  });
  final int id;
  final PronunciationRuleCategoryValue category;
  final BackendLocalizedText title;
  final BackendLocalizedText? summary;
  final int? orderIndex;
}

final class PronunciationRuleDetail {
  const PronunciationRuleDetail({
    required this.id,
    required this.category,
    required this.title,
    this.summary,
    this.contentMarkdown,
    this.examples = const <PronunciationRuleExample>[],
    this.orderIndex,
  });
  final int id;
  final PronunciationRuleCategoryValue category;
  final BackendLocalizedText title;
  final BackendLocalizedText? summary;
  final String? contentMarkdown;
  final List<PronunciationRuleExample> examples;
  final int? orderIndex;
}

final class PronunciationRuleExample {
  const PronunciationRuleExample({
    this.word,
    this.ipa,
    this.meaning,
    this.audioUrl,
  });
  final String? word;
  final String? ipa;
  final String? meaning;
  final String? audioUrl;
}

final class IpaPracticeTarget {
  const IpaPracticeTarget({
    required this.phonemeId,
    required this.exampleWord,
  });
}

final class PlayableAudioSource {
  const PlayableAudioSource.url(this.location)
      : isTemporaryFile = false,
        isUnavailable = false;
  const PlayableAudioSource.file(this.location, {required this.isTemporaryFile})
      : isUnavailable = false;
  const PlayableAudioSource.unavailable()
      : location = '',
        isTemporaryFile = false,
        isUnavailable = true;
  final String location;
  final bool isTemporaryFile;
  final bool isUnavailable;
}

enum PronunciationAudioVoice { male, female }
enum PronunciationAudioTargetType { phoneme, exampleWord, ttsWord }

final class PronunciationAudioRequest {
  const PronunciationAudioRequest({
    required this.targetType,
    required this.text,
    this.directUrl,
    this.ttsUrl,
    this.voice = PronunciationAudioVoice.male,
  });
  final PronunciationAudioTargetType targetType;
  final String? text;
  final String? directUrl;
  final String? ttsUrl;
  final PronunciationAudioVoice voice;
}

abstract interface class PronunciationLearningRepository {
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  });
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id);
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId);
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(int phonemeId);
  Future<Result<List<IpaBookmark>>> getBookmarks();
  Future<Result<IpaMasterySummary>> getMastery();
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs();
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  });
  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  });
  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id);
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  );
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source);
  void invalidateAfterPracticeSuccess({required int phonemeId});
  void invalidateAfterBookmarkSuccess({required int phonemeId});
}
```

- [ ] **Step 1: Add compile-ready inert domain signatures**

Add the files listed above with final classes, immutable fields, constructors,
and repository signatures. Inert enum factories may return unknown values for
all inputs at this point so behavioral tests compile and fail for behavior, not
missing symbols.

- [ ] **Step 2: Write failing backend-localization tests**

In `backend_localized_text_test.dart`, add tests:

```dart
test('resolves Vietnamese content for vi locale', () {
  const text = BackendLocalizedText(vi: 'Nguyen am');

  expect(text.resolve('vi'), 'Nguyen am');
});

test('falls back to verified Vietnamese content when English is absent', () {
  const text = BackendLocalizedText(vi: 'Nguyen am');

  expect(text.resolve('en'), 'Nguyen am');
});

test('returns null when no verified backend content exists', () {
  const text = BackendLocalizedText();

  expect(text.resolve('vi'), isNull);
});
```

- [ ] **Step 3: Write failing unknown-enum preservation tests**

In `ipa_enums_test.dart`, add tests for raw values:

```dart
test('preserves unknown phoneme type raw value', () {
  final value = IpaPhonemeTypeValue.fromRaw('FUTURE_TYPE');

  expect(value.rawValue, 'FUTURE_TYPE');
  expect(value.backendValue, isNull);
});

test('maps known phoneme type to backend value', () {
  final value = IpaPhonemeTypeValue.fromRaw('VOWEL_MONO');

  expect(value.backendValue, 'VOWEL_MONO');
  expect(value.rawValue, 'VOWEL_MONO');
});

test('preserves unknown mastery status raw value', () {
  final value = IpaMasteryStatusValue.fromRaw('FUTURE_STATUS');

  expect(value.rawValue, 'FUTURE_STATUS');
  expect(value.backendValue, isNull);
});
```

- [ ] **Step 4: Run RED**

Run:

```bash
fvm flutter test test/features/pronunciation/domain/entities/backend_localized_text_test.dart test/features/pronunciation/domain/entities/ipa_enums_test.dart
```

Expected RED: tests compile and fail because inert factories return unknown for
known values or localized text resolution does not fallback correctly.

- [ ] **Step 5: Implement minimal domain behavior**

Implement `BackendLocalizedText.resolve` and enum factories for known backend
values:

- phoneme types: `VOWEL_MONO`, `VOWEL_DIPH`, `CONSONANT`, `SPECIAL`;
- rule categories: `WORD_STRESS`, `LINKING_SOUNDS`, `ENDING_SOUNDS`,
  `CONSONANT_CLUSTERS`, `INTONATION`;
- mastery statuses: preserve known backend values without client semantics;
- CEFR intro levels: preserve known raw values without calculating level
  movement.
- `IpaExampleWord.word` remains nullable because display word text is not a
  practice execution-critical field.
- `IpaPhoneme.isCommonVietnameseError` remains nullable; `true` shows the
  common Vietnamese error marker, `false` means verified not common error, and
  `null` renders no marker without inventing a backend claim.

- [ ] **Step 6: Run GREEN**

Run:

```bash
fvm flutter test test/features/pronunciation/domain/entities/backend_localized_text_test.dart test/features/pronunciation/domain/entities/ipa_enums_test.dart
```

Expected GREEN: both test files pass.

- [ ] **Step 7: Task self-review**

Check:

```bash
rg -n "assessment|attempt|dialogue|exercise_id|target_text" lib/features/pronunciation/domain/entities/backend_localized_text.dart lib/features/pronunciation/domain/entities/ipa_audio_source.dart lib/features/pronunciation/domain/entities/ipa_enums.dart lib/features/pronunciation/domain/entities/ipa_example_word.dart lib/features/pronunciation/domain/entities/ipa_phoneme.dart lib/features/pronunciation/domain/entities/ipa_practice_history_item.dart lib/features/pronunciation/domain/entities/ipa_practice_result.dart lib/features/pronunciation/domain/entities/ipa_bookmark.dart lib/features/pronunciation/domain/entities/ipa_mastery.dart lib/features/pronunciation/domain/entities/ipa_minimal_pair.dart lib/features/pronunciation/domain/entities/pronunciation_rule.dart lib/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart
```

Expected: no old runtime concepts except `RecordedAudio` and audio-related
imports.

- [ ] **Step 8: Commit**

```bash
git add lib/features/pronunciation/domain/entities/backend_localized_text.dart lib/features/pronunciation/domain/entities/ipa_audio_source.dart lib/features/pronunciation/domain/entities/ipa_enums.dart lib/features/pronunciation/domain/entities/ipa_example_word.dart lib/features/pronunciation/domain/entities/ipa_phoneme.dart lib/features/pronunciation/domain/entities/ipa_practice_history_item.dart lib/features/pronunciation/domain/entities/ipa_practice_result.dart lib/features/pronunciation/domain/entities/ipa_bookmark.dart lib/features/pronunciation/domain/entities/ipa_mastery.dart lib/features/pronunciation/domain/entities/ipa_minimal_pair.dart lib/features/pronunciation/domain/entities/pronunciation_rule.dart lib/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart test/features/pronunciation/domain/entities/backend_localized_text_test.dart test/features/pronunciation/domain/entities/ipa_enums_test.dart
git commit -m "feat: add IPA pronunciation domain contract"
```

## Task 2: IPA Retrofit API, DTOs, And Remote Data Source

**Why this task exists**

Wire the verified OpenAPI contract into data DTOs and a remote source without
exposing DTOs to presentation or old pronunciation endpoints to the new flow.

**Files**

- Create: `lib/features/pronunciation/data/api/pronunciation_learning_api.dart`
- Create: `lib/features/pronunciation/data/api/pronunciation_learning_api.g.dart`
- Create: `lib/features/pronunciation/data/dto/pronunciation_learning_dtos.dart`
- Create: `lib/features/pronunciation/data/dto/pronunciation_learning_dtos.g.dart`
- Create: `lib/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart`
- Modify: `lib/app/di/modules/network_module.dart`
- Modify: `lib/app/di/injection.config.dart`
- Test: `test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart`
- Test: `test/features/pronunciation/data/dto/pronunciation_learning_dto_test.dart`

**Interfaces**

- Consumes: domain entities from Task 1, `Dio`, existing `BackendDioQualifiers.authenticatedBackendDio`, `FakeDioAdapter`.
- Produces:

```dart
@RestApi()
abstract class PronunciationLearningApi {
  factory PronunciationLearningApi(Dio dio) = _PronunciationLearningApi;

  @GET('/api/v1/ipa/phonemes')
  Future<IpaPhonemeListEnvelopeDto> getPhonemes({
    @Query('type') String? type,
    @Query('isCommonError') bool? isCommonError,
  });

  @GET('/api/v1/ipa/phonemes/{id}')
  Future<IpaPhonemeDetailEnvelopeDto> getPhonemeDetail(@Path('id') int id);

  @POST('/api/v1/ipa/phonemes/{id}/bookmark')
  Future<BooleanMapEnvelopeDto> toggleBookmark(@Path('id') int id);

  @GET('/api/v1/ipa/phonemes/{id}/history')
  Future<IpaPracticeHistoryEnvelopeDto> getPhonemeHistory(@Path('id') int id);

  @GET('/api/v1/ipa/phonemes/bookmarks')
  Future<IpaBookmarksEnvelopeDto> getBookmarks();

  @GET('/api/v1/ipa/phonemes/mastery')
  Future<IpaMasteryEnvelopeDto> getMastery();

  @GET('/api/v1/ipa/phonemes/minimal-pairs')
  Future<IpaMinimalPairsEnvelopeDto> getMinimalPairs();

  @POST('/api/v1/ipa/phonemes/practice')
  @MultiPart()
  Future<IpaPracticeResultEnvelopeDto> submitPractice({
    @Query('exampleWordId') required int exampleWordId,
    @Part(name: 'audio') required MultipartFile audio,
  });

  @GET('/api/v1/ipa/phonemes/rules')
  Future<PronunciationRulesEnvelopeDto> getRules({
    @Query('category') String? category,
  });

  @GET('/api/v1/ipa/phonemes/rules/{id}')
  Future<PronunciationRuleDetailEnvelopeDto> getRuleDetail(@Path('id') int id);

  @GET('/api/v1/ipa/phonemes/tts/stream')
  @DioResponseType(ResponseType.bytes)
  Future<HttpResponse<List<int>>> getTtsStream({
    @Query('text') required String text,
    @Query('type') String type = 'WORD',
    @Query('voice') String voice = 'MALE',
  });
}

abstract interface class PronunciationLearningRemoteDataSource {
  Future<IpaPhonemeListEnvelopeDto> getPhonemes({
    String? type,
    bool? isCommonError,
  });
  Future<IpaPhonemeDetailEnvelopeDto> getPhonemeDetail(int id);
  Future<BooleanMapEnvelopeDto> toggleBookmark(int id);
  Future<IpaPracticeHistoryEnvelopeDto> getPhonemeHistory(int id);
  Future<IpaBookmarksEnvelopeDto> getBookmarks();
  Future<IpaMasteryEnvelopeDto> getMastery();
  Future<IpaMinimalPairsEnvelopeDto> getMinimalPairs();
  Future<IpaPracticeResultEnvelopeDto> submitPractice({
    required int exampleWordId,
    required MultipartFile audio,
  });
  Future<PronunciationRulesEnvelopeDto> getRules({String? category});
  Future<PronunciationRuleDetailEnvelopeDto> getRuleDetail(int id);
  Future<List<int>> getTtsStream({
    required String text,
    String type,
    String voice,
  });
}
```

- [ ] **Step 1: Revalidate OpenAPI before changing files**

Run:

```powershell
$json = Invoke-RestMethod -Uri 'https://english-app-backend-production.onrender.com/v3/api-docs' -TimeoutSec 30
$json.paths.PSObject.Properties.Name | Where-Object { $_ -like '/api/v1/ipa/phonemes*' } | Sort-Object
```

Expected: endpoint list matches the Plan-Time OpenAPI Revalidation section. If
any endpoint, required query, multipart part, or response schema materially
differs, stop the task and report backend drift.

- [ ] **Step 2: Add compile-ready DTO/API signatures**

Create the DTO/API/remote-source files with inert `@JsonSerializable`
DTO classes and the exact Retrofit annotations above. Do not add old
`/api/v1/pronunciation/*` declarations to the new API.

- [ ] **Step 3: Generate compile-ready Retrofit/JSON code**

Run:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

Generated-code absence must not be used as the RED state.

- [ ] **Step 4: Write failing remote-source behavior test**

In `pronunciation_learning_api_contract_test.dart`, add a fake API and verify
the inert remote source does not yet delegate correctly:

```dart
class MockPronunciationLearningApi extends Mock
    implements PronunciationLearningApi {}

test('remote source delegates phoneme filters to the IPA API', () async {
  final api = MockPronunciationLearningApi();
  when(
    () => api.getPhonemes(
      type: any(named: 'type'),
      isCommonError: any(named: 'isCommonError'),
    ),
  ).thenAnswer(
    (_) async => const IpaPhonemeListEnvelopeDto(
      success: true,
      message: 'OK',
      data: <IpaPhonemeResponseDto>[],
    ),
  );
  final source = ApiPronunciationLearningRemoteDataSource(api);

  await source.getPhonemes(type: 'VOWEL_MONO', isCommonError: true);

  verify(
    () => api.getPhonemes(type: 'VOWEL_MONO', isCommonError: true),
  ).called(1);
});
```

- [ ] **Step 5: Write API contract verification tests**

In `pronunciation_learning_api_contract_test.dart`, use `FakeDioAdapter` and
assert request paths:

```dart
test('lists phonemes through the IPA endpoint with filters', () async {
  final adapter = FakeDioAdapter(responseData: (_) {
    return {'success': true, 'message': 'OK', 'data': <Object?>[]};
  });
  final dio = Dio()..httpClientAdapter = adapter;
  final api = PronunciationLearningApi(dio);

  await api.getPhonemes(type: 'VOWEL_MONO', isCommonError: true);

  expect(adapter.requests.single.path, '/api/v1/ipa/phonemes');
  expect(adapter.requests.single.queryParameters['type'], 'VOWEL_MONO');
  expect(adapter.requests.single.queryParameters['isCommonError'], true);
});

test('submits practice with exampleWordId query and audio part only', () async {
  final adapter = FakeDioAdapter(responseData: (_) {
    return {
      'success': true,
      'message': 'OK',
      'data': {'overallScore': 91, 'phonemes': <Object?>[]},
    };
  });
  final dio = Dio()..httpClientAdapter = adapter;
  final api = PronunciationLearningApi(dio);
  final audio = MultipartFile.fromBytes(
    <int>[1, 2, 3],
    filename: 'sample.wav',
    contentType: DioMediaType('audio', 'wav'),
  );

  await api.submitPractice(exampleWordId: 42, audio: audio);

  final request = adapter.requests.single;
  expect(request.path, '/api/v1/ipa/phonemes/practice');
  expect(request.queryParameters, containsPair('exampleWordId', 42));
  final formData = request.data as FormData;
  expect(formData.files.map((entry) => entry.key), contains('audio'));
  expect(formData.fields.map((entry) => entry.key), isNot(contains('target_text')));
  expect(formData.fields.map((entry) => entry.key), isNot(contains('exercise_id')));
  expect(formData.fields.map((entry) => entry.key), isNot(contains('dialogueId')));
  expect(formData.fields.map((entry) => entry.key), isNot(contains('turnId')));
  expect(formData.fields.map((entry) => entry.key), isNot(contains('attemptId')));
});
```

- [ ] **Step 6: Write DTO nullability verification tests**

In `pronunciation_learning_dto_test.dart`, add tests:

```dart
test('phoneme DTO accepts optional OpenAPI fields without throwing', () {
  final dto = IpaPhonemeResponseDto.fromJson(<String, Object?>{
    'id': 7,
    'symbol': '/ae/',
  });

  expect(dto.id, 7);
  expect(dto.symbol, '/ae/');
  expect(dto.nameVi, isNull);
});

test('practice result DTO accepts missing optional score metrics', () {
  final dto = PronunciationResultResponseDto.fromJson(<String, Object?>{
    'phonemes': <Object?>[],
  });

  expect(dto.overallScore, isNull);
  expect(dto.phonemes, isEmpty);
});
```

- [ ] **Step 7: Run behavioral RED**

Run:

```bash
fvm flutter test test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart --name "remote source delegates phoneme filters to the IPA API"
```

Expected RED: test compiles and fails because
`ApiPronunciationLearningRemoteDataSource.getPhonemes` is inert and does not
delegate to the API. API annotation tests may already pass after generation;
do not intentionally make annotations wrong just to force RED.

- [ ] **Step 8: Implement data contract**

Implement DTO JSON fields exactly from OpenAPI:

- `IpaPhonemeResponseDto`: `id`, `symbol`, `phonemeType`, `nameVi`, `audioMaleUrl`, `audioFemaleUrl`, `isCommonVnError`, `cefrIntroLevel`.
- `IpaPhonemeDetailResponseDto`: same plus `videoMouthUrl`, `pronunciationTipVi`, `exampleWords`.
- `IpaExampleWordResponseDto`: `id`, `word`, `ipaTranscription`, `audioUrl`, `ttsUrl`.
- `IpaPracticeHistoryResponseDto`: `id`, `word`, `ipaTranscription`, `overallScore`, `fluencyScore`, `completenessScore`, `stressCorrect`, `scoreColor`, `practicedAt`.
- `IpaPhonemeBookmarkResponseDto`: `phonemeId`, `symbol`, `phonemeType`, `nameVi`, `audioMaleUrl`, `audioFemaleUrl`, `isCommonVnError`, `cefrIntroLevel`, `pronunciationTipVi`, `bookmarkedAt`.
- `IpaMasterySummaryResponseDto`: `totalPhonemes`, `masteredCount`, `learningCount`, `needsPracticeCount`, `unlearnedCount`, `overallMasteryPercent`, `phonemes`.
- `IpaPhonemeMasteryDto`: `id`, `symbol`, `phonemeType`, `nameVi`, `masteryStatus`, `averageScore`, `maxScore`, `practiceCount`, `isCommonVnError`.
- `IpaMinimalPairResponseDto`: `id`, `title`, `description`, `phoneme1Id`, `phoneme1Symbol`, `word1`, `ipa1`, `audio1Url`, `phoneme2Id`, `phoneme2Symbol`, `word2`, `ipa2`, `audio2Url`.
- `PronunciationResultResponseDto`: `overallScore`, `fluencyScore`, `completenessScore`, `stressCorrect`, `phonemes`.
- `PhonemeScoreDto`: `phoneme`, `accuracyScore`, `color`.
- `PronunciationRuleResponseDto`: `id`, `category`, `titleVi`, `summaryVi`, `orderIndex`.
- `PronunciationRuleDetailResponseDto`: `id`, `category`, `titleVi`, `summaryVi`, `contentMarkdown`, `examples`, `orderIndex`.
- `PronunciationRuleExampleDto`: `word`, `ipa`, `meaning`, `audioUrl`.
- `BooleanMapEnvelopeDto`: `success`, `message`, `data`, `timestamp`.

Implement `ApiPronunciationLearningRemoteDataSource` as a pass-through wrapper
around `PronunciationLearningApi`.

Register API and data source in `NetworkModule`:

```dart
@lazySingleton
PronunciationLearningApi pronunciationLearningApi(
  @Named(BackendDioQualifiers.authenticatedBackendDio) Dio dio,
) {
  return PronunciationLearningApi(dio);
}

@lazySingleton
PronunciationLearningRemoteDataSource pronunciationLearningRemoteDataSource(
  PronunciationLearningApi api,
) {
  return ApiPronunciationLearningRemoteDataSource(api);
}
```

- [ ] **Step 9: Regenerate code**

Run:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 10: Run GREEN**

Run:

```bash
fvm flutter test test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/dto/pronunciation_learning_dto_test.dart
```

Expected GREEN: new API path/query/multipart and DTO nullability tests pass.

- [ ] **Step 11: Task self-review**

Run:

```bash
rg -n "/api/v1/pronunciation" lib/features/pronunciation/data/api/pronunciation_learning_api.dart lib/features/pronunciation/data/api/pronunciation_learning_api.g.dart lib/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart lib/features/pronunciation/data/dto/pronunciation_learning_dtos.dart
rg -n "authenticatedBackendDio|PronunciationLearningApi|PronunciationLearningRemoteDataSource" lib/app/di/modules/network_module.dart lib/app/di/injection.config.dart
```

Expected: first command prints no matches; second command prints the new
authenticated-Dio registration.

- [ ] **Step 12: Commit**

```bash
git add lib/features/pronunciation/data/api/pronunciation_learning_api.dart lib/features/pronunciation/data/api/pronunciation_learning_api.g.dart lib/features/pronunciation/data/dto/pronunciation_learning_dtos.dart lib/features/pronunciation/data/dto/pronunciation_learning_dtos.g.dart lib/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart lib/app/di/modules/network_module.dart lib/app/di/injection.config.dart test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/dto/pronunciation_learning_dto_test.dart
git commit -m "feat: add IPA pronunciation data contract"
```

## Task 3: Repository Implementation, Failure Mapping, And Cache Invalidation

**Why this task exists**

Provide the single IPA repository implementation, defensive DTO-to-domain
mapping, AppFailure boundaries, bookmark response safety, and non-persistent
cache invalidation before presentation consumes real data.

**Files**

- Create: `lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart`
- Modify: `lib/app/di/modules/network_module.dart`
- Modify: `lib/app/di/injection.config.dart`
- Test: `test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository`, `PronunciationLearningRemoteDataSource`, DTOs from Task 2.
- Produces: `PronunciationLearningRepositoryImpl implements PronunciationLearningRepository`.

```dart
@LazySingleton(as: PronunciationLearningRepository)
final class PronunciationLearningRepositoryImpl
    implements PronunciationLearningRepository {
  PronunciationLearningRepositoryImpl({
    required PronunciationLearningRemoteDataSource remoteDataSource,
  });
}
```

- [ ] **Step 1: Add inert repository implementation**

Create `PronunciationLearningRepositoryImpl` with every method returning
`Result.failure(AppFailure(code: AppErrorCode.unknown, message: '...'))`.
Register it in DI. Do not implement mapping yet.

- [ ] **Step 2: Write failing mapper/repository tests**

In `pronunciation_learning_repository_impl_test.dart`, add tests:

```dart
test('maps valid phoneme list into domain entities without DTO leakage', () async {
  final remote = FakePronunciationLearningRemoteDataSource(
    phonemes: IpaPhonemeListEnvelopeDto(
      success: true,
      message: 'OK',
      data: <IpaPhonemeResponseDto>[
        IpaPhonemeResponseDto(
          id: 1,
          symbol: '/i:/',
          phonemeType: 'VOWEL_MONO',
          nameVi: 'Nguyen am don',
          isCommonVnError: true,
        ),
      ],
    ),
  );
  final repository = PronunciationLearningRepositoryImpl(
    remoteDataSource: remote,
  );

  final result = await repository.getPhonemes();

  final phonemes = result.dataOrNull;
  expect(phonemes, hasLength(1));
  expect(phonemes!.single.id, 1);
  expect(phonemes.single.symbol, '/i:/');
  expect(phonemes.single.name.resolve('en'), 'Nguyen am don');
});

test('missing execution-critical phoneme id becomes AppFailure', () async {
  final remote = FakePronunciationLearningRemoteDataSource(
    phonemes: IpaPhonemeListEnvelopeDto(
      success: true,
      message: 'OK',
      data: <IpaPhonemeResponseDto>[
        IpaPhonemeResponseDto(symbol: '/i:/'),
      ],
    ),
  );
  final repository = PronunciationLearningRepositoryImpl(
    remoteDataSource: remote,
  );

  final result = await repository.getPhonemes();

  expect(result.failureOrNull, isNotNull);
});

test('bookmark response with one boolean key is not accepted before evidence is locked', () async {
  final remote = FakePronunciationLearningRemoteDataSource(
    bookmark: const BooleanMapEnvelopeDto(
      success: true,
      message: 'OK',
      data: <String, bool>{'bookmarked': true},
    ),
  );
  final repository = PronunciationLearningRepositoryImpl(
    remoteDataSource: remote,
  );

  final result = await repository.toggleBookmark(1);

  expect(result.failureOrNull, isNotNull);
});

test('ambiguous bookmark boolean map fails without arbitrary boolean selection', () async {
  final remote = FakePronunciationLearningRemoteDataSource(
    bookmark: const BooleanMapEnvelopeDto(
      success: true,
      message: 'OK',
      data: <String, bool>{'bookmarked': true, 'saved': false},
    ),
  );
  final repository = PronunciationLearningRepositoryImpl(
    remoteDataSource: remote,
  );

  final result = await repository.toggleBookmark(1);

  expect(result.failureOrNull, isNotNull);
});
```

- [ ] **Step 3: Run RED**

Run:

```bash
fvm flutter test test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
```

Expected RED: tests compile and fail because repository returns inert failures
or does not yet map phonemes/fail bookmark responses consistently.

- [ ] **Step 4: Implement defensive repository mapping**

Implement all repository methods by:

- calling only `PronunciationLearningRemoteDataSource`;
- checking envelope success/data according to execution-critical fields;
- mapping Dio/network/repository exceptions into existing `AppFailure` style;
- preserving unknown enum raw values;
- using `BackendLocalizedText(vi: dto.nameVi)` for backend Vietnamese fields;
- treating missing optional educational/media/result fields as non-fatal;
- rejecting missing IDs/symbols/example word IDs that prevent safe navigation or execution.
- parsing `BooleanMapEnvelopeDto` without locking a semantic success key before
  Task 8 live evidence.
- returning a bookmark contract `AppFailure` for missing data, multiple boolean
  entries, and any single boolean key before Task 8 verifies that key or
  fallback shape.

Cache policy:

```dart
void invalidateAfterPracticeSuccess({required int phonemeId}) {
  _historyCache.remove(phonemeId);
  _masteryCache = null;
  _detailCache.remove(phonemeId);
}

void invalidateAfterBookmarkSuccess({required int phonemeId}) {
  _bookmarksCache = null;
  _detailCache.remove(phonemeId);
}
```

The exact private cache field names may differ, but cache scope must stay
narrow. Do not invalidate the IPA list unless later live evidence proves that
list DTOs expose bookmark projection state.

- [ ] **Step 5: Add failure status tests**

Extend repository tests for 400, 413, 415, 422, network exception, malformed
result envelope, and unknown `scoreColor` preservation:

```dart
test('practice 415 maps to recoverable upload failure', () async {
  final remote = FakePronunciationLearningRemoteDataSource(
    submitFailure: DioException(
      requestOptions: RequestOptions(path: '/api/v1/ipa/phonemes/practice'),
      response: Response<void>(
        requestOptions: RequestOptions(path: '/api/v1/ipa/phonemes/practice'),
        statusCode: 415,
      ),
    ),
  );
  final repository = PronunciationLearningRepositoryImpl(
    remoteDataSource: remote,
  );

  final result = await repository.submitPractice(
    exampleWordId: 42,
    audio: const RecordedAudio(
      filePath: 'test/fixtures/audio/sample.wav',
      duration: Duration(seconds: 2),
      format: AudioFormat(
        mimeType: 'audio/wav',
        sampleRate: 16000,
        channels: 1,
        bitDepth: 16,
      ),
    ),
  );

  expect(result.failureOrNull, isNotNull);
});
```

- [ ] **Step 6: Run GREEN**

Run:

```bash
fvm flutter test test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
```

Expected GREEN: repository mapping, failure, bookmark ambiguity, and narrow
cache invalidation tests pass.

- [ ] **Step 7: Run neighboring data tests**

Run:

```bash
fvm flutter test test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/dto/pronunciation_learning_dto_test.dart
```

- [ ] **Step 8: Task self-review**

Run:

```bash
rg -n "target_text|exercise_id|dialogueId|turnId|attemptId|/api/v1/pronunciation" lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart
```

Expected: no matches.

- [ ] **Step 9: Commit**

```bash
git add lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart lib/app/di/modules/network_module.dart lib/app/di/injection.config.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
git commit -m "feat: map IPA pronunciation repository"
```

## Task 4: Media And TTS Preparation Integration

**Why this task exists**

Keep media transport/temp-file work below presentation while preserving the
existing single playback infrastructure and Placement audio behavior.

**Files**

- Create: `lib/features/pronunciation/data/media/pronunciation_tts_temp_file_store.dart`
- Modify: `lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart`
- Test: `test/features/pronunciation/data/media/pronunciation_tts_temp_file_store_test.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_playback_cubit_test.dart`
- Regression Test: `test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart`
- Regression Test: `test/features/placement_test/presentation/placement_test_view_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.prepareAudioSource`, `AudioPlaybackRepository`, `PlayableAudioSource`.
- Produces:

```dart
final class PronunciationTtsTempFileStore {
  const PronunciationTtsTempFileStore();
  Future<Result<PlayableAudioSource>> writeMpegBytes({
    required String cacheKey,
    required List<int> bytes,
  });
  Future<Result<void>> delete(PlayableAudioSource source);
}

enum PronunciationPlaybackStatus { idle, loading, playing, failure }

final class PronunciationPlaybackState {
  const PronunciationPlaybackState({
    required this.status,
    this.activeKey,
    this.failure,
  });
}

final class PronunciationPlaybackCubit extends Cubit<PronunciationPlaybackState> {
  PronunciationPlaybackCubit({
    required PronunciationLearningRepository pronunciationRepository,
    required AudioPlaybackRepository playbackRepository,
  });

  Future<void> play(String key, PronunciationAudioRequest request);
  Future<void> stop();
}
```

- [ ] **Step 1: Add inert media/playback signatures**

Create compile-ready store and cubit. Inert `play` may emit loading then failure
without calling playback. The repository `prepareAudioSource` may still return
`PlayableAudioSource.unavailable()`.

- [ ] **Step 2: Capture media auth evidence when safe**

Before locking transport behavior, use a safe authenticated development session
or local integration harness to check whether one backend audio URL can be
played directly by `AudioPlaybackRepository.playFromUrl` or must be fetched
through authenticated transport and prepared as a temp file. Record only URL
shape, HTTP status, auth requirement, and request ID. Do not log tokens.

If safe live evidence cannot be obtained during this task, keep
`PronunciationLearningRepositoryImpl.prepareAudioSource` swappable: direct URL
handling and authenticated fetch/temp-file handling must both be covered by
unit tests, and Task 18 becomes the final confirmation.

- [ ] **Step 3: Write failing media store tests**

In `pronunciation_tts_temp_file_store_test.dart`:

```dart
test('writes TTS bytes to a temporary MPEG file source', () async {
  final store = PronunciationTtsTempFileStore();

  final result = await store.writeMpegBytes(
    cacheKey: 'word-cat-male',
    bytes: <int>[0x49, 0x44, 0x33],
  );

  final source = result.dataOrNull;
  expect(source, isNotNull);
  expect(source!.isTemporaryFile, isTrue);
  expect(source.location, endsWith('.mp3'));
  expect(File(source.location).existsSync(), isTrue);

  await store.delete(source);
});
```

- [ ] **Step 4: Write failing playback behavior tests**

In `pronunciation_playback_cubit_test.dart`:

```dart
test('plays real audio URL with null text and does not request TTS stream', () async {
  final pronunciationRepository = FakePronunciationLearningRepository();
  final playbackRepository = FakeAudioPlaybackRepository();
  final cubit = PronunciationPlaybackCubit(
    pronunciationRepository: pronunciationRepository,
    playbackRepository: playbackRepository,
  );

  await cubit.play(
    'sample-1',
    const PronunciationAudioRequest(
      targetType: PronunciationAudioTargetType.exampleWord,
      text: null,
      directUrl: 'https://cdn.example/cat.mp3',
    ),
  );

  expect(pronunciationRepository.preparedRequests, hasLength(1));
  expect(pronunciationRepository.ttsStreamFetchCount, 0);
  expect(playbackRepository.playedUrls, contains('https://cdn.example/cat.mp3'));
});

test('uses backend-provided TTS URL with null text before fetching TTS stream', () async {
  final pronunciationRepository = FakePronunciationLearningRepository();
  final playbackRepository = FakeAudioPlaybackRepository();
  final cubit = PronunciationPlaybackCubit(
    pronunciationRepository: pronunciationRepository,
    playbackRepository: playbackRepository,
  );

  await cubit.play(
    'tts-url-1',
    const PronunciationAudioRequest(
      targetType: PronunciationAudioTargetType.exampleWord,
      text: null,
      ttsUrl: 'https://backend.example/tts/cat.mp3',
    ),
  );

  expect(pronunciationRepository.ttsStreamFetchCount, 0);
  expect(playbackRepository.playedUrls, contains('https://backend.example/tts/cat.mp3'));
});

test('does not request TTS stream when audio URLs and text are unavailable', () async {
  for (final text in <String?>[null, '   ']) {
    final pronunciationRepository = FakePronunciationLearningRepository();
    final playbackRepository = FakeAudioPlaybackRepository();
    final cubit = PronunciationPlaybackCubit(
      pronunciationRepository: pronunciationRepository,
      playbackRepository: playbackRepository,
    );

    await cubit.play(
      'missing-audio-${text == null ? 'null' : 'blank'}',
      PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.exampleWord,
        text: text,
      ),
    );

    expect(pronunciationRepository.ttsStreamFetchCount, 0);
    expect(playbackRepository.playedUrls, isEmpty);
    expect(playbackRepository.playedFiles, isEmpty);
    expect(cubit.state.status, PronunciationPlaybackStatus.failure);
  }
});

test('starting sample B stops sample A through one playback owner', () async {
  final pronunciationRepository = FakePronunciationLearningRepository();
  final playbackRepository = FakeAudioPlaybackRepository();
  final cubit = PronunciationPlaybackCubit(
    pronunciationRepository: pronunciationRepository,
    playbackRepository: playbackRepository,
  );

  await cubit.play(
    'sample-a',
    const PronunciationAudioRequest(
      targetType: PronunciationAudioTargetType.ttsWord,
      text: 'cat',
    ),
  );
  await cubit.play(
    'sample-b',
    const PronunciationAudioRequest(
      targetType: PronunciationAudioTargetType.ttsWord,
      text: 'bat',
    ),
  );

  expect(playbackRepository.stopCount, 1);
  expect(cubit.state.activeKey, 'sample-b');
});

test('switching from temporary TTS source A releases A exactly once', () async {
  final pronunciationRepository = FakePronunciationLearningRepository(
    preparedSources: <PlayableAudioSource>[
      const PlayableAudioSource.file(
        'tmp/tts-a.mp3',
        isTemporaryFile: true,
      ),
      const PlayableAudioSource.url('https://cdn.example/b.mp3'),
    ],
  );
  final playbackRepository = FakeAudioPlaybackRepository();
  final cubit = PronunciationPlaybackCubit(
    pronunciationRepository: pronunciationRepository,
    playbackRepository: playbackRepository,
  );

  await cubit.play(
    'sample-a',
    const PronunciationAudioRequest(
      targetType: PronunciationAudioTargetType.ttsWord,
      text: 'cat',
    ),
  );
  await cubit.play(
    'sample-b',
    const PronunciationAudioRequest(
      targetType: PronunciationAudioTargetType.exampleWord,
      text: 'bat',
      directUrl: 'https://cdn.example/b.mp3',
    ),
  );

  expect(playbackRepository.stopCount, 1);
  expect(pronunciationRepository.releasedTemporarySources, <String>['tmp/tts-a.mp3']);
  expect(cubit.state.activeKey, 'sample-b');
});
```

- [ ] **Step 5: Run RED**

Run:

```bash
fvm flutter test test/features/pronunciation/data/media/pronunciation_tts_temp_file_store_test.dart test/features/pronunciation/presentation/bloc/pronunciation_playback_cubit_test.dart
```

Expected RED: tests compile and fail because temp file writing and playback
coordination are inert.

- [ ] **Step 6: Implement media preparation**

Implement:

- `PronunciationLearningRepositoryImpl.prepareAudioSource` tries usable
  `directUrl` first, using direct URL playback or authenticated protected-media
  temp-file preparation according to Task 4 runtime evidence. Real direct audio
  URL playback does not require display word text.
- If no usable real direct URL exists and verified backend-provided `ttsUrl` is
  usable, prepare that URL according to the same public/protected media policy.
  Backend-provided `ttsUrl` playback does not require display word text.
- If no usable real URL or `ttsUrl` exists and
  `text != null && text.trim().isNotEmpty`, call
  `remoteDataSource.getTtsStream(text: text.trim(), type: 'WORD', voice: 'MALE' or 'FEMALE')`,
  write bytes through `PronunciationTtsTempFileStore`, and return a temporary
  file source.
- If no direct URL, no usable `ttsUrl`, and no valid non-blank TTS target text
  exists, return `PlayableAudioSource.unavailable()` as successful unavailable
  state only if the action is optional; return failure when a required playback
  action cannot be prepared. Do not fabricate `text: ''`.
- `PronunciationPlaybackCubit.play` stops the current playback before starting
  another source, calls `AudioPlaybackRepository.playFromUrl` for URL sources,
  calls `AudioPlaybackRepository.playFromFile` for file sources, and emits
  failure for unavailable/failing sources.
- `PronunciationPlaybackCubit.play` tracks the currently prepared source
  privately; when switching from temporary source A to source B, it stops A and
  calls `releaseTemporaryAudio(A)` exactly once before B becomes active.
- `PronunciationPlaybackCubit.close` stops playback and releases the current
  temporary source through `releaseTemporaryAudio`.
- TTS cleanup never calls `AudioRecordingRepository.deleteRecording` and never
  deletes learner-recorded audio.

- [ ] **Step 7: Run GREEN**

Run:

```bash
fvm flutter test test/features/pronunciation/data/media/pronunciation_tts_temp_file_store_test.dart test/features/pronunciation/presentation/bloc/pronunciation_playback_cubit_test.dart
```

- [ ] **Step 8: Run audio regression tests**

Run:

```bash
fvm flutter test test/features/pronunciation/data/repositories/audio_playback_repository_impl_test.dart test/features/placement_test/presentation/placement_test_view_test.dart
```

Expected: existing playback and Placement view behavior remain green.

- [ ] **Step 9: Task self-review**

Run:

```bash
rg -n "Dio|MultipartFile|ResponseBody|Authorization|Headers" lib/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart
rg -n "AudioPlayer\\(" lib/features/pronunciation/presentation lib/features/pronunciation/data
```

Expected: presentation playback cubit has no Dio/raw transport imports; no
new per-card `AudioPlayer` construction exists.

- [ ] **Step 10: Commit**

```bash
git add lib/features/pronunciation/data/media/pronunciation_tts_temp_file_store.dart lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart lib/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart test/features/pronunciation/data/media/pronunciation_tts_temp_file_store_test.dart test/features/pronunciation/presentation/bloc/pronunciation_playback_cubit_test.dart
git commit -m "feat: prepare IPA pronunciation media playback"
```

## Task 5: Pronunciation Home And Stable Route Entry

**Why this task exists**

Make `/practice/pronunciation` a truthful IPA Pronunciation Home and remove the
first layer of production reachability to old sentence/dialogue/history flows.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_home_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/pronunciation_home_screen.dart`
- Create: `test/features/pronunciation/presentation/bloc/pronunciation_home_cubit_test.dart`
- Create: `test/features/pronunciation/presentation/widgets/pronunciation_home_screen_test.dart`
- Create: `test/features/pronunciation/presentation/widgets/pronunciation_learning_widget_test_app.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/features/home/presentation/home_page.dart`
- Modify: `lib/features/practice/presentation/practice_page.dart`
- Modify: `test/app/router/app_router_test.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getMastery`, `AppRoutes.pronunciationList`, GoRouter.
- Produces:

```dart
enum PronunciationHomeStatus { initial, loading, ready }

final class PronunciationHomeState {
  const PronunciationHomeState({
    required this.status,
    this.mastery,
    this.masteryFailure,
  });
}

final class PronunciationHomeCubit extends Cubit<PronunciationHomeState> {
  PronunciationHomeCubit({
    required PronunciationLearningRepository repository,
  });
  Future<void> load();
  Future<void> retryMastery();
}
```

New route constants:

```dart
static const String pronunciationIpaLibrary = '/practice/pronunciation/ipa';
static String pronunciationIpaDetail(int phonemeId) =>
    '/practice/pronunciation/ipa/$phonemeId';
static String pronunciationIpaHistory(int phonemeId) =>
    '/practice/pronunciation/ipa/$phonemeId/history';
static String pronunciationIpaPractice(int phonemeId, int exampleWordId) =>
    '/practice/pronunciation/ipa/$phonemeId/examples/$exampleWordId/practice';
static const String pronunciationRules = '/practice/pronunciation/rules';
static String pronunciationRuleDetail(int ruleId) =>
    '/practice/pronunciation/rules/$ruleId';
static const String pronunciationMinimalPairs =
    '/practice/pronunciation/minimal-pairs';
static const String pronunciationMastery = '/practice/pronunciation/mastery';
static const String pronunciationBookmarks = '/practice/pronunciation/bookmarks';
```

- [ ] **Step 1: Add inert Home state owner and screen**

Create cubit/screen with static shortcut cards only. Do not wire old screens.

- [ ] **Step 2: Write failing router test for stable entry**

In `test/app/router/app_router_test.dart`, replace the old pronunciation entry
assertion with:

```dart
testWidgets('/practice/pronunciation renders new Pronunciation Home', (tester) async {
  await pumpRouterApp(tester);

  router.go(AppRoutes.pronunciationList);
  await tester.pumpAndSettle();

  expect(find.byKey(const Key('pronunciationHomeScreen')), findsOneWidget);
  expect(find.byKey(const Key('pronunciationExerciseListScreen')), findsNothing);
});
```

This test intentionally uses route navigation to verify route mapping, not a
Home button interaction.

- [ ] **Step 3: Write failing Home/Practice CTA tests**

In `pronunciation_home_screen_test.dart`, add widget tests:

```dart
testWidgets('shows IPA shortcuts and does not expose Dialogue or global history', (tester) async {
  await pumpPronunciationLearningWidget(
    tester,
    child: const PronunciationHomeScreen(),
  );

  expect(find.byKey(const Key('pronunciationHomeIpaLibraryAction')), findsOneWidget);
  expect(find.byKey(const Key('pronunciationHomeRulesAction')), findsOneWidget);
  expect(find.byKey(const Key('pronunciationHomeMinimalPairsAction')), findsOneWidget);
  expect(find.byKey(const Key('pronunciationHomeMasteryAction')), findsOneWidget);
  expect(find.byKey(const Key('pronunciationHomeBookmarksAction')), findsOneWidget);
  expect(find.textContaining('Dialogue'), findsNothing);
  expect(find.textContaining('History'), findsNothing);
});
```

In `test/app/router/app_router_test.dart`, add tap-based assertions for Home
and Practice visible controls:

```dart
testWidgets('Home pronunciation CTA opens new Pronunciation Home', (tester) async {
  await pumpAuthenticatedRouterApp(tester);

  await tester.tap(find.byKey(const Key('homeSentencePronunciationCta')));
  await tester.pumpAndSettle();

  expect(router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.pronunciationList);
  expect(find.byKey(const Key('pronunciationHomeScreen')), findsOneWidget);
});
```

- [ ] **Step 4: Run RED**

Run:

```bash
fvm flutter test test/app/router/app_router_test.dart test/features/pronunciation/presentation/widgets/pronunciation_home_screen_test.dart
```

Expected RED: tests compile and fail because `/practice/pronunciation` still
renders old exercise list and Home/Practice still expose old Dialogue/history
actions.

- [ ] **Step 5: Implement route entry and Home screen**

Modify `app_router.dart`:

- remove old top-level `AppRoutes.pronunciationDialogues`,
  `pronunciationHistory`, `pronunciationAttemptDetail`, and string-exercise
  route from production usage;
- keep `AppRoutes.pronunciationList` as stable entry;
- make `AppRoutes.pronunciationList` build `PronunciationHomeScreen`;
- add child routes for the new IPA surfaces with temporary safe empty states
  if a later task has not implemented the screen yet;
- keep GoRouter/session redirects unchanged.

Modify Home/Practice:

- Home primary pronunciation CTA remains routed to `AppRoutes.pronunciationList`;
- remove or replace visible Dialogue/global History action cards;
- Practice page offers a single Pronunciation Learning action routed to
  `AppRoutes.pronunciationList`;
- use ARB keys for touched copy instead of hardcoded Vietnamese text.

Add ARB keys:

- `pronunciationHomeTitle`
- `pronunciationHomeSubtitle`
- `pronunciationHomeIpaLibraryTitle`
- `pronunciationHomeIpaLibraryDescription`
- `pronunciationHomeRulesTitle`
- `pronunciationHomeRulesDescription`
- `pronunciationHomeMinimalPairsTitle`
- `pronunciationHomeMinimalPairsDescription`
- `pronunciationHomeMasteryTitle`
- `pronunciationHomeMasteryDescription`
- `pronunciationHomeBookmarksTitle`
- `pronunciationHomeBookmarksDescription`
- `pronunciationDialogueBlockedProductNote`
- `practicePronunciationLearningTitle`
- `practicePronunciationLearningDescription`
- `practicePronunciationLearningAction`

- [ ] **Step 6: Generate localization**

Run:

```bash
fvm flutter gen-l10n
```

- [ ] **Step 7: Run GREEN**

Run:

```bash
fvm flutter test test/app/router/app_router_test.dart test/features/pronunciation/presentation/bloc/pronunciation_home_cubit_test.dart test/features/pronunciation/presentation/widgets/pronunciation_home_screen_test.dart
```

- [ ] **Step 8: Task self-review**

Run:

```bash
rg -n "pronunciationDialogues|pronunciationHistory|PronunciationExerciseListScreen|PronunciationDialogueListScreen|PronunciationHistoryScreen|/api/v1/pronunciation" lib/app/router/app_router.dart lib/features/home/presentation/home_page.dart lib/features/practice/presentation/practice_page.dart
```

Expected: no production route/CTA imports or calls to old screens/endpoints.

- [ ] **Step 9: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/pronunciation_home_cubit.dart lib/features/pronunciation/presentation/screens/pronunciation_home_screen.dart test/features/pronunciation/presentation/bloc/pronunciation_home_cubit_test.dart test/features/pronunciation/presentation/widgets/pronunciation_home_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_learning_widget_test_app.dart lib/app/router/app_router.dart lib/features/home/presentation/home_page.dart lib/features/practice/presentation/practice_page.dart test/app/router/app_router_test.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart
git commit -m "feat: route pronunciation entry to IPA home"
```

## Task 6: IPA Library

**Why this task exists**

Build the new IPA Library with backend-aware filters, safe unknown grouping,
and route navigation to detail.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/ipa_library_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/ipa_library_screen.dart`
- Create: `lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_library_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart`
- Test: `test/app/router/app_router_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getPhonemes`, `IpaPhoneme`, route constants from Task 5.
- Produces:

```dart
enum IpaLibraryStatus { initial, loading, ready, failure }

final class IpaLibraryState {
  const IpaLibraryState({
    required this.status,
    required this.selectedType,
    required this.commonErrorsOnly,
    required this.phonemes,
    this.failure,
  });
}

final class IpaLibraryCubit extends Cubit<IpaLibraryState> {
  IpaLibraryCubit({required PronunciationLearningRepository repository});
  Future<void> load();
  Future<void> selectType(IpaPhonemeTypeValue? type);
  Future<void> toggleCommonErrorsOnly();
  Future<void> retry();
}
```

- [ ] **Step 1: Add inert cubit/screen/card signatures**

Create compile-ready cubit, screen, and card. Inert screen may render loading
or empty state only.

- [ ] **Step 2: Write failing Cubit tests**

```dart
test('loads phonemes and groups unknown type without failing the screen', () async {
  final repository = FakePronunciationLearningRepository(
    phonemes: <IpaPhoneme>[
      IpaPhoneme(
        id: 1,
        symbol: '/i:/',
        type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
        name: const BackendLocalizedText(vi: 'Nguyen am don'),
        isCommonVietnameseError: false,
      ),
      IpaPhoneme(
        id: 2,
        symbol: '/future/',
        type: IpaPhonemeTypeValue.fromRaw('FUTURE_TYPE'),
        name: const BackendLocalizedText(vi: 'Am moi'),
        isCommonVietnameseError: false,
      ),
    ],
  );
  final cubit = IpaLibraryCubit(repository: repository);

  await cubit.load();

  expect(cubit.state.status, IpaLibraryStatus.ready);
  expect(cubit.state.phonemes, hasLength(2));
});

test('selecting a backend filter requests the matching type only', () async {
  final repository = FakePronunciationLearningRepository();
  final cubit = IpaLibraryCubit(repository: repository);

  await cubit.selectType(IpaPhonemeTypeValue.fromRaw('CONSONANT'));

  expect(repository.lastType?.backendValue, 'CONSONANT');
});
```

- [ ] **Step 3: Write failing widget/router tests**

Add tests verifying:

- `ipaLibraryScreen` renders loading, loaded, empty, and failure states;
- tapping a phoneme card routes to `AppRoutes.pronunciationIpaDetail(phonemeId)`;
- filter controls use localized labels;
- no old exercise cards are rendered.

- [ ] **Step 4: Run RED**

Run:

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_library_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart test/app/router/app_router_test.dart
```

Expected RED: tests compile and fail because library logic/screen are inert.

- [ ] **Step 5: Implement IPA Library**

Implement:

- `load` with loading -> ready/failure;
- type/common-error filters using repository parameters;
- safe unknown type grouping into localized Other/Future group when core entity
  is usable;
- `IpaPhonemeCard` using IPA symbol, localized backend name fallback, common
  error badge when true, optional CEFR raw label only if provided;
- `AppLoadingIndicator`, `AppEmptyState`, `AppErrorState`;
- responsive grid using existing `ResponsiveBuilder` and `ContentConstraints`;
- strict route to detail with backend numeric ID.

Add ARB keys:

- `ipaLibraryTitle`
- `ipaLibrarySubtitle`
- `ipaLibraryEmptyTitle`
- `ipaLibraryEmptyMessage`
- `ipaLibraryErrorTitle`
- `ipaLibraryFilterAll`
- `ipaLibraryFilterVowelMono`
- `ipaLibraryFilterVowelDiph`
- `ipaLibraryFilterConsonant`
- `ipaLibraryFilterSpecial`
- `ipaLibraryFilterCommonErrors`
- `ipaLibraryTypeOther`
- `ipaPhonemeCommonVietnameseError`
- `ipaPhonemeOpenDetailSemantics`

- [ ] **Step 6: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_library_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 7: Task self-review**

Run:

```bash
rg -n "Exercise|exerciseId|dialogue|attempt|/api/v1/pronunciation" lib/features/pronunciation/presentation/bloc/ipa_library_cubit.dart lib/features/pronunciation/presentation/screens/ipa_library_screen.dart lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart
```

Expected: no old flow imports or labels.

- [ ] **Step 8: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_library_cubit.dart lib/features/pronunciation/presentation/screens/ipa_library_screen.dart lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/ipa_library_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart test/app/router/app_router_test.dart
git commit -m "feat: add IPA phoneme library"
```

## Task 7: IPA Detail, Example Targets, And Sectional History

**Why this task exists**

Implement IPA Detail as the verified target source for practice, media, and
per-phoneme recent history without blocking core detail on optional media or
history failures.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart`
- Create: `lib/features/pronunciation/presentation/widgets/ipa_audio_button.dart`
- Create: `lib/features/pronunciation/presentation/widgets/ipa_example_word_card.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_detail_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart`
- Test: `test/app/router/app_router_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getPhonemeDetail`, `getPhonemeHistory`, `PronunciationPlaybackCubit`.
- Produces:

```dart
enum IpaDetailStatus { initial, loading, ready, failure, invalidRoute }
enum IpaDetailHistoryStatus { initial, loading, ready, failure }

final class IpaDetailState {
  const IpaDetailState({
    required this.status,
    required this.historyStatus,
    this.detail,
    this.history = const <IpaPracticeHistoryItem>[],
    this.failure,
    this.historyFailure,
  });
}

final class IpaDetailCubit extends Cubit<IpaDetailState> {
  IpaDetailCubit({required PronunciationLearningRepository repository});
  Future<void> load(int phonemeId);
  Future<void> refreshHistory();
  void onPracticeSucceeded(int phonemeId);
}
```

- [ ] **Step 1: Add inert detail Cubit/screen**

Create compile-ready detail files and route builders. Invalid IDs render a
safe invalid route state and do not call repository.

- [ ] **Step 2: Write failing Cubit tests**

```dart
test('detail load succeeds even when recent history fails', () async {
  final repository = FakePronunciationLearningRepository(
    detail: sampleIpaDetail(),
    historyFailure: const AppFailure(
      code: AppErrorCode.networkUnavailable,
      message: 'offline',
    ),
  );
  final cubit = IpaDetailCubit(repository: repository);

  await cubit.load(1);

  expect(cubit.state.status, IpaDetailStatus.ready);
  expect(cubit.state.detail, isNotNull);
  expect(cubit.state.historyStatus, IpaDetailHistoryStatus.failure);
});

test('invalid route id does not call repository', () async {
  final repository = FakePronunciationLearningRepository();
  final cubit = IpaDetailCubit(repository: repository);

  await cubit.load(-1);

  expect(cubit.state.status, IpaDetailStatus.invalidRoute);
  expect(repository.detailCalls, isEmpty);
});
```

- [ ] **Step 3: Write failing widget tests**

Add tests:

- missing optional male/female audio hides or disables only those actions;
- missing video/tip does not block examples/practice;
- tapping an example Practice button routes to
  `/practice/pronunciation/ipa/1/examples/10/practice`;
- tapping per-phoneme history action routes to
  `/practice/pronunciation/ipa/1/history`;
- detail renders backend Vietnamese content without invented English copy.

- [ ] **Step 4: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_detail_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart test/app/router/app_router_test.dart
```

Expected RED: detail screen/cubit are inert.

- [ ] **Step 5: Implement Detail**

Implement:

- strict numeric `phonemeId` parsing in router;
- load detail first, then recent history section;
- blocking `AppErrorState` only when identity detail load fails;
- `AppNotification` or section error for history/media failures while detail
  content remains visible;
- example practice targets derived only from loaded detail examples;
- audio buttons call `PronunciationPlaybackCubit.play` with semantic
  `PronunciationAudioRequest`;
- optional media sections omitted or rendered unavailable gracefully.
- do not render Detail as "not bookmarked" by default; before Task 8 resolves
  bookmark truth, omit the bookmark control or render it as unavailable/unknown
  without claiming a false backend state.

Add ARB keys:

- `ipaDetailTitle`
- `ipaDetailExamplesTitle`
- `ipaDetailHistoryTitle`
- `ipaDetailHistoryAction`
- `ipaDetailPracticeExampleAction`
- `ipaDetailNoExamplesTitle`
- `ipaDetailNoExamplesMessage`
- `ipaDetailOptionalMediaUnavailable`
- `ipaDetailHistoryError`
- `ipaDetailInvalidRouteTitle`
- `ipaDetailInvalidRouteMessage`
- `ipaAudioPlayMaleSample`
- `ipaAudioPlayFemaleSample`
- `ipaAudioPlayExample`
- `ipaAudioUnavailable`

- [ ] **Step 6: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_detail_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 7: Task self-review**

Run:

```bash
rg -n "target_text|exercise_id|dialogueId|turnId|attemptId|PronunciationPracticeScreen|PronunciationAttempt" lib/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart lib/features/pronunciation/presentation/widgets/ipa_example_word_card.dart
```

Expected: no old practice or attempt coupling.

- [ ] **Step 8: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart lib/features/pronunciation/presentation/widgets/ipa_audio_button.dart lib/features/pronunciation/presentation/widgets/ipa_example_word_card.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/ipa_detail_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart test/app/router/app_router_test.dart
git commit -m "feat: add IPA phoneme detail"
```

## Task 8: Bookmarks Mutation And Bookmarks Surface

**Why this task exists**

Implement bookmark behavior with real response-shape evidence and entity-scoped
pending state, without guessing ambiguous boolean-map semantics.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart`
- Create: `lib/features/pronunciation/presentation/widgets/ipa_bookmark_button.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart`
- Modify: `lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart`
- Test: `test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.toggleBookmark`, `getBookmarks`, `invalidateAfterBookmarkSuccess`, `IpaDetailCubit` from Task 7.
- Produces:

```dart
enum IpaBookmarksStatus { initial, loading, ready, failure }
enum IpaDetailBookmarkStatus { unknown, loading, ready, failure }

final class IpaBookmarksState {
  const IpaBookmarksState({
    required this.status,
    this.items = const <IpaBookmark>[],
    this.pendingPhonemeIds = const <int>{},
    this.failure,
    this.actionFailure,
  });
}

final class IpaBookmarksCubit extends Cubit<IpaBookmarksState> {
  IpaBookmarksCubit({required PronunciationLearningRepository repository});
  Future<void> load();
  Future<void> retry();
  Future<void> toggleBookmark(int phonemeId);
}

// Add these fields to IpaDetailState in Task 8:
final IpaDetailBookmarkStatus bookmarkStatus;
final bool? isBookmarked;
final AppFailure? bookmarkFailure;

// Add this method to IpaDetailCubit in Task 8:
Future<void> resolveBookmarkMembership(int phonemeId);
```

- [ ] **Step 1: Capture bookmark response evidence**

With a safe authenticated test account during implementation, call a known
phoneme bookmark endpoint once through an existing authenticated runtime or an
approved local integration harness. Record only response shape, HTTP status,
and `X-Request-ID`; do not log tokens.

Expected acceptable evidence examples:

- `data: {"bookmarked": true}`;
- `data: {"isBookmarked": true}`;
- `data: {"saved": true}`;
- `data: {"anySingleBooleanKey": true}` only if no stable named key is
  available and live evidence proves one boolean entry.

If response has multiple boolean keys, non-boolean values, or no data, keep the
repository mapper returning `AppFailure` for mutation result and preserve prior
UI state.

- [ ] **Step 2: Add inert Bookmarks cubit/screen/button**

Create compile-ready files. Inert toggle may emit no change.

- [ ] **Step 3: Write failing bookmark tests**

Add tests:

```dart
test('rapid bookmark taps for the same phoneme create one mutation', () async {
  final repository = SlowPronunciationLearningRepository();
  final cubit = IpaBookmarksCubit(repository: repository);

  unawaited(cubit.toggleBookmark(5));
  await cubit.toggleBookmark(5);

  expect(repository.toggleCalls, <int>[5]);
});

test('ambiguous bookmark response keeps previous state and emits action failure', () async {
  final repository = FakePronunciationLearningRepository(
    bookmarkFailure: const AppFailure(
      code: AppErrorCode.unknown,
      message: 'Ambiguous bookmark response',
    ),
  );
  final cubit = IpaBookmarksCubit(repository: repository);

  await cubit.toggleBookmark(5);

  expect(cubit.state.actionFailure, isNotNull);
});

test('detail bookmark membership starts unknown and resolves from bookmarks list', () async {
  final repository = FakePronunciationLearningRepository(
    detail: sampleIpaDetail(),
    bookmarks: <IpaBookmark>[
      IpaBookmark(phonemeId: 5, symbol: '/i:/'),
    ],
  );
  final cubit = IpaDetailCubit(repository: repository);

  expect(cubit.state.bookmarkStatus, IpaDetailBookmarkStatus.unknown);

  await cubit.load(5);

  expect(repository.bookmarkListCalls, 1);
  expect(cubit.state.bookmarkStatus, IpaDetailBookmarkStatus.ready);
  expect(cubit.state.isBookmarked, isTrue);
});

test('detail bookmark lookup failure does not block core detail', () async {
  final repository = FakePronunciationLearningRepository(
    detail: sampleIpaDetail(),
    bookmarksFailure: const AppFailure(
      code: AppErrorCode.networkUnavailable,
      message: 'offline',
    ),
  );
  final cubit = IpaDetailCubit(repository: repository);

  await cubit.load(5);

  expect(cubit.state.status, IpaDetailStatus.ready);
  expect(cubit.state.bookmarkStatus, IpaDetailBookmarkStatus.failure);
  expect(cubit.state.isBookmarked, isNull);
});
```

- [ ] **Step 4: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
```

Expected RED: tests compile and fail due inert bookmark state.

- [ ] **Step 5: Implement bookmark behavior**

Implement:

- `getBookmarks` empty/loaded/failure state;
- Detail bookmark membership loads from `getBookmarks` and matches by
  `phonemeId` unless Task 8 live evidence verifies a bookmark boolean on Detail;
- Detail bookmark lookup status starts as `unknown`, moves to `loading`, then
  `ready` or `failure`;
- Detail bookmark lookup failure does not block core Detail content and only
  disables/degrades the bookmark control with action/section error copy;
- entity-scoped pending set keyed by `phonemeId`;
- one mutation in flight per phoneme;
- successful mutation invalidates or updates only bookmarks projection, affected
  Detail bookmark projection, and another visible bookmark projection when it
  actually exists;
- ambiguous mutation result leaves previous UI state and emits action failure;
- Bookmarks empty state routes to IPA Library;
- Bookmarks loaded items route to Detail.

Add ARB keys:

- `ipaBookmarksTitle`
- `ipaBookmarksEmptyTitle`
- `ipaBookmarksEmptyMessage`
- `ipaBookmarksBrowseLibraryAction`
- `ipaBookmarkAdd`
- `ipaBookmarkRemove`
- `ipaBookmarkActionFailed`

- [ ] **Step 6: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
```

- [ ] **Step 7: Task self-review**

Run:

```bash
rg -n "bookmarked|isBookmarked|saved" lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
```

Expected: mapper keys match live evidence or tests intentionally cover
single-boolean fallback/ambiguity.

- [ ] **Step 8: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit.dart lib/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart lib/features/pronunciation/presentation/widgets/ipa_bookmark_button.dart lib/features/pronunciation/presentation/bloc/ipa_detail_cubit.dart lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/ipa_bookmarks_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart
git commit -m "feat: add IPA pronunciation bookmarks"
```

## Task 9: IPA Practice Recording State Machine

**Why this task exists**

Create the practice route state machine through recording/recorded/playback
states while using shared permission and recorder contracts safely.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart`
- Create: `lib/features/pronunciation/presentation/bloc/ipa_practice_event.dart`
- Create: `lib/features/pronunciation/presentation/bloc/ipa_practice_state.dart`
- Create: `lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/recording_controls.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart`
- Regression Test: `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`
- Regression Test: `test/features/placement_test/presentation/placement_test_view_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getPhonemeDetail`, `AudioRecordingRepository`, `AudioPlaybackRepository`, `PermissionRepository`, `RecordedAudio`, `AudioFormat.standard`.
- Produces:

```dart
enum IpaPracticeStatus {
  initial,
  loadingTarget,
  permissionNeeded,
  permissionDenied,
  permissionPermanentlyDenied,
  ready,
  recording,
  recorded,
  playingRecording,
  submitting,
  result,
  failure,
}

final class IpaPracticeState {
  const IpaPracticeState({
    required this.status,
    required this.phonemeId,
    required this.exampleWordId,
    this.target,
    this.recordedAudio,
    this.recordingDuration,
    this.amplitude,
    this.result,
    this.failure,
  });
}

sealed class IpaPracticeEvent {
  const IpaPracticeEvent();
}

final class IpaPracticeStarted extends IpaPracticeEvent {
  const IpaPracticeStarted({
    required this.phonemeId,
    required this.exampleWordId,
  });
}

final class IpaPracticeRecordPressed extends IpaPracticeEvent {
  const IpaPracticeRecordPressed();
}

final class IpaPracticeStopRecordingPressed extends IpaPracticeEvent {
  const IpaPracticeStopRecordingPressed();
}

final class IpaPracticeCancelRecordingPressed extends IpaPracticeEvent {
  const IpaPracticeCancelRecordingPressed();
}

final class IpaPracticePlayRecordingPressed extends IpaPracticeEvent {
  const IpaPracticePlayRecordingPressed();
}

final class IpaPracticeRecordAgainPressed extends IpaPracticeEvent {
  const IpaPracticeRecordAgainPressed();
}
```

- [ ] **Step 1: Add inert practice Bloc and screen**

Create compile-ready files. Inert start may emit `loadingTarget` then
`failure`.

- [ ] **Step 2: Write failing state-machine tests**

Add tests:

```dart
test('loads target from detail and reaches ready when example belongs to phoneme', () async {
  final repository = FakePronunciationLearningRepository(detail: sampleIpaDetail());
  final bloc = IpaPracticeBloc(
    repository: repository,
    recordingRepository: FakeAudioRecordingRepository(),
    playbackRepository: FakeAudioPlaybackRepository(),
    permissionRepository: FakePermissionRepository.granted(),
  );

  bloc.add(const IpaPracticeStarted(phonemeId: 1, exampleWordId: 10));
  await expectLater(
    bloc.stream,
    emitsThrough(predicate<IpaPracticeState>(
      (state) => state.status == IpaPracticeStatus.ready &&
          state.target?.exampleWord.id == 10,
    )),
  );
});

test('target mismatch fails before recording or upload', () async {
  final repository = FakePronunciationLearningRepository(detail: sampleIpaDetail());
  final bloc = IpaPracticeBloc(
    repository: repository,
    recordingRepository: FakeAudioRecordingRepository(),
    playbackRepository: FakeAudioPlaybackRepository(),
    permissionRepository: FakePermissionRepository.granted(),
  );

  bloc.add(const IpaPracticeStarted(phonemeId: 1, exampleWordId: 999));
  await expectLater(
    bloc.stream,
    emitsThrough(predicate<IpaPracticeState>(
      (state) => state.status == IpaPracticeStatus.failure,
    )),
  );

  expect(repository.practiceSubmissions, isEmpty);
});

test('start and stop recording retains RecordedAudio in recorded state', () async {
  final recordingRepository = FakeAudioRecordingRepository(
    stoppedAudio: const RecordedAudio(
      filePath: 'test/fixtures/audio/sample.wav',
      duration: Duration(seconds: 2),
      format: AudioFormat(
        mimeType: 'audio/wav',
        sampleRate: 16000,
        channels: 1,
        bitDepth: 16,
      ),
    ),
  );
  final bloc = readyPracticeBloc(recordingRepository: recordingRepository);

  bloc.add(const IpaPracticeRecordPressed());
  bloc.add(const IpaPracticeStopRecordingPressed());

  await expectLater(
    bloc.stream,
    emitsThrough(predicate<IpaPracticeState>(
      (state) => state.status == IpaPracticeStatus.recorded &&
          state.recordedAudio?.filePath.endsWith('sample.wav') == true,
    )),
  );
});
```

- [ ] **Step 3: Write failing widget tests**

Add tests for rendered states:

- loading target;
- permission denied with settings action;
- ready;
- recording with duration/amplitude;
- recorded with play/record again/submit visible;
- back while recording asks or cancels according to current project pattern;
- route dispose calls cleanup for retained recording when leaving safely.

- [ ] **Step 4: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart
```

Expected RED: tests compile and fail due inert practice logic.

- [ ] **Step 5: Implement practice recording state machine**

Implement:

- strict target load from detail using `phonemeId` and `exampleWordId`;
- no upload if target cannot be validated;
- microphone permission check/request;
- start/stop/cancel recording via `AudioRecordingRepository`;
- retain `RecordedAudio` after stop;
- record again deletes previous recording before replacing it;
- playback of learner recording through `AudioPlaybackRepository.playFromFile`;
- cleanup on dispose after safe leave;
- `PopScope` or current equivalent for recording/submitting leave behavior;
- no result route.

If `RecordingControls` still imports old `PronunciationPracticeStatus`, replace
that prop with:

```dart
final bool isRecording;
final bool canRecord;
```

Keep visual behavior and test the changed public constructor.

- [ ] **Step 6: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart
```

- [ ] **Step 7: Run Placement audio regression**

```bash
fvm flutter test test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart test/features/placement_test/presentation/placement_test_view_test.dart
```

- [ ] **Step 8: Task self-review**

Run:

```bash
rg -n "target_text|exercise_id|dialogueId|turnId|attemptId|PronunciationAssessmentRepository|PronunciationAttemptRepository" lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart
```

Expected: no old submission metadata or old repository references.

- [ ] **Step 9: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart lib/features/pronunciation/presentation/bloc/ipa_practice_event.dart lib/features/pronunciation/presentation/bloc/ipa_practice_state.dart lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart lib/features/pronunciation/presentation/widgets/recording_controls.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart
git commit -m "feat: add IPA pronunciation recording flow"
```

## Task 10: Practice Multipart Submission And Result State

**Why this task exists**

Complete server-authoritative scoring submission and render the result inside
the practice route without old metadata, automatic retries, or client-invented
semantics.

**Files**

- Modify: `lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/ipa_practice_event.dart`
- Modify: `lib/features/pronunciation/presentation/bloc/ipa_practice_state.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart`
- Create: `lib/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart`
- Create: `lib/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart`
- Modify: `lib/features/pronunciation/data/api/pronunciation_learning_api.dart`
- Modify: `lib/features/pronunciation/data/api/pronunciation_learning_api.g.dart`
- Modify: `lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart`
- Test: `test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.submitPractice`, `RecordedAudio`.
- Produces:

```dart
final class IpaPracticeSubmitPressed extends IpaPracticeEvent {
  const IpaPracticeSubmitPressed();
}

final class IpaPracticeTryAgainPressed extends IpaPracticeEvent {
  const IpaPracticeTryAgainPressed();
}

final class IpaPracticeDonePressed extends IpaPracticeEvent {
  const IpaPracticeDonePressed();
}
```

- [ ] **Step 1: Add inert submit/result events**

Add events and result widget skeleton. Inert submit may emit failure without
calling repository.

- [ ] **Step 2: Write failing multipart and repository tests**

Extend API and repository tests:

- correct POST path `/api/v1/ipa/phonemes/practice`;
- query `exampleWordId`;
- multipart part `audio`;
- actual `RecordedAudio.filePath` is used for `MultipartFile.fromFile`;
- MIME uses `RecordedAudio.format.mimeType`;
- no old metadata fields;
- 400/413/415/422 and network failures map to `AppFailure`;
- missing file returns failure before API call.

- [ ] **Step 3: Write failing Bloc tests**

```dart
test('rapid submit taps create one scoring request', () async {
  final repository = SlowPronunciationLearningRepository(
    result: const IpaPracticeResult(
      overallScore: 92,
      fluencyScore: 90,
      completenessScore: 91,
      stressCorrect: true,
      phonemeScores: <IpaPhonemeScore>[],
    ),
  );
  final bloc = recordedPracticeBloc(repository: repository);

  bloc.add(const IpaPracticeSubmitPressed());
  bloc.add(const IpaPracticeSubmitPressed());

  await expectLater(
    bloc.stream,
    emitsThrough(predicate<IpaPracticeState>(
      (state) => state.status == IpaPracticeStatus.result,
    )),
  );
  expect(repository.practiceSubmissions, hasLength(1));
});

test('upload failure preserves valid recording and allows explicit retry', () async {
  final repository = FakePronunciationLearningRepository(
    submitFailure: const AppFailure(
      code: AppErrorCode.networkUnavailable,
      message: 'offline',
    ),
  );
  final bloc = recordedPracticeBloc(repository: repository);

  bloc.add(const IpaPracticeSubmitPressed());

  await expectLater(
    bloc.stream,
    emitsThrough(predicate<IpaPracticeState>(
      (state) => state.status == IpaPracticeStatus.recorded &&
          state.recordedAudio != null &&
          state.failure != null,
    )),
  );
});
```

- [ ] **Step 4: Write failing result widget tests**

Assert result panel renders only backend-returned fields:

- overall score;
- fluency score;
- completeness score;
- stress correctness when provided;
- phoneme score rows/colors when provided;
- no pass/fail/CEFR/mastery/correction guidance text.

- [ ] **Step 5: Run RED**

```bash
fvm flutter test test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart
```

Expected RED: tests compile and fail due inert submit/result behavior.

- [ ] **Step 6: Implement submission and result**

Implement:

- file existence check before repository/API call;
- `MultipartFile.fromFile(audio.filePath, contentType: MediaType.parse(audio.format.mimeType))`;
- no old metadata;
- duplicate submit prevention while `submitting`;
- recoverable failure returns to `recorded` with recording retained;
- explicit retry uses same recording;
- success calls `repository.invalidateAfterPracticeSuccess(phonemeId: state.phonemeId)`;
- result state is held in `IpaPracticeState.result`;
- `Practice again` clears result and old recording, returning to ready;
- `Done` triggers screen callback/navigation back to IPA Detail without waiting for mastery refresh.

Add ARB keys:

- `ipaPracticeSubmit`
- `ipaPracticeSubmitting`
- `ipaPracticeResultTitle`
- `ipaPracticeOverallScore`
- `ipaPracticeFluencyScore`
- `ipaPracticeCompletenessScore`
- `ipaPracticeStressCorrect`
- `ipaPracticeStressNeedsWork`
- `ipaPracticePhonemeScores`
- `ipaPracticeAgain`
- `ipaPracticeDone`
- `ipaPracticeUploadFailed`
- `ipaPracticeInvalidRecording`

- [ ] **Step 7: Generate code and localization**

Run:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

- [ ] **Step 8: Run GREEN**

```bash
fvm flutter test test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart
```

- [ ] **Step 9: Task self-review**

Run:

```bash
rg -n "target_text|exercise_id|dialogueId|turnId|attemptId|pass|fail|CEFR|mastery" lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart lib/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart
```

Expected: no old metadata. Any `mastery` match must only be invalidation, not
client-created mastery semantics.

- [ ] **Step 10: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart lib/features/pronunciation/presentation/bloc/ipa_practice_event.dart lib/features/pronunciation/presentation/bloc/ipa_practice_state.dart lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart lib/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart lib/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart lib/features/pronunciation/data/api/pronunciation_learning_api.dart lib/features/pronunciation/data/api/pronunciation_learning_api.g.dart lib/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart test/features/pronunciation/presentation/bloc/ipa_practice_bloc_test.dart test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart
git commit -m "feat: submit IPA practice recordings"
```

## Task 11: Per-Phoneme History Surface

**Why this task exists**

Replace old global history with verified per-phoneme history and keep history
navigation scoped to a phoneme ID.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/ipa_history_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/ipa_history_screen.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_history_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart`
- Test: `test/app/router/app_router_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getPhonemeHistory`.
- Produces:

```dart
enum IpaHistoryStatus { initial, loading, ready, failure, invalidRoute }

final class IpaHistoryState {
  const IpaHistoryState({
    required this.status,
    required this.phonemeId,
    this.items = const <IpaPracticeHistoryItem>[],
    this.failure,
  });
}

final class IpaHistoryCubit extends Cubit<IpaHistoryState> {
  IpaHistoryCubit({required PronunciationLearningRepository repository});
  Future<void> load(int phonemeId);
  Future<void> retry();
}
```

- [ ] **Step 1: Add inert history Cubit/screen**

Create compile-ready files and route.

- [ ] **Step 2: Write failing tests**

Tests:

- valid phoneme ID calls `getPhonemeHistory(id)`;
- invalid ID renders invalid route and makes no repository call;
- empty history renders truthful empty state with action back to detail;
- loaded history renders backend word, IPA, scores, stress correctness, practiced date;
- old global history route is not a production route.

- [ ] **Step 3: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_history_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart test/app/router/app_router_test.dart
```

Expected RED: history screen/cubit are inert and old global history route may
still be reachable.

- [ ] **Step 4: Implement per-phoneme history**

Implement:

- route `/practice/pronunciation/ipa/:phonemeId/history`;
- strict numeric parse;
- list item cards using backend fields only;
- empty state routes to detail/practice;
- failure state with retry;
- no `/practice/pronunciation/history` production page.

Add ARB keys:

- `ipaHistoryTitle`
- `ipaHistoryEmptyTitle`
- `ipaHistoryEmptyMessage`
- `ipaHistoryBackToDetail`
- `ipaHistoryErrorTitle`
- `ipaHistoryStressCorrect`
- `ipaHistoryStressNeedsPractice`
- `ipaHistoryPracticedAt`

- [ ] **Step 5: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_history_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 6: Task self-review**

Run:

```bash
rg -n "pronunciationHistory|PronunciationHistoryScreen|PronunciationAttemptDetailScreen|attempts" lib/app/router/app_router.dart lib/features/pronunciation/presentation/screens/ipa_history_screen.dart
```

Expected: no production global history or attempt detail route.

- [ ] **Step 7: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_history_cubit.dart lib/features/pronunciation/presentation/screens/ipa_history_screen.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/ipa_history_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart test/app/router/app_router_test.dart
git commit -m "feat: add per-phoneme IPA history"
```

## Task 12: Pronunciation Rules List And Detail

**Why this task exists**

Add verified rules list/detail without inventing categories or educational
content beyond backend fields.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_rules_cubit.dart`
- Create: `lib/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart`
- Create: `lib/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_rules_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_rule_detail_screen_test.dart`
- Test: `test/app/router/app_router_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getRules`, `getRuleDetail`.
- Produces:

```dart
enum PronunciationRulesStatus { initial, loading, ready, failure }
enum PronunciationRuleDetailStatus { initial, loading, ready, failure, invalidRoute }
```

- [ ] **Step 1: Add inert rules files**

Create compile-ready Cubits and screens.

- [ ] **Step 2: Write failing tests**

Tests:

- rules load calls repository with optional category backend value;
- unknown category preserves raw value and renders generic category label;
- list respects backend `orderIndex` when present;
- tapping rule item routes to detail;
- invalid rule ID makes no repository call;
- detail renders `contentMarkdown` as text/markdown according to existing package availability without adding a new package.

- [ ] **Step 3: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_rules_cubit_test.dart test/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit_test.dart test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_rule_detail_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 4: Implement Rules**

Implement:

- list filters using known backend categories;
- list/detail loading/empty/failure states;
- detail examples with optional audio action through `PronunciationPlaybackCubit`;
- no locally invented examples or category descriptions.

Add ARB keys:

- `pronunciationRulesTitle`
- `pronunciationRulesSubtitle`
- `pronunciationRulesEmptyTitle`
- `pronunciationRulesEmptyMessage`
- `pronunciationRulesErrorTitle`
- `pronunciationRuleDetailErrorTitle`
- `pronunciationRuleInvalidRouteTitle`
- `pronunciationRuleExamplesTitle`
- `pronunciationRuleCategoryOther`
- `pronunciationRuleCategoryWordStress`
- `pronunciationRuleCategoryLinkingSounds`
- `pronunciationRuleCategoryEndingSounds`
- `pronunciationRuleCategoryConsonantClusters`
- `pronunciationRuleCategoryIntonation`

- [ ] **Step 5: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/pronunciation_rules_cubit_test.dart test/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit_test.dart test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_rule_detail_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 6: Task self-review**

Run:

```bash
rg -n "Dialogue|attempt|exercise|pass|fail|CEFR" lib/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart lib/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart
```

Expected: no old runtime or invented scoring semantics.

- [ ] **Step 7: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/pronunciation_rules_cubit.dart lib/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit.dart lib/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart lib/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/pronunciation_rules_cubit_test.dart test/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit_test.dart test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart test/features/pronunciation/presentation/widgets/pronunciation_rule_detail_screen_test.dart test/app/router/app_router_test.dart
git commit -m "feat: add pronunciation rules"
```

## Task 13: Minimal Pairs Surface

**Why this task exists**

Expose the verified Minimal Pairs endpoint with audio actions and truthful
empty/error states.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/minimal_pairs_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/minimal_pairs_screen.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/minimal_pairs_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart`
- Test: `test/app/router/app_router_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getMinimalPairs`.
- Produces:

```dart
enum MinimalPairsStatus { initial, loading, ready, failure }

final class MinimalPairsCubit extends Cubit<MinimalPairsState> {
  MinimalPairsCubit({required PronunciationLearningRepository repository});
  Future<void> load();
  Future<void> retry();
}
```

- [ ] **Step 1: Add inert Minimal Pairs screen and Cubit**

Create compile-ready files.

- [ ] **Step 2: Write failing tests**

Tests:

- loads minimal pairs and renders both phoneme/word/IPA sides;
- empty response renders truthful empty state;
- optional missing audio leaves audio action unavailable only for that side;
- audio action uses `PronunciationPlaybackCubit`, not direct Dio or direct
  `AudioPlayer`;
- route `/practice/pronunciation/minimal-pairs` renders the new screen.

- [ ] **Step 3: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/minimal_pairs_cubit_test.dart test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 4: Implement Minimal Pairs**

Implement cards with:

- `title` and `description` from backend;
- phoneme 1/word 1/IPA 1;
- phoneme 2/word 2/IPA 2;
- optional audio buttons per side;
- responsive card grid using existing content constraints.

Add ARB keys:

- `minimalPairsTitle`
- `minimalPairsSubtitle`
- `minimalPairsEmptyTitle`
- `minimalPairsEmptyMessage`
- `minimalPairsErrorTitle`
- `minimalPairsListenFirst`
- `minimalPairsListenSecond`

- [ ] **Step 5: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/minimal_pairs_cubit_test.dart test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 6: Task self-review**

Run:

```bash
rg -n "Dialogue|dialogue|attempt|global history|/api/v1/pronunciation" lib/features/pronunciation/presentation/screens/minimal_pairs_screen.dart lib/features/pronunciation/presentation/bloc/minimal_pairs_cubit.dart
```

Expected: no old runtime concepts.

- [ ] **Step 7: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/minimal_pairs_cubit.dart lib/features/pronunciation/presentation/screens/minimal_pairs_screen.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/minimal_pairs_cubit_test.dart test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart test/app/router/app_router_test.dart
git commit -m "feat: add IPA minimal pairs"
```

## Task 14: Mastery Surface

**Why this task exists**

Render backend-provided mastery summary without client-created scoring or
progress semantics.

**Files**

- Create: `lib/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart`
- Create: `lib/features/pronunciation/presentation/screens/ipa_mastery_screen.dart`
- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/bloc/ipa_mastery_cubit_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart`
- Test: `test/app/router/app_router_test.dart`

**Interfaces**

- Consumes: `PronunciationLearningRepository.getMastery`, `IpaMasterySummary`.
- Produces:

```dart
enum IpaMasteryStatus { initial, loading, ready, failure }

final class IpaMasteryCubit extends Cubit<IpaMasteryState> {
  IpaMasteryCubit({required PronunciationLearningRepository repository});
  Future<void> load();
  Future<void> retry();
}
```

- [ ] **Step 1: Add inert Mastery screen and Cubit**

Create compile-ready files.

- [ ] **Step 2: Write failing tests**

Tests:

- loaded mastery renders backend counts and percentage;
- per-phoneme rows show raw backend `masteryStatus` label or known localized
  label without deriving pass/fail;
- unknown status renders generic label with raw diagnostics available in state;
- tapping a phoneme row routes to detail;
- empty `phonemes` list still renders summary counts.

- [ ] **Step 3: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_mastery_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 4: Implement Mastery**

Implement:

- summary counts: `totalPhonemes`, `masteredCount`, `learningCount`,
  `needsPracticeCount`, `unlearnedCount`, `overallMasteryPercent`;
- per-phoneme rows with average/max score/practice count when returned;
- no client-calculated CEFR, pass/fail, or mastery transition;
- failure state with retry.

Add ARB keys:

- `ipaMasteryTitle`
- `ipaMasterySubtitle`
- `ipaMasteryErrorTitle`
- `ipaMasteryTotalPhonemes`
- `ipaMasteryMastered`
- `ipaMasteryLearning`
- `ipaMasteryNeedsPractice`
- `ipaMasteryUnlearned`
- `ipaMasteryOverallPercent`
- `ipaMasteryUnknownStatus`
- `ipaMasteryOpenDetail`

- [ ] **Step 5: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/bloc/ipa_mastery_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart test/app/router/app_router_test.dart
```

- [ ] **Step 6: Task self-review**

Run:

```bash
rg -n "pass|fail|CEFR|level up|streak|XP|achievement" lib/features/pronunciation/presentation/screens/ipa_mastery_screen.dart lib/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart
```

Expected: no invented product semantics.

- [ ] **Step 7: Commit**

```bash
git add lib/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart lib/features/pronunciation/presentation/screens/ipa_mastery_screen.dart lib/app/router/app_router.dart lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/bloc/ipa_mastery_cubit_test.dart test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart test/app/router/app_router_test.dart
git commit -m "feat: add IPA mastery surface"
```

## Task 15: Legacy Production Route, DI Removal, And Dead-Code Cleanup

**Why this task exists**

Prove old runtime removal across navigation, router, DI/bootstrap, and data/API
invocation, then delete old pronunciation code only when reference analysis says
it is dead and scoped.

**Files**

- Modify: `lib/app/router/app_router.dart`
- Modify: `lib/app/di/injection.config.dart`
- Modify: `pubspec.yaml`
- Delete: exact files listed in the DELETE LATER inventory when reference checks prove they are dead.
- Test: `test/app/router/app_router_test.dart`
- Modify/Delete: old tests listed in DELETE LATER inventory after replacement coverage exists.

**Interfaces**

- Consumes: all new IPA routes and screens from Tasks 5-14.
- Produces: no production route or DI path to old `/api/v1/pronunciation/*`.

- [ ] **Step 1: Run reference analysis before deletion**

Run endpoint and class reference searches separately:

```bash
rg -n "/api/v1/pronunciation/assess|/api/v1/pronunciation/dialogues|/api/v1/pronunciation/attempts" lib test pubspec.yaml
rg -n "PronunciationAssessmentApi|PronunciationAssessmentRepository|PronunciationAttemptRepository|PronunciationDialogueRepository|PronunciationExerciseRepository|PronunciationExerciseListScreen|PronunciationPracticeScreen|PronunciationDialogueListScreen|PronunciationHistoryScreen|PronunciationAttemptDetailScreen" lib test pubspec.yaml
rg -n "assets/data/pronunciation_exercises.json|pronunciation_exercises.json" lib test pubspec.yaml
```

Endpoint-string matches in production `lib` must be removed before this task is
complete. Class-name matches may remain only if reference analysis proves the
remaining class is backend-independent historical/shared code and all four
runtime boundaries below are false for that class: production route import,
production DI registration, migrated IPA presentation import, and old endpoint
invocation. Record the decision for each retained old class in the task review.
Do not delete shared audio files.

- [ ] **Step 2: Write failing migration boundary tests**

In `test/app/router/app_router_test.dart`, add tests:

```dart
testWidgets('legacy dialogue route does not instantiate old dialogue screen', (tester) async {
  await pumpRouterApp(tester);

  router.go('/practice/pronunciation/dialogues');
  await tester.pumpAndSettle();

  expect(find.byType(PronunciationDialogueListScreen), findsNothing);
  expect(find.byKey(const Key('pronunciationUnsupportedRouteState')), findsOneWidget);
});

testWidgets('legacy global history route does not instantiate old global history', (tester) async {
  await pumpRouterApp(tester);

  router.go('/practice/pronunciation/history');
  await tester.pumpAndSettle();

  expect(find.byType(PronunciationHistoryScreen), findsNothing);
  expect(find.byKey(const Key('pronunciationUnsupportedRouteState')), findsOneWidget);
});
```

If old screen imports have already been removed by earlier tasks, assert only
the unsupported/not-found key and route path.

- [ ] **Step 3: Run RED**

```bash
fvm flutter test test/app/router/app_router_test.dart
```

Expected RED: at least one old route still instantiates an old screen, or route
test still references old fake repositories.

- [ ] **Step 4: Remove runtime reachability**

Modify router and DI:

- no production route builds old exercise, dialogue, old practice, global
  history, or attempt detail screens;
- legacy paths that remain parse to `NotFoundPage` or a localized unsupported
  Pronunciation state keyed `pronunciationUnsupportedRouteState`;
- no new IPA screen imports old repositories/blocs/entities;
- remove injectable annotations from old API/repositories/blocs before deleting
  their files;
- run build_runner to update `injection.config.dart`;
- remove `assets/data/pronunciation_exercises.json` from `pubspec.yaml` only
  if the local exercise source is deleted.
- prefer deleting old backend/domain/presentation classes when reference
  analysis proves they are dead; retain a class only under the isolation rule
  from Step 1.

- [ ] **Step 5: Delete dead old files**

Delete only the files from DELETE LATER whose references are gone after Step 4.
Keep any old file that is still required by a retained test or shared migration
helper, and add it to the task review as isolated rather than production
reachable.

- [ ] **Step 6: Generate code and run GREEN**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter test test/app/router/app_router_test.dart
```

- [ ] **Step 7: Run endpoint-removal searches**

Run:

```bash
rg -n "/api/v1/pronunciation/assess|/api/v1/pronunciation/dialogues|/api/v1/pronunciation/attempts" lib
```

Expected: no endpoint-string matches in production `lib`. Matches in historical
docs are allowed and should not block this task.

Run class-name isolation search:

```bash
rg -n "PronunciationAssessmentApi|PronunciationAttemptRepository|PronunciationDialogueRepository|PronunciationExerciseRepository|PronunciationExerciseListScreen|PronunciationPracticeScreen|PronunciationDialogueListScreen|PronunciationHistoryScreen|PronunciationAttemptDetailScreen" lib
```

If this class-name search has matches, either delete the matched files or record
the isolation evidence proving each retained match has no production route
import, no production DI registration, no migrated IPA presentation import, and
no old endpoint invocation.

- [ ] **Step 8: Task self-review**

Verify four runtime removal boundaries:

- navigation: Home/Practice/Pronunciation CTAs do not link old routes;
- router: no old API-backed screen can be instantiated;
- DI/bootstrap: old API/repositories/blocs are not registered;
- data/API invocation: no old endpoint strings remain in `lib`.

- [ ] **Step 9: Commit**

Stage the exact files deleted or modified by the reference analysis. The minimum
expected staging command is:

```bash
git add lib/app/router/app_router.dart lib/app/di/injection.config.dart pubspec.yaml test/app/router/app_router_test.dart
git add -u lib/features/pronunciation test/features/pronunciation
git commit -m "refactor: remove old pronunciation runtime reachability"
```

Before running this commit command, confirm `git diff --name-only --cached`
contains only Pronunciation migration files, `pubspec.yaml`, router, and
generated DI.

## Task 16: Localization, Responsive, Accessibility, And Visual Polish

**Why this task exists**

Complete UI copy and state rendering consistently across screens, with explicit
widget-level rendered verification for narrow phone, normal phone, large text,
and tablet.

**Files**

- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_home_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_library_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_detail_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_practice_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_history_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_rules_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/pronunciation_rule_detail_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/minimal_pairs_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_mastery_screen.dart`
- Modify: `lib/features/pronunciation/presentation/screens/ipa_bookmarks_screen.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_audio_button.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_bookmark_button.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_example_word_card.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart`
- Modify: `lib/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart`
- Modify: `lib/l10n/arb/app_en.arb`
- Modify: `lib/l10n/arb/app_vi.arb`
- Modify: `lib/l10n/generated/app_localizations.dart`
- Modify: `lib/l10n/generated/app_localizations_en.dart`
- Modify: `lib/l10n/generated/app_localizations_vi.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_home_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_library_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_detail_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_practice_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_history_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_rules_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_rule_detail_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/minimal_pairs_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_mastery_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/ipa_bookmarks_screen_test.dart`
- Test: `test/features/pronunciation/presentation/widgets/pronunciation_learning_widget_test_app.dart`

**Interfaces**

- Consumes: new screens/widgets and ARB keys from earlier tasks.
- Produces: localized, responsive, accessible Pronunciation surfaces.

- [ ] **Step 1: Write failing rendered-state tests**

Add helper cases in `pronunciation_learning_widget_test_app.dart`:

```dart
Future<List<FlutterErrorDetails>> captureFlutterErrors(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = errors.add;
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return errors;
}
```

Add tests across new screen test files for:

- 320x568 with `tester.view.physicalSize = const Size(320, 568)`;
- normal phone 390x844;
- `MediaQuery(data: data.copyWith(textScaler: const TextScaler.linear(1.6)))`;
- tablet 1024x768;
- loading, empty, blocking error, sectional error, recording, recorded,
  submitting, result, missing optional media, unknown enum/status.

Each rendered test asserts `errors` is empty and important controls are
reachable by key.

- [ ] **Step 2: Run RED**

```bash
fvm flutter test test/features/pronunciation/presentation/widgets
```

Expected RED: at least one layout/accessibility/localization test fails due
missing copy, overflow, clipped action, or missing semantic label.

- [ ] **Step 3: Implement polish**

Apply only scoped polish:

- replace hardcoded app-owned strings with `context.l10n`;
- use `AppSpacing`, `AppRadius`, `AppColors`, `AppColorScheme`, and
  `ThemeData`;
- use scroll views and flexible wrapping for long text;
- constrain tablet content with existing content constraints;
- add semantic labels only where visible Material labels are insufficient;
- ensure loading/error/retry controls have localized labels.

- [ ] **Step 4: Generate localization and run GREEN**

```bash
fvm flutter gen-l10n
fvm flutter test test/features/pronunciation/presentation/widgets
```

- [ ] **Step 5: Run analyzer for presentation layer**

```bash
fvm flutter analyze lib/features/pronunciation test/features/pronunciation
```

- [ ] **Step 6: Task self-review**

Run:

```bash
rg -n "'[^']*[A-Za-z][^']*'|\"[^\"]*[A-Za-z][^\"]*\"" lib/features/pronunciation/presentation
```

Review matches manually. Allowed matches include keys, route fragments,
semantic test identifiers, backend enum raw values, URL/type constants, and
non-user-facing diagnostics. User-facing copy must be localized.

- [ ] **Step 7: Commit**

```bash
git add lib/features/pronunciation/presentation lib/l10n/arb/app_en.arb lib/l10n/arb/app_vi.arb lib/l10n/generated/app_localizations.dart lib/l10n/generated/app_localizations_en.dart lib/l10n/generated/app_localizations_vi.dart test/features/pronunciation/presentation/widgets
git commit -m "test: verify IPA pronunciation responsive states"
```

## Task 17: Full Migration, Router, DI, And Placement Regression Verification

**Why this task exists**

Run integration-level automated verification after the old runtime is removed
and new IPA runtime is complete, especially across router/DI/network and shared
audio/Placement boundaries.

**Files**

- Modify: no files when verification passes.
- Test: `test/app/router/app_router_test.dart`
- Test: `test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart`
- Test: `test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart`
- Test: `test/features/pronunciation/presentation/bloc`
- Test: `test/features/pronunciation/presentation/widgets`
- Test: `test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart`
- Test: `test/features/placement_test/presentation/placement_test_view_test.dart`
- Test: `test/features/onboarding/presentation/onboarding_page_test.dart`

**Interfaces**

- Consumes: all implementation tasks.
- Produces: verified automated migration baseline.

- [ ] **Step 1: Run generated-code consistency**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
git diff --exit-code -- lib/features/pronunciation lib/app/di/injection.config.dart
```

Expected: build_runner leaves no generated-code drift.

- [ ] **Step 2: Run localization generation**

```bash
fvm flutter gen-l10n
git diff --exit-code -- lib/l10n/generated lib/l10n/arb
```

Expected: generated localization is current. If ARB sorting/output changes are
real, return to the owning localization task and commit exact changed l10n
files.

- [ ] **Step 3: Run focused automated tests**

```bash
fvm flutter test test/features/pronunciation/domain/entities
fvm flutter test test/features/pronunciation/data/api/pronunciation_learning_api_contract_test.dart test/features/pronunciation/data/dto/pronunciation_learning_dto_test.dart test/features/pronunciation/data/repositories/pronunciation_learning_repository_impl_test.dart test/features/pronunciation/data/media/pronunciation_tts_temp_file_store_test.dart
fvm flutter test test/features/pronunciation/presentation/bloc
fvm flutter test test/features/pronunciation/presentation/widgets
fvm flutter test test/app/router/app_router_test.dart
```

- [ ] **Step 4: Run Placement and account-setup regression tests**

```bash
fvm flutter test test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart test/features/placement_test/presentation/placement_test_view_test.dart test/features/onboarding/presentation/onboarding_page_test.dart test/app/account_setup/account_setup_page_test.dart
```

- [ ] **Step 5: Run static searches**

```bash
rg -n "/api/v1/pronunciation/assess|/api/v1/pronunciation/dialogues|/api/v1/pronunciation/attempts" lib
rg -n "target_text|exercise_id|dialogueId|turnId|attemptId" lib/features/pronunciation
```

Expected: no old endpoint strings and no old submission metadata in production
runtime. Generated comments/import aliases that refer to deleted endpoint files
are not allowed.

Run class-name isolation search:

```bash
rg -n "PronunciationAssessmentApi|PronunciationAttemptRepository|PronunciationDialogueRepository|PronunciationExerciseRepository|PronunciationExerciseListScreen|PronunciationDialogueListScreen|PronunciationHistoryScreen|PronunciationAttemptDetailScreen" lib
```

Expected: zero matches if old code was deleted. If any match remains, the final
review must confirm the retained class is isolated and has no production route
import, no production DI registration, no migrated IPA presentation import, and
no old endpoint invocation.

- [ ] **Step 6: Run analyzer**

```bash
fvm flutter analyze
```

- [ ] **Step 7: If a verification fails**

Stop normal completion and invoke `superpowers:systematic-debugging`.
Identify the root cause and exact affected files. Return to the owning task
above or define a concrete corrective step with exact file paths and impacted
tests. Re-run the failed verification and all impacted focused tests. Only
after verified correction may a commit be created with the actual file paths.

- [ ] **Step 8: If verification passes**

Do not create a commit in this task. Record results in the execution report.

## Task 18: Physical-Device E2E And Runtime Contract Evidence

**Why this task exists**

Verify the migrated IPA runtime against the production backend on a physical
device, capturing the unresolved runtime facts that automated tests cannot know.

**Files**

- Modify: no source files during first E2E pass.
- Optional Artifact: `artifacts/physical-e2e/e2e-pronunciation-ipa-2026-09-01.md`
- Optional Artifact: screenshots/XML dumps under `artifacts/physical-e2e/`

**Interfaces**

- Consumes: completed automated migration.
- Produces: runtime evidence and blocker/fix list.

- [ ] **Step 1: Confirm device and app target**

```bash
adb devices
fvm flutter devices
```

If no physical Android device is visible, record the limitation in the final
execution report and skip physical-only assertions.

- [ ] **Step 2: Run development flavor on device**

Use the existing development entrypoint and environment configuration:

```bash
fvm flutter run --flavor development -t lib/main_development.dart --dart-define-from-file=.env.development
```

- [ ] **Step 3: Execute IPA happy path**

With a safe test account:

- Login.
- Open Pronunciation Home from Home or Practice.
- Open IPA Library.
- Select a phoneme.
- Open IPA Detail.
- Play a real sample when provided.
- If no real sample exists, trigger TTS fallback.
- Select one example word.
- Record learner audio.
- Play the learner recording.
- Submit.
- Observe result state inside the same Practice route.
- Tap Done and confirm return to IPA Detail.
- Confirm visible history refreshes or refreshes on detail reload.

- [ ] **Step 4: Execute secondary surfaces**

Verify:

- bookmark toggle and persistence after refresh;
- Bookmarks list;
- Rules list and one rule detail;
- Minimal Pairs;
- Mastery;
- no visible Dialogue production CTA;
- no visible global pronunciation History production CTA.

- [ ] **Step 5: Capture safe runtime evidence**

Record in the artifact report:

- endpoint names and HTTP status;
- `X-Request-ID`;
- `exampleWordId`;
- learner recording MIME/format from `RecordedAudio.format`;
- whether current WAV upload is accepted;
- bookmark response `data` shape;
- whether media URL worked directly or required TTS/temp preparation;
- result field names returned;
- any degraded optional media pattern.

Never log tokens or raw audio bytes.

- [ ] **Step 6: If E2E finds a scoped defect**

Stop and invoke `superpowers:systematic-debugging`. Reproduce locally when
practical, identify exact root cause, add/adjust a focused automated test,
fix only the scoped IPA migration defect, re-run impacted tests and full
verification from Task 17, then commit exact affected files.

- [ ] **Step 7: If E2E only finds backend/product unknowns**

Do not invent behavior. Record them under runtime/backend unknowns in the
artifact report and final implementation report.

- [ ] **Step 8: Commit E2E report only if approved by repository policy**

If the execution owner chooses to commit E2E findings, stage only:

```bash
git add artifacts/physical-e2e/e2e-pronunciation-ipa-2026-09-01.md
git commit -m "docs: record IPA pronunciation device verification"
```

If artifacts remain intentionally untracked, do not create a commit in this
task.

## Task 19: Product Documentation Updates

**Why this task exists**

Update concise product source-of-truth docs after implementation and runtime
evidence, without rewriting unrelated product areas.

**Files**

- Modify: `docs/product/PRODUCT.md`
- Modify: `docs/product/USER_FLOWS.md`
- Modify: `docs/product/COMPONENTS.md` only if reusable Pronunciation component families materially changed.
- Test: documentation search checks in this task.

**Interfaces**

- Consumes: implementation and E2E evidence from Tasks 1-18.
- Produces: product docs aligned with migrated IPA runtime.

- [ ] **Step 1: Write failing documentation checks**

Run:

```bash
if rg -n "Dialogue pronunciation practice: dialogue list|Pronunciation exercises: exercise list|Pronunciation history/detail: assessment list" docs/product/PRODUCT.md docs/product/USER_FLOWS.md; then
  echo "Old production pronunciation wording is still present." >&2
  exit 1
else
  status=$?
  [ "$status" -eq 1 ] || exit "$status"
fi

rg -n "IPA Library|per-phoneme History|Dialogue Pronunciation Practice is temporarily unavailable" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
```

Expected RED before doc edits: stale old wording is still present or new IPA
wording is absent.

- [ ] **Step 2: Update PRODUCT.md narrowly**

Update Known Product Domains:

- Pronunciation Learning: IPA-backed Pronunciation Home, IPA Library, IPA
  Detail, Listen/TTS fallback, Practice recording, server-scored Result,
  per-phoneme History, Rules, Minimal Pairs, Mastery, and Bookmarks.
- Dialogue Pronunciation Practice is temporarily unavailable in the migrated
  Pronunciation Learning module because the current IPA OpenAPI exposes no
  verified dialogue contract.
- Old global pronunciation history is no longer a production capability.

Keep Auth, Placement, Goal Survey, Learning, Profile, Settings, and unrelated
backlog wording scoped.

- [ ] **Step 3: Update USER_FLOWS.md narrowly**

Replace old Pronunciation flow sections with:

- Pronunciation Home -> IPA Library -> IPA Detail -> Practice -> Result -> Done
  -> IPA Detail -> per-phoneme History.
- Applicable alternatives: loading, empty, blocking error, optional media
  unavailable, TTS unavailable, permission denied, recording discarded, upload
  failure with recording preserved, result missing optional metrics, bookmark
  failure, unknown backend enum, invalid route ID.
- Evidence tier: Known / Verified only after implementation tests/E2E; Dialogue
  blocker in Unknown / Unresolved or applicable Product Ambiguity.

- [ ] **Step 4: Update COMPONENTS.md only if needed**

If implementation created reusable Pronunciation families beyond feature-local
private widgets, add concise entries for:

- IPA phoneme/list cards;
- recording/practice controls;
- IPA result/history cards;
- audio action controls.

If widgets remain feature-local and not broadly reusable, leave
`COMPONENTS.md` unchanged and record that choice in task review.

- [ ] **Step 5: Run GREEN documentation checks**

```bash
if rg -n "Dialogue pronunciation practice: dialogue list|Pronunciation exercises: exercise list|Pronunciation history/detail: assessment list" docs/product/PRODUCT.md docs/product/USER_FLOWS.md; then
  echo "Old production pronunciation wording is still present." >&2
  exit 1
else
  status=$?
  [ "$status" -eq 1 ] || exit "$status"
fi

rg -n "IPA Library|per-phoneme History|Dialogue Pronunciation Practice is temporarily unavailable" docs/product/PRODUCT.md docs/product/USER_FLOWS.md
```

- [ ] **Step 6: Task self-review**

Check docs do not claim:

- Dialogue implemented;
- global history implemented;
- client-generated mastery/pass/fail/CEFR;
- production old `/api/v1/pronunciation/*` runtime;
- unrelated Auth/Placement/Goal Survey changes.

- [ ] **Step 7: Commit**

If `COMPONENTS.md` changed:

```bash
git add docs/product/PRODUCT.md docs/product/USER_FLOWS.md docs/product/COMPONENTS.md
git commit -m "docs: update pronunciation IPA product flows"
```

If `COMPONENTS.md` did not change:

```bash
git add docs/product/PRODUCT.md docs/product/USER_FLOWS.md
git commit -m "docs: update pronunciation IPA product flows"
```

## Task 20: Final Whole-Branch Verification And Review

**Why this task exists**

Verify the entire migrated branch before requesting final integration, without
creating an extra commit when no defect is found.

**Files**

- Modify: no files when verification passes.
- Test: full repository test suite.

**Interfaces**

- Consumes: all tasks.
- Produces: merge-ready verification report.

- [ ] **Step 1: Run generated code verification**

```bash
fvm dart run build_runner build --delete-conflicting-outputs
git diff --exit-code -- lib test
```

If generated code changes are real, return to the owning codegen task and
commit exact generated files there.

- [ ] **Step 2: Run localization verification**

```bash
fvm flutter gen-l10n
git diff --exit-code -- lib/l10n/arb lib/l10n/generated
```

- [ ] **Step 3: Run formatter**

```bash
fvm dart format --output=none --set-exit-if-changed lib test
```

- [ ] **Step 4: Run analyzer**

```bash
fvm flutter analyze
```

- [ ] **Step 5: Run focused Pronunciation tests**

```bash
fvm flutter test test/features/pronunciation
```

- [ ] **Step 6: Run focused Placement regression tests**

```bash
fvm flutter test test/features/placement_test/presentation/bloc/placement_test_bloc_test.dart test/features/placement_test/presentation/placement_test_view_test.dart test/features/onboarding/presentation/onboarding_page_test.dart test/app/account_setup/account_setup_page_test.dart
```

- [ ] **Step 7: Run router/DI/network tests**

```bash
fvm flutter test test/app/router/app_router_test.dart test/features/authentication/data test/features/onboarding/data
```

- [ ] **Step 8: Run full Flutter tests**

```bash
fvm flutter test
```

- [ ] **Step 9: Run whitespace diff check**

```bash
git diff --check
```

- [ ] **Step 10: Run old runtime removal searches**

```bash
rg -n "/api/v1/pronunciation/assess|/api/v1/pronunciation/dialogues|/api/v1/pronunciation/attempts" lib
rg -n "target_text|exercise_id|dialogueId|turnId|attemptId" lib/features/pronunciation
```

Expected: no old endpoint strings and no old submission metadata in production
`lib`.

Run class-name isolation search:

```bash
rg -n "PronunciationAssessmentApi|PronunciationAttemptRepository|PronunciationDialogueRepository|PronunciationExerciseRepository|PronunciationExerciseListScreen|PronunciationPracticeScreen|PronunciationDialogueListScreen|PronunciationHistoryScreen|PronunciationAttemptDetailScreen" lib
```

Expected: zero matches if old code was deleted. If any match remains, the final
review must confirm the retained class is isolated and has no production route
import, no production DI registration, no migrated IPA presentation import, and
no old endpoint invocation.

- [ ] **Step 11: Request final code review**

Use `superpowers:requesting-code-review`. Review the complete diff against:

- approved spec;
- no old production endpoint calls;
- no Dialogue production reachability;
- no global pronunciation history;
- no second auth/Dio/session stack;
- no result route;
- no client-created scoring/mastery/pass/fail semantics;
- Placement audio behavior preserved;
- responsive and accessibility evidence exists.

- [ ] **Step 12: Handle review findings**

If final review finds a Critical or Important issue, stop normal completion,
use `superpowers:receiving-code-review`, verify the finding, then use
`superpowers:systematic-debugging` or the owning task's TDD loop to make an
exact scoped correction. Re-run impacted focused tests and all final
verification commands. Commit exact affected files only after verification.

- [ ] **Step 13: If final review and verification are clean**

Do not create a commit in this task. Report:

- tasks completed;
- commits created;
- files changed;
- final analyzer result;
- full test result/count;
- generated-code result;
- l10n result;
- physical-device E2E status;
- runtime/backend unknowns;
- final `git status --short`.

## Dependency And Order Summary

1. Task 0 copies and commits the approved untracked spec/plan into the implementation worktree.
2. Task 1 creates domain contracts.
3. Task 2 creates DTO/API/remote-source contract.
4. Task 3 implements repository mapping/cache/failure.
5. Task 4 adds media/TTS preparation and playback coordinator.
6. Task 5 switches stable entry to new Pronunciation Home without breaking route entry.
7. Tasks 6-14 add user-facing IPA surfaces in dependency order: Library, Detail, Bookmarks, Practice, Result, History, Rules, Minimal Pairs, Mastery.
8. Task 15 removes old runtime reachability only after replacement routes/screens exist.
9. Task 16 completes responsive/accessibility/localization polish.
10. Task 17 runs full automated integration/regression verification.
11. Task 18 performs physical-device E2E.
12. Task 19 updates product docs from verified implementation/runtime evidence.
13. Task 20 performs final whole-branch verification and review.

## Runtime Evidence Checkpoints

- OpenAPI endpoint/schema drift before Task 2.
- Real bookmark boolean-map response shape before Task 8 mapper is locked.
- Direct audio URL public/protected behavior during Task 4 and Task 18.
- TTS authenticated stream/temp-file behavior during Task 4 and Task 18.
- WAV/MIME production upload acceptance during Task 10 and Task 18.
- Real `scoreColor` values during Task 3 and Task 18.
- Degraded optional media patterns during Task 7 and Task 18.
- Future Dialogue contract remains blocked; no implementation in this plan.

## Plan Self-Review

- Spec coverage: every acceptance criterion maps to Tasks 1-20, with Task 0
  carrying the approved spec/plan into the execution worktree.
- Unresolved-marker scan: no marker words or generic file globs remain.
- Type consistency: repository, domain entity, Cubit, Bloc, route, and test names are defined before later tasks consume them.
- Dependency ordering: data/domain contracts precede presentation; old runtime deletion happens after new route entry and replacement surfaces.
- Placement protection: shared audio changes trigger explicit Placement regression tests.
- Result route guard: result remains inside `IpaPracticeState`; no result route is planned.
- Product semantics guard: no pass/fail, CEFR, XP/streak, or client mastery logic is planned.
- Runtime unknowns remain explicit checkpoints and are not silently resolved.
- Physical-device E2E runs after automated verification and before product docs are finalized.
- Task 2 RED compiles because generated code is created before the behavioral
  remote-source RED.
- Bookmark mapper success semantics are not locked before Task 8 live evidence.
- IPA Detail bookmark state starts unknown/loading and resolves through
  `getBookmarks` membership unless live Detail evidence proves a bookmark field.
- Optional `word` and `isCommonVnError` values remain nullable and are not
  fabricated.
- `PronunciationAudioRequest.text` remains nullable; real direct audio URL and
  backend-provided `ttsUrl` playback do not require display text.
- `ttsUrl` participates in media priority between real audio URL and TTS stream.
- Authenticated TTS stream is called only when
  `text != null && text.trim().isNotEmpty`; null or blank text resolves to
  unavailable/failure according to action criticality without a TTS request.
- Protected real-audio behavior has a Task 4 evidence checkpoint and swappable
  implementation path.
- Switching temporary TTS source A to source B releases A exactly once; learner
  recordings are never deleted by TTS cleanup.
- Bookmark invalidation is narrow and does not invalidate IPA list content
  unless a verified list bookmark projection exists.
- Task 15 endpoint removal is hard zero-match, while class-name retention is
  evidence-based isolation rather than blanket zero-match.
