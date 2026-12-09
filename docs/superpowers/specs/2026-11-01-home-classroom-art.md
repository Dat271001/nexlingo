# Home Classroom Artwork And Elevation

User requests the supplied Home layout with lightly raised rhythm/continue cards
and an illustrated class card, but with gentler colors. Keep existing Home order,
coordinated snapshot loading, current class preview choice, empty/error behavior,
Continue CTA semantics and direct class/See all navigation. No API changes.

Use the generated pale-blue London bitmap with live dark text, teacher and
level/date only when provided. StudentCourse has no progress field: do not show
the reference's illustrative 25% or fabricate a progress bar. Keep list/detail
cards unchanged. Elevation is the existing featured card level, no global theme
change. Rhythm cards use a horizontal illustration/value-label composition when
space allows and existing wrapping on compact/large-text screens. Keep headings
matched. Images are decorative, bundled locally, with a plain fallback; dark
mode uses an opaque text surface and subdued art. No new animations.

Follow-up: reduce rhythm-card vertical padding from 8 to 4 and horizontal
padding from 12 to 8, use 11px captions with 1.3 line height and a 4px inline
icon gap. Keep artwork and numbers unchanged. Normal phone text stays on one
line; large accessibility text may wrap rather than clip or shrink further.

No installed applicable Superpowers/UI specialist skill. Follow existing tokens,
UX principles and screen contracts. Verify Home navigation/order, long class
names, small/large text, image loading, dark theme and missing metadata with
widget tests, analyzer and rendered captures.

## Generated Asset

Built-in image_gen; assets/images/home_classroom_london.png.
Prompt: wide 2:1 English class card background; realistic illustrated Big Ben on
the far right quarter, soft daylight and pale stone, nearly-white powder-blue
negative space over the left 65%, restrained light cyan, no dark field, text,
UI, buttons, progress, frames, watermark, people or orbs.
