# Today Plan Progress Visibility

User requested consistent progress on daily activity cards, not only roadmap.
The old IN_PROGRESS-only condition hid valid API values for TODO and COMPLETED.

Show the existing progress bar, percentage and available unit counts for TODO,
IN_PROGRESS and completed activities when progressPercent is present/finite.
Completed bars use the existing success color. Do not synthesize missing values,
change backend completion or enable completed actions. Removed/unknown inactive
activities stay without progress. Preserve responsive wrapping and navigation.

Implement the shared visibility condition and add targeted status/data tests.
Format and diff-check only, without tests/analyzer/build per standing request.
No rendered verification or CI pass is claimed.
