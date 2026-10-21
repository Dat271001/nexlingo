# Learning cards and assignment submission

User-approved scope: compact assignment filters/cards/detail, image-led game
topics with search, neutral vocabulary overview, illustrated Today Plan, and
three separate semantic Home metric cards.

Journey: assignments -> module detail -> existing practice -> refreshed progress
-> submit -> existing report. Catalog search reuses the existing paginated topic
search, including stale response protection. No new learning rules or routes.

Backend correction: the mobile mini-game migration document explicitly states
that vocabulary submission sends an empty body and is enabled by server
`canSubmit` and `available`, except GRADED. It does not require a round ID.
Speaking/pronunciation still submit their result reference. This supersedes the
vocabulary resultRefId assumption in the October 17 follow-up spec/plan.

State coverage: preserve data during refresh; initial skeleton; shared error
banner; empty search; duplicate submission guard; server-rejected missing words;
unavailable and graded states; overdue remains server-owned. Use natural-height
cards, scrolling filters, SafeArea footer and accessible text scaling.

Implementation: shared choice-chip filter matching Dictionary; common assignment
summary and list card; existing network image component; one bundled book image.
Verify relevant repository/cubit/widget tests, scoped analyzer, format, diff and
rendered small/large-text layouts. Do not claim remote CI has run.

## Follow-up: illustrated Home refinement

Approved by the supplied visual references: pale-blue raised Today Plan with
solid primary CTA; keep the title and habit subtitle without an extra headline.
Three equal-width yellow/blue/mint metric cards use flame, lightning and cap
artwork. Retain backend values, loading geometry, completed/empty descriptions,
dark theme contrast and existing navigation. No bird or extra animation.
Bundled flashcards and headphones replace generic books in vocabulary and IPA
surfaces. Decorative assets have fixed dimensions and display-sized decoding.
Verify ready/loading, text scaling, light/dark colors and existing module flows.

## Today Plan detail refinement

Approved follow-up: retain Home copy and card geometry, add a subtle blue-white
gradient. Pin the detail title/date/back control outside the refreshable scroll.
Use vertical activity cards: category/time/artwork, full-width title and reason,
progress and trailing action. Keep completion/overdue/unavailable semantics.
Show one total-time line in the summary using the same precedence as Home:
completed/budget, completed only, budget only, then estimated duration. Budget
and estimate are not interchangeable; do not alter server progress percentages.
Remove the header budget chip and separate estimate/completed lines. Activity
duration remains useful per-task information. Cover unknown durations, refresh,
small/large text, dark theme, pinned header, actions and rendered output.
