# Home controls and metrics polish

Approved by the user's four explicit requests. Presentation only, current branch;
retain the unrelated Premium edits. No new product behavior or APIs.

Home keeps existing navigation, unread badge, cached stats, loading dimensions,
scroll and dark/large-text layouts. Bell uses a white circular surface and the PRO
foreground color. Metrics use the normal surface with warning/primary/success
icon accents, neutral values and dividers. Today Plan uses the Vocabulary compact
button geometry and padded 48dp hit target. Personalization still saves once,
returns on success silently, and shows the existing error banner on save failure.

Plan: inspect existing components/tests; apply the four scoped edits; update
regressions; format, scoped analyze/tests and rendered Home review. No build,
commit or push. Repository design rules used; no applicable installed specialist.

## Verified

- Implemented all four edits; save-failure feedback/navigation/data unchanged.
- 157 tests pass across Home, personalization and Today Plan widget files.
- Scoped analyzer: no issues; formatter and `git diff --check` pass.
- Reviewed Home/metrics captures at 360/390dp and 320dp with 2x text in
  `build/home-small-polish-review`; existing responsive stacking remains intact.
- No build/device run, full suite, commit, push or remote CI execution.

Follow-up: bell painted surface is 36x36dp, matching the PRO button height, with
the standard padded touch target retained. Added rendered Material geometry
assertions for equal height/center and reviewed `home-bell-compact.png`.
Targeted header regression passes.

Personalization title follow-up: center the title with symmetric toolbar space,
retain the shared AppBar typography and neutral surface. Measure wrapping with
both toolbar sides reserved so large text stays readable. No changes to preview,
apply, back or persistence. Extend responsive tests for centering and typography.
Verified: all 12 personalization tests pass, scoped analyzer is clean, and
rendered title reviewed at 390dp/1x and 320dp/2x text scale.
