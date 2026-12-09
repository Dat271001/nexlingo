# Notification Targets And Compact Controls

## Approved Scope

The user requests the updated notification target contract, plain blue icons in
Skills overview practice/report links, and bounded Grammar dropdowns. Read the
October 24 mobile notification guide and current OpenAPI. Backend identities and
authorization remain authoritative; no new learning or submission rules.

## Journey And States

| Surface | Contract |
| --- | --- |
| Inbox tap | Start mark-read in the background; open the validated assignment immediately, including on PATCH failure. Back returns to inbox. Prevent duplicate navigation. |
| Assignment | Preserve courseId + assignmentId; existing entry resolves the module and its supported exercise/submission flow. Missing/deleted assignments use existing error/retry handling. |
| Push | Parse JSON target, deduplicate eventId, refresh authenticated inbox/count. Preserve auth/onboarding and account-switch guards. |
| Targets | ASSIGNMENT, ROADMAP, TODAY_PLAN, SUBSCRIPTION use existing routes. COURSE retains the existing course-filtered assignment destination. MATERIAL has no mobile screen in this repo; do not invent one or open unrelated content. Teacher-only, unknown and malformed targets have no detail navigation. Legacy URLs are accepted only when no new target contract is present. |
| Skills overview | Same links and labels, one primary-blue icon without background. Trend colors remain semantic green/red. |
| Grammar | Two existing selectors; menu below anchor, matching width, surface background, selected blue highlight, bounded scrollable height. Large text stacks fields. Preserve reset, filtering, dismiss and loading behavior. |

No suitable installed Superpowers/UI specialist skill is available. Follow repo
product principles and existing theme/component tokens. Verify format, analyzer,
focused tests and rendered phone/large-text controls. Live FCM delivery requires
a configured device; automated tests cover mapping, buffering and navigation.
