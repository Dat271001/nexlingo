# Home Study Artwork

## User-Approved Refinement

Generate a study-themed background for the Home daily plan entry and consider
existing image assets for streak/minutes with numbers horizontally aligned.
Keep all API data, snapshot loading, copy, routes and action states unchanged.
No business unknowns. Existing repository design tokens govern this refinement.

## Implementation

- Use a quiet study nook background with books integrated into the upper right;
  remove the separate floating books image. Keep text in the left 68 percent.
- Fit background to width so large text does not zoom/crop artwork into the copy.
  The surface fills any remaining height; dark mode reduces artwork opacity.
- Reuse streak_flame.png; generate a stopwatch for minutes rather than reuse XP
  lightning, which would imply a different metric. Both share LearningArt's
  stable 36dp footprint and display-sized decoding, with values alongside.
- Keep loading placeholders/unknown values and metric labels intact. No motion
  or blur added. Card height adapts to text; no hidden labels or truncation.

Follow-up: reduce the plan action's visual minimum from 36dp to 32dp while
preserving its padded 48dp touch target. Center each metric's artwork/value
group and label, use loose flex for long values, and reduce vertical padding
from 12dp to 8dp. Shared header button sizing remains unchanged.

## Assets and Generation

Built-in image_gen used; outputs inspected before integration. Existing flame
was also inspected. No rendered app review, tests, analyzer or builds run.
Scoped formatter/diff checks and affected layout assertions are updated.

Saved assets:
- assets/images/home_study_nook.png
- assets/images/study_stopwatch.png

### Background Prompt

Use case: stylized-concept. Create a production raster background asset for
NexLingo mobile English-learning daily plan card. Wide landscape 3:2 composition.
Premium softly illustrated 3D study nook with tangible depth, crisp edges, subtle
soft shadows, clean pearl white and very pale ice blue background. All objects
confined to the upper-right quarter: a small open book with blue cover resting
on one mint-green closed book, a slender blue pencil, a tiny pale aqua desk
surface receding in perspective. Subject is small, refined, not a giant icon.
Left 65 percent and bottom 35 percent nearly empty light pearl-blue for dark navy
UI text, numeric progress and button overlay. Natural diffuse daylight,
restrained warm cream book pages and mint accents. No text, no letters, no UI,
no phone, no border, no rounded outer frame, no watermark, no glowing orbs, no
bokeh, no stars, no characters. Artwork should span the whole rectangle and
blend naturally to near white on left and bottom. Deliver a single background
image.

### Stopwatch Prompt

Use case: stylized-concept. Asset: small 3D icon for study minutes in a premium
English-learning mobile app. Single friendly polished blue stopwatch,
ivory-white clock face, simple dark-blue hands, blue outer rim, tiny mint-green
top button, soft tactile rounded clay/plastic style, slight three-quarter view
but face easy to recognize at 36 pixels. Isolated centered subject occupies
85 percent square canvas. Genuine transparent alpha background, no floor or
scene, no outer circle tile, no shadow rectangle, no text, no digits, no labels,
no sparkle, no extra objects. Bright restrained cobalt blue and mint accents.
Deliver a single square transparent PNG.
