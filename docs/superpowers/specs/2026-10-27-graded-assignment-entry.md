# Graded Assignment Entry

User-approved change: tapping a graded assignment in the assignment list opens
its existing submission report directly. Rename the report and its entry labels
to "Ket qua cham" in Vietnamese and "Grading results" in English.

## Contract

- Only backend `submissionStatus == GRADED` selects the submission route.
- Other statuses retain assignment details and existing submission permissions.
- Both all-course and course-filtered lists share the card behavior.
- Report loading, missing submission, retry, teacher feedback and audio remain
  unchanged. Never infer a grade or new permissions from client state.
- Back returns directly to the retained list and refreshes its current filter.
- No UI redesign; existing report layout and localized AppBar remain in use.

## Plan

1. Branch the list's existing push destination by server status.
2. Update ARB copy and regenerate localization.
3. Test graded/ungraded module destinations, list Back/filter retention and the
   renamed report. Format, scoped analyzer and existing report tests.
