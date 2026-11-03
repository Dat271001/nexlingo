# Backend sync audit — 2026-11-03

Contract: supplied OpenAPI 10 (all paths below are under `/api/v1`), October 27–November 3 changelogs. Status describes the baseline; verification is updated as each phase completes. No application edits preceded this matrix.

| Requirement | Existing evidence / actual request | Status | Decision / verification |
| --- | --- | --- | --- |
| Registration challenge | `authentication_api.dart`, remote, `RegisterBloc`: POST auth/register; typed email/timing, shared OTP | NEEDS_VERIFICATION | Preserve; run auth contracts/state/widgets |
| Verify and automatically sign in | `AuthenticationRepositoryImpl.verifyRegistration` discards AuthResponse; POST auth/register/verify `{email,otp}` | FIX_REQUIRED | User explicitly selected auto-login on Nov 3; reuse `_authenticate` and SessionBloc routing |
| Resend / OTP errors / duplicate lock | register/resend-otp query email; `EmailOtpStatus`, droppable Bloc events, auth error mapping | NEEDS_VERIFICATION | Check timing, codes 1012–1017, server retry metadata |
| Password reset | forgot-password query email → verify-reset-otp → reset-password JSON; in-memory grant | NEEDS_VERIFICATION | Check validation, expiry/restart and email return; preserve reusable OTP |
| Refresh / logout / OAuth / logging | Existing secure auth/token coordinator and generation guards | NEEDS_VERIFICATION | Run auth/network/router/security regression; inspect body and redaction |
| Final eligibility / start / resume | `FinalAssessmentRepositoryImpl`, Cubit/session: eligibility fields, start, next-question query | NEEDS_VERIFICATION | Existing active-session priority; run recovery tests |
| Final answer idempotency / pronunciation | submit-answer JSON; pronunciation IDs in query, audioFile multipart | NEEDS_VERIFICATION | Preserve stable UUID/reconciliation; compare Placement path too |
| Completion / pending / history | complete → assessmentId → reports/{id}; reports list | NEEDS_VERIFICATION | Existing pending/manual refresh and completion reconciliation |
| Skipped / low-evidence report | `FinalReport`, report page: generic JsonNode display ignores booleans; CEFR displayed unconditionally | PARTIAL | Parse only documented flags, suppress invalid comparisons; unknown nested schema remains unverified |
| Next-roadmap adjustments | repository only sends bodyless POST reports/{id}/next-roadmap | PARTIAL | Add optional targetCefr/dailyStudyMinutes/focusSkills using OpenAPI enums/ranges |
| Generation recovery/errors | Cubit reads report/status/progress, bounds polling; 5103 mapped | NEEDS_VERIFICATION | Check definite rejection vs ambiguous POST; preserve version readiness guard |
| Final notification routing | `NotificationRoute`/mapper omit FINAL_REPORT/FINAL_TEST; FCM discards cold signed-out targets | PARTIAL | Extend existing target parser/navigation; retain final-report intent through login, authenticated API enforces ownership |
| IPA upload | repository/API sends exampleWordId query + audio multipart; validates file existence | PARTIAL | Verify size/format boundary; retain established recorder |
| IPA syllables / phoneme corrections | DTO/entity/result panel omit syllables and correction fields | PARTIAL | Extend nullable model and existing result presentation only |
| IPA stress / Unicode / color | nullable stress already guarded; raw phoneme Unicode and semantic chip | NEEDS_VERIFICATION | Preserve; add degraded payload/layout tests |
| Placement/final detailed pronunciation | `PronunciationScoreResultDto` lacks phonemes/syllables | PARTIAL | Separate detail DTOs from IPA score DTOs; preserve assessment answer-reveal rules |
| Authenticated TTS | authenticated byte endpoint fallback; returned ttsUrl currently goes straight to player without headers | FIX_REQUIRED | Route protected TTS through existing authenticated byte download; no token in URL |
| AI rate limiting | IPA falls through generic ExceptionMapper 429 | PARTIAL | Preserve backend message/retry metadata in IPA context; avoid OTP interpretation |
| Goal enum / otherGoalText | DTO/domain support GENERAL and 200 chars; `GoalSurveyView._submit` omits additional text | PARTIAL | Add optional text for GENERAL only, reuse existing form and validation |
| Backend streak / impacted summaries | Existing account-scoped caches; IPA invalidates history/mastery/detail | NEEDS_VERIFICATION | Check learning completion invalidation; never award client-side |
| Classroom detail / assignments / materials | `ClassroomRepositoryImpl` course lookup, identity/session checks and business errors | NEEDS_VERIFICATION | Existing feature; verify exact paths, pagination and regressions |
| Reading/listening/grammar / billing | Existing modules | NEEDS_VERIFICATION | Regression only; no rebuilding |
| Avatar editing / teacher/admin / redundant history tabs | Profile currently read-only; no requested new admin capabilities | OUT_OF_SCOPE | No new avatar UI or duplicate tabs; authoritative paths users/me, upload-image only |
| Layout/performance/security | Existing design system, scoped state, timers and session revisions | NEEDS_VERIFICATION | Review changed screens at 320px/large text; no scenic Home redesign |
| Production release compile | Existing production flavor/entrypoint | NEEDS_VERIFICATION | Compile actual config without version override; device/store delivery separate |

## Contract discrepancies and missing evidence

- OpenAPI wins over shorthand changelog paths: `/ipa/phonemes/tts/stream`, `/ipa/phonemes/practice`, `/users/me`, `/upload-image` (`data.url`). IPA identifiers are query parameters; final/placement pronunciation uses query IDs and `audioFile`.
- `SyllableScoreDto` includes level/color; `SyllableDetailResult` only syllable/accuracyScore. Do not conflate them.
- `mobile_api.md` and `final_assessment_mobile_guide.md` were not found among supplied files. Flexible report JSON nesting and completion replay semantics need backend examples/confirmation; no invented fields or scores.
- Physical-device/backend OTP delivery, audio acceptance, FCM delivery and Play AAB equivalence require runtime acceptance, regardless of local tests.
