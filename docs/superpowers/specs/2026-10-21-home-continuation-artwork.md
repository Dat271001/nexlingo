# Home Continuation Artwork

## Approved Scope

Always show contextual artwork on Home's continuation card. Remove the arrow
from the Continue action; retain existing Start/review/empty-state labels and
navigation. No changes to selection, requests, cache, or completion semantics.

Six activity types are covered: review uses existing flashcards, pronunciation
uses existing headphones; vocabulary topic, assignment, speaking and roadmap
use four newly generated transparent PNGs. Unknown supported activities use the
roadmap fallback. Empty/completed states retain their current illustrations.

Use the shared LearningArt display-sized decoding, fixed 48/56dp footprint,
BoxFit.contain, decorative semantics and icon error fallback. No animation or
network asset loading. The card requires non-null artwork.

## Assets And Prompts

Generated with the built-in image_gen tool, inspected and copied into
assets/images/: learning_assignment.png, learning_conversation.png,
learning_vocabulary.png, learning_roadmap.png. Original assets are preserved.

### assignment

Generate one production-ready square transparent PNG illustration for a mobile English-learning app NexLingo, displayed at 48-56dp. Subject: a small friendly glossy 3D blue clipboard with pearl-white paper, two mint checkmarks and a coral pencil resting diagonally. Cohesive premium educational toy-like 3D style, rounded tactile shapes, soft studio light, blue primary with mint and coral accents. Center the entire object filling 85% of the square, no cropping. Genuinely transparent alpha background, no surrounding scene, no text, no letters, no watermark, no frame or background disc. Clear bold silhouette readable as assignments at tiny size.

### speaking

Generate one production-ready square transparent PNG illustration for NexLingo English-learning mobile app at 48-56dp. Subject: two overlapping glossy 3D conversation speech bubbles, larger vivid blue bubble with three pearl-white dots and smaller mint bubble with a white compact microphone symbol, representing speaking conversation practice. Premium educational toy-like 3D illustration, softly rounded tactile shapes, soft studio lighting, blue primary mint secondary and white. Entire object centered filling 85% of square with generous transparent margin, front three-quarter perspective, no crop. Genuinely transparent alpha background, no surrounding scene, no letters or text, no watermark, no enclosing frame or background disc. Clear chunky silhouette readable at tiny size, avoid excessive detail.

### vocabulary

Generate one production-ready square transparent PNG illustration for NexLingo mobile English learning, displayed at 48-56dp. Subject: a small open pearl-white vocabulary book with chunky vivid blue cover, mint bookmark and one small sky-blue vocabulary tile bearing only the capital letter A resting at lower right. Premium educational toy-like glossy 3D illustration, rounded tactile shapes, soft studio lighting, blue primary and mint accents. Entire object centered filling 85% square with transparent margin, slight three-quarter perspective. Genuinely transparent alpha background. No surrounding scene, no words except A, no watermark, no enclosing frame or background disc. Bold readable silhouette at tiny size, minimal page detail. Do not crop book or tile.

### roadmap

Generate one production-ready square transparent PNG illustration for NexLingo mobile English-learning app at 48-56dp. Subject: a small glossy folded pearl-white route map with thick winding vivid-blue path linking three round mint checkpoints and one upright coral destination flag, representing a personalized learning roadmap. Premium educational toy-like 3D illustration with rounded tactile shapes, soft studio lighting, predominantly blue/white with mint and coral accents. Entire object centered filling 85% of square with transparent margin, slight isometric view, chunky legible silhouette, no fine details. Genuinely transparent alpha background, no scene, no text, no letters, no watermark, no background disc, no enclosing icon frame, no cropped edges.

## Verification

Add activity-type artwork and text-only Continue assertions at 390dp and 320dp
with 2x text scale. Existing shared artwork tests enumerate all enum values.
Format and scoped diff-check only; no test/analyzer/build execution per user
preference. Generated images were visually inspected; no rendered app claim.

