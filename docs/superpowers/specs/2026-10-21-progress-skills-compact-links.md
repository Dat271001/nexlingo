# Compact Skills Actions And Reports

Approved UI refinement: simplify the lower Changes & Focus area and Learning
Details, with recognizable icons. Keep the single white/themed surface, same-row
comparison date, green positive/red negative deltas and existing routes.

Changes use tighter padding and smaller value type. Focus actions use an aligned
two-column wrap on regular widths and one column on narrow/large-text displays.
Deduplicate repeated focus skills without changing server priority. Continue
omitting unsupported practice destinations; never invent practice capabilities.

Learning Details becomes a flat divided list rather than separate framed cards.
A feature-local shared link renders clear filled book, microphone and dialogue
icons with distinct semantic/theme accents, a restrained tonal icon surface,
wrapping title and directional chevron. Practice shortcuts still open practice;
learning details still open reports. Speaking retains its AI speaking label.

Keep touch height at least 56dp, decorative icon semantics, InkWell feedback,
and original Back/refresh/loading/error handling. No API or cache changes.

Update focused icon/layout/navigation tests, format and diff-check. Do not run
tests, analyzer or builds under standing instruction. No rendered UI/CI claim.
