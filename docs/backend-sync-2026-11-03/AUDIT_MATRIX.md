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
| Final answer idempotency / pronunciation | Final has query IDs + audioFile; `OnboardingApi.submitPronunciationAnswer` still sends IDs as multipart fields | FIX_REQUIRED | Change Placement IDs to OpenAPI 10 query; preserve UUID and final lifecycle |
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

## Completed local verification

The table above retains baseline classifications. The outcomes below describe the final implementation; a local pass does not claim deployed-backend acceptance. **R** denotes `artifacts/backend-sync-regression.log`: 1,445 passing tests across authentication, network, final assessment, notifications, pronunciation, onboarding, Placement, goals, classroom, skill practice, progress, premium, notification scope and router. UI/extra regression results are recorded in [IMPLEMENTATION_REPORT.md](IMPLEMENTATION_REPORT.md).

| Independently verified requirement | Final outcome / actual contract | Evidence |
| --- | --- | --- |
| Anonymous registration challenge | VERIFIED_NO_CHANGE: POST auth/register returns normalized email/timing; existing form retention preserved | Authentication API/Bloc/widgets, R |
| Automatic login after verify | FIX_REQUIRED resolved: POST auth/register/verify AuthResponse now goes through guarded `_authenticate`, stores tokens/snapshot, notifies SessionBloc | Repository/Bloc/router tests, R; explicit user confirmation |
| Resend request and duplicate lock | VERIFIED_NO_CHANGE: POST register/resend-otp email query; existing droppable events/shared OTP retained | R |
| Email error codes and rate metadata | PARTIAL resolved: typed recovery for 1006, 1012–1017, 2002/2003; JSON retryAfterSeconds fallback; expired registration returns to form | Auth recovery tests, R |
| OTP input/timer | PARTIAL resolved: reused paste/autofill/numeric shared input, added visible resend countdown | R; Vietnamese 320px/2x rendered review |
| Password reset contract/grant | VERIFIED_NO_CHANGE: forgot-password query → verify-reset-otp JSON → reset-password JSON; existing password rules and in-memory grant | R |
| Revoked reset grant / login email | PARTIAL resolved: 1006 invalidates grant; verified email returns to Login | R and focused router tests |
| Refresh/logout body, Google OAuth, guards | VERIFIED_NO_CHANGE: JSON refreshToken, existing Authorization, coordinated refresh, generation/revision guards and redirects | Authentication/network/router regression R |
| Final eligibility, explicit start, resume | VERIFIED_NO_CHANGE: existing documented eligibility fields, active-session priority, explicit POST start, next-question rehydration | Final session/Cubit/router tests R |
| Stable answer UUID / duplicate prevention | VERIFIED_NO_CHANGE: same logical answer retains submissionId; uncertain response reconciles rather than blind replay | R |
| Final pronunciation request | VERIFIED_NO_CHANGE: query sessionId/questionId/submissionId and multipart audioFile | Final repository tests R |
| Placement pronunciation request | FIX_REQUIRED resolved: IDs changed from multipart scalars to OpenAPI query parameters, audioFile retained | `onboarding_api_test.dart`, R |
| Complete and pending report | VERIFIED_NO_CHANGE: complete → assessmentId → reports/{id}; existing pending/manual refresh and uncertainty recovery | R |
| Skipped / placementSkipped | PARTIAL resolved: typed flags, explanation, invalid CEFR comparison suppressed | Repository tests R; additional report-page widget tests |
| Per-skill evidence | PARTIAL resolved: documented inTest=false suppresses scores; lowEvidence shown separately | `next_roadmap_options_test.dart`, R |
| Flexible report JSON nesting | NEEDS_VERIFICATION: guide/backend samples absent; existing defensive rendering retained, no guessed nested schema | Null/malformed helper tests pass; no claim of live payload equivalence |
| Next-roadmap optional settings | PARTIAL resolved: optional targetCefr, dailyStudyMinutes 5–120, documented focusSkills; known achieved CEFR lower bound; explicit submit/cancel | Request/Cubit/dialog tests R; 320px/1.6 EN/VI render |
| Definite rejection recovery | PARTIAL resolved: 4000/4001/5104 allow corrected explicit submission | Repository/Cubit tests R |
| Single generation and readiness | VERIFIED_NO_CHANGE: existing 5103/uncertain POST reconciliation, bounded status polling/server intervals/version guards | R |
| Report history | OUT_OF_SCOPE: reports() exists; current Progress history is a daily learning timeline, not a report-history screen | No duplicate tabs or optional student/history UI added |
| Assessment entry / scenic Home | VERIFIED_NO_CHANGE: existing contextual entry and presentation-only dismissal preserved | R and Home/layout regression; no header changes |
| FINAL_REPORT and FINAL_TEST | PARTIAL resolved: parser/navigation supports positive assessmentId and eligibility target | Notification target tests R |
| Cold-start/login/deduplication | PARTIAL resolved: retains final intent through login; authenticated report fetch enforces ownership; account replacement clears pending intent | FCM/scope tests R |
| IPA endpoint/parts | VERIFIED_NO_CHANGE: POST ipa/phonemes/practice?exampleWordId with multipart audio | API contract tests R |
| IPA upload boundary | PARTIAL resolved: actual nonzero file size <=5 MiB and WAV/WEBM/OGG validated before upload | Repository tests R |
| IPA syllables/phoneme corrections | PARTIAL resolved: nullable score levels, syllables, expected/recognized phonemes and hints mapped into existing result panel | DTO/repository/widget tests R and renders |
| Separate assessment detail DTOs | PARTIAL resolved: PronunciationScoreResult uses PhonemeDetailResult/SyllableDetailResult, not IPA score DTOs | DTO tests R; reveal behavior preserved |
| Stress, Unicode, semantic color | VERIFIED_NO_CHANGE: null stress omitted, raw Unicode preserved, unknown color tolerated | R; test-font glyph limitation documented separately |
| Protected TTS | FIX_REQUIRED resolved: canonical stream URLs use authenticated Dio bytes/temp file, current Bearer header, session revision guards/cleanup | API/repository/player tests R; no token in URL |
| AI rate limits | PARTIAL resolved: IPA-specific backend message and retry seconds; no global OTP reinterpretation | Repository tests R; existing submit lock preserved |
| Goal enums | VERIFIED_NO_CHANGE: COMMUNICATION/WORK/TRAVEL/EXAM/GENERAL | Existing domain/DTO tests R |
| Other goal text | PARTIAL resolved: GENERAL-only optional max-200 text, trimmed/empty omitted, hidden value not sent after switching goal | Goal widget tests R |
| Backend streak / XP | VERIFIED_NO_CHANGE: existing summary mappers and skill-completion invalidation; no local progression awards | Progress/skill-practice tests R |
| IPA summary freshness | PARTIAL resolved: accepted practice invalidates stats/summary/learningProgress through existing SwrCache | Repository regression R; cache failure cannot turn accepted submission into retry |
| Classroom detail/pagination/access | VERIFIED_NO_CHANGE: existing student/courses/{id}, assignments/materials/submissions and scoped errors | Classroom regression R |
| Reading/listening/grammar and billing | VERIFIED_NO_CHANGE locally: existing final-submit/backend grading and premium behavior preserved | Skill-practice/Placement/premium regression R; live purchase acceptance separate |
| Avatar/admin/teacher scope | OUT_OF_SCOPE: profile read-only; no fake upload path or unrelated controls added | Authoritative paths users/me and upload-image returning data.url recorded |
| Layout/performance | Changed OTP/dialog/IPA surfaces reviewed; scoped state/controllers and existing playback lifecycle reused | No FPS or physical-device performance claim; final evidence in implementation report |
| Production compile / bundle integrity | Verified locally: production AAB build exit 0; bundletool 1.18.3 validation exit 0; unchanged app.nexlingo version 1.0.0+1 | Final artifact/source SHA and exact commands in implementation report |
| Live backend/device acceptance | NEEDS_VERIFICATION: OTP delivery/revocation, audio acceptance/token expiry, FCM delivery/forbidden reports, completion replay/5101, Billing and AAB-vs-APK equivalence | Local unit/widget/contract tests cannot prove these external behaviors |

## Contract discrepancies and missing evidence

- OpenAPI wins over shorthand changelog paths: `/ipa/phonemes/tts/stream`, `/ipa/phonemes/practice`, `/users/me`, `/upload-image` (`data.url`). IPA identifiers are query parameters; final/placement pronunciation uses query IDs and `audioFile`.
- `SyllableScoreDto` includes level/color; `SyllableDetailResult` only syllable/accuracyScore. Do not conflate them.
- `mobile_api.md` and `final_assessment_mobile_guide.md` were not found among supplied files. Flexible report JSON nesting and completion replay semantics need backend examples/confirmation; no invented fields or scores.
- Physical-device/backend OTP delivery, audio acceptance, FCM delivery and Play AAB equivalence require runtime acceptance, regardless of local tests.
