# Student Classrooms

## Approved Scope

The user approved integrating classrooms using the current Clean Architecture,
existing UI, classroom_mobile_guide (1).md and api-docs (8).json. No new bottom
tab, enrollment operation, teacher tools, entitlement rules or offline mode.
No suitable installed Superpowers/UI specialist skill is available; use product
documents, DESIGN.md and current components as the review baseline.

## Journey And Screen Contracts

Practice -> My classes -> Class detail (Assignments / Syllabus / Materials).
Home has a compact enrolled-class entry committed with the Home snapshot.
Assignment execution and grading retain their existing routes and repositories.
Syllabus topics open the existing vocabulary topic flow. Material notifications
open the selected material inside its class, with explicit Open action.

| Surface | States and behavior |
| --- | --- |
| Classes | Initial skeleton, paginated list, pull refresh, truthful empty state, banner failure and page retry. No self-join. |
| Detail | GET /student/courses/{courseId} from Swagger (8), validate returned identity. No pagination fallback on 9001/9007/9008/9013; route extras never grant access. |
| Assignments | Existing server state, cards, pagination and result navigation; refresh on return. |
| Syllabus | Lazy pages grouped by week; title, description, scheduled date, material and vocabulary links. No inferred completion or current week. |
| Materials | Server metadata, selected notification target, single-flight authenticated open; no direct fileUrl. |
| Access | Distinguish 9007 membership, 9008 inactive, 9013 plan required. Never equate all 403 with subscription expiry. Clear stale sensitive content on access loss. |
| Navigation | Push detail routes; preserve caller on Back, no intermediate assignments route or tab-root go. |

Use existing primary blue, white surfaces, plain icons, restrained typography,
natural height, readable maximum width and safe scrolling. Test small screens,
large text, long names, loading/empty/failure and notification targeting.

## Architecture And Boundaries

New classroom data source/DTO mapper/repository implement domain contracts;
use cases feed Cubits. App router composes existing assignment presentation.
Do not expand MinigameRepository with courses/materials or migrate all assignment
consumers during this feature. Existing shared Dio owns auth and refresh.
Session revisions reject stale results. Material files are private temporary
files, opened with the OS viewer and purged on session teardown/restoration;
no token is forwarded to an external viewer or redirect.

## Backend Follow-ups

- Student class detail endpoint confirmed in Swagger (8) and integrated directly.
- Swagger plan enum BASIC/PREMIUM/PRO_MAX wins over guide example PRO. Display
  unknown values without granting access.
- Pronunciation assignment refId is exampleWordId, not phonemeId. The entry now
  resolves its actual parent through the existing IPA catalog/detail APIs. A
  direct example lookup including its parent phoneme would avoid this scan.
- Native material rendering depends on an installed compatible viewer. No
  live presentation or public file URL is assumed.

## Verification

Format, regenerate DI/localizations, analyzer, mapper/repository/session tests,
list/Cubit tests, notifications and Home regression tests, layout tests and
rendered fixture review where available. Live backend/device verification must
be reported separately from fixtures.

Completed verification and device/backend limitations are recorded in the
[implementation plan](../plans/2026-10-31-classroom.md#integration-update-2026-11-01).
