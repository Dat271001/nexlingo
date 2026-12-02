# Home suggestion slider

Approved by the user's request: align the active suggestion to the leading edge,
show only the next card at the trailing edge, and auto-advance after a few seconds.
Keep the existing three banners, artwork, routes, height treatment and loop.

## Screen contract and implementation

- Home -> suggestion -> existing learning route -> Back retains selection.
- Remove centered page padding; retain a 12px trailing gap between banners.
  Follow-up: align the leading viewport with the heading's content inset,
  including SafeArea and centered wide-screen content. Preserve card widths;
  only the next card peeks on the trailing side.
- Advance every five idle seconds with a short native page animation.
- Pause on touch, inactive app, disabled shell tickers, open destinations,
  reduced motion and screen-reader navigation; do not advance offscreen content.
- Manual swipes restart the interval. Dispose the timer with the widget.
- No new APIs, data states, dependencies or learning behavior.

Validation: focused widget tests for edge geometry, looping, automatic advance,
touch/lifecycle/reduced-motion behavior, then pinned FVM formatting and analysis.
No screenshots or device profiling requested for this small update.

Verified: six focused autoplay/geometry/accessibility tests and four existing
Home carousel regressions passed via FVM, including large text, dark mode and
tablet width. Corrected the existing test helper's banner order to match the
actual carousel now that the previous card is no longer visible.
