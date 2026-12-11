# Bottom bar and catalog spacing correction

Approved scope: center iOS tab content inside the pill without moving its bottom
edge; reduce excessive course discovery whitespace while keeping cards equal.

- Keep the existing outer safe-area positioning and 48dp tab targets; use equal
  inner vertical padding so the indicator and icon/label groups are centered.
- Keep the catalog journey and backend CTA unchanged. Reduce cover height,
  reserve one title line with ellipsis, one teacher line and one metadata row.
  Show non-enrollment CTA labels in the metadata row without a separate empty
  footer slot, keeping the cards compact and equal in height.
  Descriptions appear only in course detail, as requested in the follow-up.
  All text slots follow accessibility scaling. Full content stays available
  through the existing course detail route.
- Reuse existing colors, radii, typography, cards and loading/disabled states.
- Verify geometry, equal heights, large text, tap/scroll behavior, formatting and
  analyzer with existing tests. The supplied device screenshots establish the
  defects; no new device screenshots or iOS runtime claims.

Implementation plan: adjust the two existing widgets, strengthen their regression
tests, run scoped tests and analyzer. No API, navigation, dependency or deployment
changes; no material business unknowns.
