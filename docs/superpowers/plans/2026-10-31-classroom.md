# Classroom Implementation

1. Done: Add domain entities, repository/use cases, strict response mapping and
   authenticated data source using documented endpoints only.
2. Done: Add session-safe temporary material opening and cleanup.
3. Done: Add paginated classes, class detail tabs, syllabus and materials states/UI;
   compose existing assignments without duplicating exercise engines.
4. Done: Wire Practice, coordinated Home snapshot and COURSE/MATERIAL notifications.
5. Done: Generate DI/localizations, add regression coverage, format/analyze/test,
   inspect rendered fixtures and record remaining backend/device limitations.

## Integration Update (2026-11-01)

Swagger (8) confirms `GET /api/v1/student/courses/{courseId}`. Detail now
uses that endpoint directly, validates the returned ID and does not fall back
to scanning the class list on an access error. Explicit Practice branch initial
location prevents class routes from changing bottom-tab behavior.

Verified: 34 classroom tests, 114 router tests and 363 Home/Practice/notification/
Today Plan/auth-interceptor regression tests pass (511 total). `flutter analyze
lib test` reports no issues; changed Dart files pass formatting and
`git diff --check` passes. Development debug Android manifest merge succeeds. Inspected
rendered syllabus/material fixtures, including 320px width at 2x text scale.
The merged FileProvider exposes only `cache/classroom_materials`, not the app's
entire cache or external storage. Live authenticated backend and physical-device
file viewers remain unverified; no full APK/iOS build was performed.
