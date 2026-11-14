# NexLingo Mobile — Fast Production Course Integration Report

**Date:** 2026-11-09  
**Branch:** `feat/progress-premium-wow-redesign` (uncommitted working changes preserved)  
**Scope:** Backend Course Changes (`2026-11-07` to `2026-11-09`) into NexLingo Flutter Mobile

---

## 1. Implemented Features Summary

### 1.1 Home Screen — Compact Promotional Banner
- Removed the prominent **"Lớp học của tôi"** list section and the eager `/api/v1/student/courses` request from Home.
- Replaced with a compact, restrained **NexLingo Premium Blue** promotional banner (`lib/features/classroom/presentation/widgets/home_classrooms.dart`):
  - **Title:** `Khám phá các khóa học` (`#172554` Navy)
  - **Subtitle:** `Học cùng giáo viên, luyện tập theo lộ trình và phát triển kỹ năng mỗi tuần.`
  - **CTA:** `Khám phá ngay` (`#2E70DA` Signature Blue pill button) → Navigates to `/classrooms`
  - **Layout:** Clean white surface (`#FFFFFF`), subtle `#DBEAFE` border, text-left and restrained illustration badge-right.
- Preserved the existing scenic Home header and all personalized learning sections untouched.
- For `BASIC` accounts where `/student/courses/available` returns `[]` or requires a paid plan, no fake courses are fabricated; the upgrade CTA (`Nâng cấp gói học` → `/subscription`) is surfaced in the Course Discovery tab.

### 1.2 Terminology Standardization (`"Khóa học"`)
- Updated learner-facing strings in `lib/l10n/arb/app_vi.arb` and `lib/l10n/arb/app_en.arb` (and regenerated `lib/l10n/generated/*`) to consistently use **"Khóa học"**:
  - `Khóa học của tôi`
  - `Chi tiết khóa học`
  - `Khám phá khóa học`
  - `Đăng ký khóa học`
  - `Lộ trình khóa học`
  - `Bài tập khóa học`
  - `Nhận xét từ giáo viên`
  - `Bảng xếp hạng`

### 1.3 Course Discovery, My Courses & Enrollment Requests
- Updated `ClassroomsPage` (`lib/features/classroom/presentation/pages/classroom_pages.dart`) into a 3-tab hub:
  1. **Khóa học đang tham gia** (`GET /api/v1/student/courses`) — supports active (`IN_PROGRESS`) and ended (`ENDED` / Alumni) courses.
  2. **Khám phá khóa học** (`GET /api/v1/student/courses/available`) — displays available courses, remaining slots (`availableSlots / maxStudents`), enrollment window, current request badge (`Chờ duyệt`, `Danh sách chờ`, `Đã duyệt`, `Từ chối`, `Đã hủy`), and action button (`Đăng ký khóa học` / `Vào danh sách chờ` / `Hủy yêu cầu`).
  3. **Yêu cầu đã gửi** (`GET /api/v1/student/enrollment-requests`) — lists submitted enrollment requests with teacher response, review timestamp, and cancellation action (`DELETE /api/v1/student/enrollment-requests/{requestId}`) for `PENDING` and `WAITLISTED` requests.

### 1.4 Course Detail, Weekly Roadmap, Live Sessions, Leaderboard, Teacher Reviews & Alumni Mode
- Updated `ClassroomDetailPage` (`lib/features/classroom/presentation/pages/classroom_pages.dart`):
  - **Alumni Mode (`status == 'ENDED'`)**: Allows opening ended courses in read-only review mode (`ClassroomRepositoryImpl.course`), displays the Alumni banner (`Khóa học đã kết thúc — Chế độ xem lại (Alumni)`), and disables live-join / extension submission actions.
  - **5 Course Tabs**:
    1. **Bài tập**: Course assignments with effective deadlines, extension status badges, and extension request flow.
    2. **Lộ trình khóa học**: Weekly curriculum (`GET /api/v1/student/courses/{courseId}/weeks/details` with automatic fallback to `GET /syllabus`) showing week title, goal, date range, teacher notes, daily activities (`Vocabulary`, `Grammar`, `Listening`, `Speaking`, `Pronunciation`, `Assignment`, `Material`, `Live Session`), study duration (`studyMinutes`), attendance badge (`Có mặt`, `Vào muộn`), and `Tham gia buổi học` (`POST /api/v1/student/courses/{courseId}/weeks/{weekId}/activities/{activityId}/join-live`).
    3. **Tài liệu**: Course materials with preview/download.
    4. **Bảng xếp hạng**: Course leaderboard (`GET /api/v1/student/courses/{courseId}/leaderboard?scope=COURSE|WEEK`) with `Toàn khóa` / `Theo tuần` toggle, current learner rank card, and ranked entries (points, completed lessons, streak).
    5. **Nhận xét từ giáo viên**: Teacher evaluations (`GET /api/v1/student/courses/{courseId}/reviews`) showing period badge (`Nhận xét tuần` / `Tổng kết khóa`), rating, comment, and progress snapshot (`progressPercent`, `attendanceCount`, `studyMinutes`).

