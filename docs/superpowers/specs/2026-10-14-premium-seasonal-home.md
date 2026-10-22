# Premium Seasonal Home

## Approved Scope

The user's new prompt supersedes previous static-art and 24-48 dp overlap rules.
Replace all four scene assets with a consistent photorealistic study room,
raise the plan, use one full-width learning CTA, add restrained outdoor ambience.
Do not change statistics, lower Home, greeting/actions, persistence, routes,
backend data or production configuration. Current dirty work is retained.
No applicable UI/Superpowers specialist skill is available; repository product,
design and component guidance apply. The imagegen skill provides the artwork.

## Journey and Contract

Home and the existing four-season picker retain Apply-only persistence and Back
cancellation. Returning preserves scroll and plan data; no new API calls.
The plan stays in normal flow with its existing 24 dp surface. Its top moves up
by reducing the scenic spacer; only the background extends behind it by a
responsive 64-96 dp. No translated card or layout gap. A static short fade
joins the page surface. Existing status-specific review/view/retry actions stay;
ready/in-progress labels become Start learning/Continue learning.

## Artwork and Ambience

Built-in image generation creates Summer; three image edits retain its camera,
room, two window panes and objects while changing outdoor season/light. No extra
foreground table, UI or text. Save real project assets, document prompts/source.
Bound decode dimensions and retain the current image until the next is ready.

One small repaint-isolated CustomPainter owns at most ten outdoor marks:
Spring petals, Summer faint clouds, Autumn leaves, Winter snow. It clips to
conservative glass regions of the actual image after the same cover transform,
and to the layout spacer between identity/actions and palette. No particles on
the mullion, desk, text, controls or card. Match the displayed image while decode
is pending. No blur, shader, saveLayer, third-party animation or whole-page tick.

The controller runs only with visible viewport intersection, current route,
enabled TickerMode, active app, enabled animations and no memory-pressure signal.
Scrolling checks visibility without rebuilding on every pixel. Stop and dispose
listeners/controller correctly. Reduced motion, memory pressure and unsupported
art use the static image. Preview follows the same rules for its visible page.

## States and Verification

First load, stale refresh, success, failure, empty/complete plans and CTA routes
remain unchanged. Test narrow/large text/safe insets, all seasons, direct hit
targets, positive 64-96 overlap, full-width CTA and stable lower-section spacing.
Test animation movement, clipping, offscreen/tab/route/app pauses, reduced motion,
memory pressure, delayed images and disposal. Inspect real rendered captures.
Run formatter, analyzer, focused tests, then the full suite once, and diff check.
Do not claim FPS without profiling. No device/build/commit/push/branch change.
