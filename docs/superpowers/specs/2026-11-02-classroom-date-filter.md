# Classroom Assignment Date Range

User requests one date-range filter beside the status dropdown in Class detail.
Use the deadline already displayed on assignment cards, not creation/submission
dates. Journey: Classes -> Class detail -> Assignments -> select a start/end in
one Material range calendar -> filtered assignments -> existing exercise/result.
Cancel keeps the previous range; clear removes only the date restriction.

Keep both filters on one row, horizontally scrollable at narrow widths/large
text. Retain compact outlines, 48dp hit targets, native calendar localization,
theme colors, selected indication and a clear-date tooltip. The calendar is a
temporary dialog, not an extra application route. Prevent duplicate openings.

Current course API accepts only page/size. Extend the existing domain paging
filter with an optional inclusive calendar deadline range. Match the date
components displayed by roundDate without timezone reinterpretation. Exclude undated assignments only while a range
is selected. Combine date/status restrictions and scan unmatched server pages
until a match or exhaustion; preserve backend page cursors, errors and access
checks. Do not invent query parameters or use only the currently loaded page.
Existing request epochs discard stale results on filter changes.

No persistence, enrollment, permissions, grading or backend changes. Global
assignment UI remains unchanged. Loading/retry/error banners stay shared; empty
filtered results keep both filters and clear available. No new specialist skill
is available; repository design guidance and the requested placement govern.

Verify inclusive/same-day boundaries, null dates, status combinations, paging,
failure/retry, stale reads, picker cancel/reopen/clear and responsive renders.
