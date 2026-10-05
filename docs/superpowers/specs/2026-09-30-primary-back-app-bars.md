# Primary Back App Bars

Approved by the user's quick visual-change request; no tests or analyzer runs.

## Screen Contract

AppBars with an explicit Back/close action or Flutter's implied route-dismiss
button use primary/onPrimary, centered 18px semibold title and matching status
bar contrast. Existing tab roots and setup bars without a Back action retain
their current styling. Do not add Back buttons, change callbacks, intercept
PopScope, alter navigation or change page bodies.

## Implementation

Use one shared AppBar factory and migrate existing Material AppBars. Preserve
actions and custom sizes. Balance the trailing space on bars without actions;
keep games' accessible multi-line height measurement in sync with title style.
The dynamic Speaking title inherits foreground styling and truncates to a single
toolbar line. Theme primary/onPrimary maintains dark-mode contrast.

Format and inspect the migration and whitespace only. No test, analyzer, build
or rendered/device UI verification is performed for this quick change.
