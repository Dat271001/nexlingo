# Course naming compatibility

Scope: the two student response changes documented in
`mobile_changes_2026-11-27_course_naming.md`. Refresh, ordering and destination
rules continue to follow `adaptive_learning_mobile_guide.md`.

| Surface | Contract |
| --- | --- |
| Course Detail | Keep the existing course visible while refreshing and after transport failures. A denied request must not expose the previous detail. |
| Weekly Curriculum and live sessions | Both use the same published weeks response. Read the nested course ID, fall back to the legacy ID only when null or absent, and reject a foreign course. Preserve order and existing actions. Distinguish a successful empty list from a failed request; allow retry. |
| Home to Today Plan | Keep the existing entry point and shared state. Render recommendation cards on demand in backend order, with stable recommendation IDs. |
| Today Plan to learning activity and back | Both syllabus codes share one localized explanation. Unknown, missing or malformed codes use generic copy without removing the activity. The contextual course ID is not a navigation fallback. Preserve progress and completion; refresh on return without clearing the last plan. |

Audit: the only production reads of the legacy spellings are in
`classroom_mapper.dart` and `adaptive_mapper.dart`. There are no
`class_id` consumers. Domain models use course terminology; the checked
adaptive DTO and English/Vietnamese localizations are generated. No request
serializers, endpoints, router parameters, permissions, HTTP cache or polling
rules change.

Verification: exercise mixed payloads, conflicting week owners, null and future
reasons, both locales, safe navigation, stale-data refresh and access loss.
Run the classroom and adaptive suites, analyzer and development profile APK.
