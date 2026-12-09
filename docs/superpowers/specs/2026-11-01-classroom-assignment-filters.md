# Classroom Assignment Entry And Filters

## Approved Scope

Move My classes into Practice learning tools and remove the standalone
Assignments shortcut there. Keep assignment routes for notifications, Home and
existing direct links. Use the existing assignment card inside classrooms, with
redundant course name omitted. Replace the status chip row with one compact
anchored dropdown showing the selected status, in both assignment views.

## Contract And States

Practice -> learning tools -> My classes -> class -> Assignments -> exercise or
graded submission. Preserve Back/refresh and all three class tabs. No new routes,
permissions, grading, enrollment or persistence semantics.

Swagger (7) course assignments has no status query. Filter backend submission
status in a domain use case: TODO = no submission, SUBMITTED includes LATE,
GRADED = GRADED; unknown statuses remain visible in All. Preserve course API
access enforcement. Scan subsequent backend pages only until matching items or
the end, retaining the backend cursor for load-more; never report empty based on
one unmatched page. Errors retain the existing banner/retry behavior. Request
epochs prevent stale filters from replacing newer results.

Dropdown uses existing localized labels, bounded scrollable menu, selected
indicator, 48px touch target and text wrapping at large scales. Quiet press
feedback, visible focus and theme tokens. Loading, empty, retry, pagination,
rapid filter changes and navigation remain functional.

No applicable installed Superpowers or UI specialist skill; follow repository
design and architecture. Verify with domain/widget tests, analyzer and rendered
phone/large-text fixtures.
