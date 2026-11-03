# Vocabulary Overview Visual Refresh

User reference approves a circular mastery overview, four aligned server counts,
illustrated due-review card, mode rows and topic discovery. Preserve the existing
artistic AppBar supplied by the router, white/dark canvas and Back behavior.

Journey: Practice/Home -> vocabulary overview -> progress, due review, dictionary,
games, topics or flashcards -> existing destination -> Back refreshes summary.
Keep all six existing destinations, including flashcards in Explore. No router,
API, cubit, progress rules or persistence changes. Counts/ratio are server-owned;
never copy the reference's numbers or infer learningCount from other counts.

Layout: unframed overview with ring left and title/supporting copy right; subtle
lower curved band, four counts with vertical separators. At narrow widths or
large text, stack summary and use two columns for counts. The ring has stable
dimensions and readable bounded numbers. Entire summary retains progress tap.
Use a pale-blue review card, bundled book artwork, one dominant Review CTA when
due > 0. Zero due remains a neutral accessible review destination; unknown due
does not claim zero. Mode rows have blue icon tiles, compact titles/subtitles;
Explore uses the same unframed icon rows and inset divider as Learning modes,
retaining topics and flashcards (user follow-up). Review uses a softly waved
top/bottom silhouette instead of a rectangular card, with safe content insets.
No new animated artwork.

Compact alignment follow-up: reduce the ring to 120-124dp (148dp stacked),
center the upper divider on the same axis as the middle counter divider, and
reduce counter insets. Counter labels use a single fitted line; large text
retains the existing two-column fallback and all accessible labels.

States: initial summary skeleton follows the new layout; refresh retains data;
error uses existing shared banner/retry; null/invalid counts do not show a fake
progress arc. Empty summary keeps dictionary/topics available. Large values,
EN/VI, dark theme, 320px screens and large text must not clip actions/content.

Reuse existing tokens/assets and Flutter progress widgets. No applicable local
Superpowers/UI specialist is installed; repository design guidance governs.
Approval is the user's supplied layout. Verify all destinations/read-only
behavior, summary states, format/analyzer and rendered phone/tablet fixtures.
