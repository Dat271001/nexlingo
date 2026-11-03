# End-of-Roadmap Assessment

## Approval And Scope

The attached November 2 task explicitly approves implementation of eligibility,
start/resume, assessment, reports and explicit next-roadmap generation. Use
`D:/api-docs (9).json` as the API contract. No applicable installed Superpowers
or UI specialist skill is available; follow repository product/design rules.

## Journey And Architecture

Home compact entry / Roadmap final milestone -> introduction -> explicit action
-> shared Placement question/recording UI -> completion reconciliation -> report
-> explicit next-roadmap generation -> confirmed new Roadmap. Back preserves
the caller and server session. Direct routes require authentication.

An account-bound FinalAssessmentCubit owns the shared eligibility snapshot.
Feature domain repositories expose Result and existing question entities. A
session adapter reuses PlacementTestBloc and question widgets without invoking
onboarding APIs. Only question mapping and optional view lifecycle hooks change
in Placement; default placement behavior remains unchanged.

## Screen Contract And States

| Surface | Purpose / primary action | Applicable alternatives |
| --- | --- | --- |
| Home entry | Start or resume assessment, after existing priority content | Hidden until verified; version-scoped in-memory Later dismissal; no automatic dialog |
| Roadmap milestone | Open assessment/report | Not eligible hidden; exact FINAL_TEST/FINAL_ASSESSMENT modules are represented by the unified milestone rather than duplicate entries; other unknown module types remain unchanged |
| Introduction | Explain resumability; explicit Start/Continue | Loading, ineligible, request error + page Retry, Back |
| Session | Answer backend question using existing controls | Busy lock, invalid input, audio permission/upload errors, uncertain submission reconciliation, unknown question, Back with confirmation |
| Report | Read server CEFR/feedback; explicitly generate next roadmap | Pending, missing/dynamic fields, unavailable, refresh, generating, failure, next roadmap ready |

Active session takes precedence. Reports must match current roadmapVersion.
Unknown status/version never enables generation. Report status READY alone is
not evidence a newly generated roadmap is ready. Require server generation
readiness and the expected roadmap version. No fabricated scores or progress.

## Recovery And Contract Boundaries

- Resume uses eligibility activeSessionId then GET next-question, never POST start.
- Start checks eligibility again to recover an ambiguous earlier start.
- Keep original answer UUID/payload; uncertain retries reconcile question before
  replay. An advanced/completed server question is adopted without another POST.
- Pronunciation identifiers are query parameters and audioFile is multipart, as
  explicitly documented in Swagger 9 (distinct from the older placement API).
- Complete retry semantics are undocumented: after an uncertain completion only
  reconcile eligibility/reports, do not automatically replay the completion POST.
  Restoring an already-terminal session requires explicit completion intent;
  reconcile existing reports before any first completion attempt in that owner.
- Next-roadmap 5103 means already generated; fetch report/status, never regenerate.
- Opening the current READY report also checks ongoing server generation after
  process restart. READY status alone cannot identify a newly generated roadmap.
- Dynamic report fields have JsonNode schemas. Render supported scalar/list/map
  content conservatively without interpreting scores or readiness from content.
- Poll only visible foreground report generation, respecting retryAfterMs, with
  bounded fallback backoff; report PENDING uses explicit Refresh.
- Logout/account replacement disposes owners; no local progress persistence.
- Home scenic header and roadmap progress calculations remain unchanged.

## Backend Follow-Up

Swagger does not document completion idempotency or a durable completion request
identifier. The client therefore uses read-only reconciliation after an ambiguous
POST within the account owner, and does not automatically re-complete a restored
terminal session. Confirm server replay semantics before enabling automatic
completion replay across process restarts.

Report status is an unrestricted string and the insight fields are JsonNode.
PENDING and READY are the task-confirmed states; unknown statuses remain safe and
refreshable. Concrete insight examples would allow richer localized skill labels
without guessing the nested schema. There are no live backend mutations in tests.

## Verification Plan

API payload/wrapper tests, state priority, resume and uncertain text/audio retries,
completion deduplication, report/version mismatch, generation reconciliation,
account disposal, existing Placement regressions, responsive widget/render review,
formatter/analyzer and production compile where supported. No live user mutations.
