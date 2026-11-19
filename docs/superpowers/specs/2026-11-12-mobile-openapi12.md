# Mobile OpenAPI 12 Integration

Approved by the user's attached Fast Production prompt. Current branch and all
existing work are retained. Only affected analysis/tests; no build or deployment.
Evidence: D:/api-docs (12).json and the supplied November 10, 11 and 12 change docs.

## Journeys and State Contracts

| Journey / state | Contract |
| --- | --- |
| Home -> course discovery | Generic compact promo, no course fetch blocking Home; BASIC can browse |
| Catalog initial / more / refresh | Paginated backend ordering, local loading, preserve existing items on error |
| Catalog enrollment | Only REQUEST_ENROLLMENT submits; one in-flight request per course including confirmation |
| VIEW_REQUEST | Select matching requestId in existing requests tab; never resubmit |
| UPGRADE_PLAN / NOT_AVAILABLE / unknown CTA | Existing Premium route / disabled action |
| Course detail -> weeks | One student-authorized GET; published weeks only; preserve ordering |
| Self study / not open / assigned | hasAssignment false: no submission; true/null: coming soon; true/id: existing assignment flow |
| Live join / rejoin | Returned meetingUrl only; one call per tap; backend attendance/minutes; refresh weeks |
| Live local timestamps | Explicit Vietnam UTC+7 interpretation, LocalTime object supported; no invented Z |
| Daily goal | Server options, preserve saved legacy value; invalid selection reloads status without resubmission |
| Rewards | Actual endpoint-specific awards; no inferred cumulative delta or fixed speed threshold |
| Personal roadmap | Shared stage title formatter; backend descriptions unchanged; keep API field names |
| Course syllabus | Continue using week labels |
| League | Display backend rules and standings only; keep global WEEKLY wire value |

## Design and Verification

Use current components, theme roles, compact typography, scroll-preserving lists
and shared transient error banners. ui-ux-pro-max Flutter async/navigation advice
supports existing patterns; it does not override backend or product semantics.
Keep current mountain roadmap design. No speculative prices, teacher or images.

Implementation order: course data/UI -> weeks/live -> daily goals/rewards ->
league rules -> personal stage labels -> affected tests/analyzer -> concise report.
Device meeting launch and live backend behavior are manual verification items.
