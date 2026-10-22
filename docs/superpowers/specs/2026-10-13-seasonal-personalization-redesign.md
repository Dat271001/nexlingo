# Seasonal Personalization Refinement

## Approved Scope

The supplied redesign request approves a bright dedicated learning-space picker,
larger shared Hero preview, seasonal thumbnails/descriptions and explicit applied
state. Work on the current branch without committing or changing learning rules.
This refines the existing Seasonal Home spec; persistence and routes stay intact.

## Journey and Screen Contract

Home palette -> full-screen picker -> swipe or tap a season -> Apply -> Home.
Back discards the draft, including during carousel animation. Home preserves its
scroll position and all plan/stat data. No preview action fetches learning data.

| State | Presentation and action |
| --- | --- |
| Restoring | Stable scene geometry, disabled selection/apply until restored |
| Saved season | Selected thumbnail, checkmark, disabled Already applied action |
| Draft season | Local selection, description, enabled Apply scenery action |
| Saving | Spinner inside Apply, no duplicate selection/write or Back |
| Save failure | Shared error banner, draft retained, Apply available again |
| Success | Persist account preference, return, image-only transition on Home |
| Missing plan | Honest existing plan state; theme selection still works |
| Small/large text | Preview vertically scrolls; selector and action accessible |
| Reduced motion | Immediate selection/image changes; no decorative ticker |

## Visual and Performance Decisions

Reuse the four bundled study-room images. The shared Hero uses the same native
plan composition, with more scenic vertical space in preview, and remains compact
on Home. No invented statistics or UI text baked into images. The dedicated page
uses an intentional light scenic surface even in dark app mode, per the request.
Thumbnail images decode only to their small physical display size; the lazy
carousel decodes only visible/nearby full previews. Home retains the old decoded
scene until the next image is ready, then briefly crossfades just that image.
No blur, continuous animation, new package or global state rebuild.

The existing mascot is a floating front-facing robot, not a seated study-room
pose. Keep these coherent scenes complete without overlaying that unrelated pose.
No suitable installed Superpowers/UI specialist is available; repository design,
component and product rules govern the refinement. No new product unknowns.

## Verification

Update selection assertions to thumbnail semantics; cover applied state, rapid
selection, save failure, Back, reduced motion, image transitions, no API reads,
restoration, account isolation, SafeArea/density and responsive layouts. Inspect
rendered screenshots, run formatter/analyzer and the full suite once at the end.
Physical-device UI/raster frame timings are not measured in this task.