### 1.5 Assignments & Personal Extension Requests
- Extended `WordAssignment` and `WordAssignmentMapper` (`lib/features/vocabulary/`) with:
  - `effectiveDeadlineAt` (prioritized over `deadlineAt` when present)
  - `extension` (`AssignmentExtensionInfo`: `status`, `requestedDeadline`, `reason`)
  - `late` submission flag (`WordSubmissionResult.late`)
- Updated `AssignmentRuleStrip` and `WordAssignmentDetailPage` to display extension status badges (`Đang chờ duyệt gia hạn`, `Đã duyệt gia hạn`, `Từ chối gia hạn`) and a bottom-sheet flow to submit `POST /api/v1/student/courses/{courseId}/assignments/{assignmentId}/extension`.

### 1.6 Notification Routing & Error Code Mapping
- Added `NotificationDestination.availableCourses` (`AVAILABLE_COURSES`) in `lib/features/notifications/` routing directly to `/classrooms`.
- Mapped backend business error codes `9407`, `9409`, `9410`, `9411`, `9413`, `9414`, `9415`, `9416` to clear Vietnamese/English user messages in `classroomError`.

---

## 2. Main Files Changed

| Area | Files Modified |
| --- | --- |
| **Localization** | `lib/l10n/arb/app_vi.arb`, `lib/l10n/arb/app_en.arb`, `lib/l10n/generated/app_localizations*.dart` |
| **Home Promo Banner & Router** | `lib/features/classroom/presentation/widgets/home_classrooms.dart`, `lib/features/home/presentation/home_page.dart`, `lib/app/router/app_router.dart`, `lib/app/router/classroom_routes.dart` |
| **Classroom Domain** | `lib/features/classroom/domain/entities/classroom.dart`, `lib/features/classroom/domain/repositories/classroom_repository.dart`, `lib/features/classroom/domain/use_cases/classroom_use_cases.dart` |
| **Classroom Data** | `lib/features/classroom/data/data_sources/classroom_remote_data_source.dart`, `lib/features/classroom/data/dto/classroom_mapper.dart`, `lib/features/classroom/data/repositories/classroom_repository_impl.dart` |
| **Classroom Presentation** | `lib/features/classroom/presentation/widgets/classroom_widgets.dart`, `lib/features/classroom/presentation/pages/classroom_pages.dart` |
| **Vocabulary Assignments** | `lib/features/vocabulary/domain/entities/word_assignment.dart`, `lib/features/vocabulary/data/word_assignment_mapper.dart`, `lib/features/vocabulary/presentation/widgets/assignment_summary.dart`, `lib/features/vocabulary/presentation/pages/round_catalog_pages.dart` |
| **Notifications** | `lib/features/notifications/domain/notification_target.dart`, `lib/features/notifications/data/notification_target_mapper.dart`, `lib/features/notifications/presentation/notification_navigation.dart` |
| **Tests** | `test/features/classroom/classroom_fixtures.dart`, `test/features/classroom/home_classrooms_test.dart`, `test/features/classroom/classroom_pages_test.dart`, `test/features/classroom/classroom_repository_test.dart`, `test/features/home/presentation/home_page_test.dart`, `test/features/notifications/notification_target_test.dart` |

---

## 3. API Integration Status

