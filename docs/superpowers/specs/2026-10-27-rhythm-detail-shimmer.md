# Study Rhythm Detail Shimmer

User requests a loading placeholder that matches the lower day-detail card.
Keep activity entry, ranges, APIs, retained refresh data, errors and navigation
unchanged. Match the ready card's 20dp radius, 16dp inset, previous/next slots,
centered title/date, separator, value/activity, reminder lines and action.
Reuse one existing skeleton animation; no tappable placeholder controls or fake
data. Respect text scaling, light/dark surfaces and reduced-motion behavior.

Implementation: replace only the lower chart skeleton; add cold-to-ready tests
and capture normal/narrow/large-text/dark layouts. Run formatter, scoped analyzer,
Progress widget tests and inspect rendered results. No new product behavior or
material unknown; repository design guidance applies without an available
specialist skill.

Verified: formatter, scoped analyzer and 40 Progress page tests pass. Three
loading-to-ready capture cases pass; reviewed normal and narrow/large-text/dark
renders in `artifacts/ui-review/rhythm-detail-shimmer-2026-10-27`. No device,
full build or remote CI run.
