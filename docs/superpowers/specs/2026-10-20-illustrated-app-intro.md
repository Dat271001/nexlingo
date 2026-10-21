# Illustrated First-Launch Intro

User approved three supplied visual references. Replace the three local intro
slides only; preserve Welcome, hasSeenAppIntro persistence, immediate Login on
Skip/Finish, and account-setup/notification behavior. No new API or progress claim.

## Screen Contract

Welcome -> Start -> three swipeable slides -> Skip or final Start -> Login.
Previous from slide 1 returns to Welcome without repeating the persistence event.
Keep blue Back/Skip, pinned dot indicator and compact pill Next/Start with arrow.
Large bitmap scene, centered two-tone localized title and concise description.
No text or invented scores baked into the illustrations. White scenic artwork is
presented as an intentional light onboarding canvas even under system dark mode.
Controls stay 48dp or larger; natural-height titles/descriptions scroll separately
from pinned navigation on short viewports/large text. Tablet content stays capped.
Reduced motion uses immediate page changes; busy state locks interactions.

## Assets

Built-in image_gen used; originals retained under the generated_images directory.
Project assets (no external image/network dependency):
- assets/images/onboarding_personalized.png
- assets/images/onboarding_practice.png
- assets/images/onboarding_feedback.png

Prompt set: square polished soft 3D/painterly illustrations with the same young
adult Asian woman, navy hair, blue sweater, natural warm skin, white/powder-blue
background and blue study props; no phone frame, text, numbers, UI, or logos.
1. Pencil and laptop; winding path linking target, skill bars and calendar.
2. Headphones and tablet; book flashcard, friendly robot speech bubble and mic.
3. Pencil and laptop; robot feedback, rising chart/check bars and lightbulb.
Outputs inspected in image tool results for composition and visual consistency.

## Implementation And Verification

Use existing tokens, PageController, callbacks and EN/VI localization. Decode
artwork near display size, preload next artwork with bounded cache dimensions,
and retain a nonblocking asset fallback. Update focused widget tests for assets,
three slides, Back/Skip/Finish, reduced motion, small screens/large text, and the
existing login routing tests remain relevant. Generate localization and format;
honor standing request not to run build/tests/analyzer. No rendered Flutter
verification or CI-pass claim without execution.

Implemented: all three local illustrations, EN/VI two-tone headings, pinned
48dp-or-larger navigation, bounded 1024px image decoding and next-slide warming.
Focused tests now cover distinct artwork, swipe/back behavior, busy controls,
EN/VI portrait/landscape at 2x text, fixed footer position, and dark-mode contrast.
Formatter, localization generation, and scoped diff whitespace check completed.
Build, analyzer, test execution, and rendered Flutter review were not performed.