| Endpoint | Method | Mobile Status | Notes |
| --- | --- | --- | --- |
| `/api/v1/student/courses` | `GET` | Integrated | Parses `status` (`IN_PROGRESS`, `ENDED`), `maxStudents`, `enrollmentOpenAt`, `enrollmentCloseAt` |
| `/api/v1/student/courses/available` | `GET` | Integrated | Supports empty `[]` for BASIC / no-course state, `canRequest`, `hasCapacity`, `myRequestStatus`, `myRequestId` |
| `/api/v1/student/enrollment-requests` | `GET` | Integrated | Lists `PENDING`, `WAITLISTED`, `APPROVED`, `REJECTED`, `CANCELLED` requests |
| `/api/v1/student/courses/{courseId}/enrollment-requests` | `POST` | Integrated | Sends `{ "note": "..." }` when note is provided |
| `/api/v1/student/enrollment-requests/{requestId}` | `DELETE` | Integrated | Cancels `PENDING` or `WAITLISTED` requests; tolerates `data: null` |
| `/api/v1/student/courses/{courseId}/weeks/details` | `GET` | Integrated | Falls back to `/syllabus` if endpoint returns empty |
| `/api/v1/student/courses/{courseId}/weeks/{weekId}/activities/{activityId}/join-live` | `POST` | Integrated | Records attendance and opens returned `meetUrl` |
| `/api/v1/student/courses/{courseId}/leaderboard` | `GET` | Integrated | Supports `scope=COURSE` and `scope=WEEK` |
| `/api/v1/student/courses/{courseId}/reviews` | `GET` | Integrated | Parses teacher evaluations (`WEEK`/`WEEKLY`, `COURSE`/`FINAL`) |
| `/api/v1/student/courses/{courseId}/assignments` | `GET` | Integrated | Parses `effectiveDeadlineAt` and `extension` object |
| `/api/v1/student/courses/{courseId}/assignments/{assignmentId}/extension` | `POST` | Integrated | Submits `{ "requestedDeadline": "...", "reason": "..." }` |

---

## 4. Backend Discrepancies & Defensive Handling (`BLOCKED_BY_BACKEND`)

In accordance with `NexLingo_Backend_Course_Change_Request_2026-11-09.md`, the mobile mapper (`ClassroomMapper`, `WordAssignmentMapper`) implements tolerant parsing marked with `// BLOCKED_BY_BACKEND:` comments:

1. **`BE-01` (Waitlist & Cancellation Consistency)**:
   - Mobile uses `course.canRequest` as the primary gate so full courses (`hasCapacity == false`, `canRequest == true`) can still submit a waitlist request (`Vào danh sách chờ`).
   - Mobile allows cancelling both `PENDING` and `WAITLISTED` requests when `requestId` is present.
2. **`BE-02` (`weeks/details` Schema Drift between OpenAPI and Change Docs)**:
   - Mobile accepts both `courseId` and legacy `classId`, both `goal` and `focusArea`, both `note` and `description`, both `hasAssignment` and `assignmentId != null`, and both `effectiveDeadlineAt` and `customDeadlineAt`.
   - Mobile accepts both `ATTENDED` and `ON_TIME` for on-time live session attendance.
3. **`BE-03` (Status & Enum Naming Variants)**:
   - `CourseReview.periodType` accepts both `WEEK` and `WEEKLY` (and `COURSE` / `FINAL`).
   - `AssignmentExtensionInfo.status` accepts both `REQUESTED` and `PENDING` as pending extension states.
   - `DELETE /api/v1/student/enrollment-requests/{requestId}` tolerates `data: null` or a JSON object payload.

---

## 5. Verification & Targeted Test Results

- **Static Analysis (`fvm dart analyze`)**: `0` issues (`No issues found!`) across `lib/features/classroom`, `lib/features/home`, `lib/features/vocabulary`, `lib/features/notifications`, `lib/app/router`, `test/features/classroom`, and `test/features/notifications`.
- **Targeted Unit & Widget Tests (`225/225 passed`)**:
  - `test/features/classroom/classroom_repository_test.dart` (`16/16 passed`)
  - `test/features/classroom/classroom_cubit_test.dart` (`3/3 passed`)
  - `test/features/classroom/home_classrooms_test.dart` (`16/16 passed`)
  - `test/features/classroom/classroom_pages_test.dart` (`18/18 passed`)
  - `test/features/notifications/notification_target_test.dart` (`8/8 passed`)
  - `test/features/home/presentation/home_page_test.dart` (`164/164 passed`)

---

## 6. Remaining Manual Device Testing Checklist

1. Verify live Google Meet / Zoom external URL launch via `join-live` on physical Android/iOS devices.
2. Verify push notification tap handling when receiving a live FCM payload with `type: AVAILABLE_COURSES` or `destination: AVAILABLE_COURSES`.
3. Verify end-to-end waitlist promotion notification and automatic transition from `WAITLISTED` to `APPROVED` once backend deployment completes `BE-01`–`BE-03`.

