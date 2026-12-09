# Direct Exercise Loading Title

The user requests opening Reading directly without flashing the catalog title.
The current attempt route already opens directly, but labels initial loading
as the catalog. Carry the known skill from catalog, assignment and replay links
as a presentation hint; render its localized title from the first frame.

Backend attempt skill overrides the hint once loaded. Unknown/missing hints use
the generic Practice title, not a catalog or guessed skill. Preserve loading,
retry, drafts, submission, audio, assignment identities and Back. No extra API
request, new business behavior or backend contract.

Plan: update route hint/callers and loading title, add delayed-response tests
for all three skills and backend override, then format/analyze/test.
