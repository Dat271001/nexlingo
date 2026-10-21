# Illustrated Practice

## Approved Design and Journey

The user's reference and explicit changes approve a compact image-led Practice
hub: exact Vietnamese subtitle, communication section, one blue mascot Speaking
card, two equal Vocabulary/Pronunciation cards, then learning tools. No standalone
Mini Games entry; its existing Vocabulary route remains unchanged. Preserve all
other existing tool destinations, including Topics and Review after the three
reference tools. No backend, permission, entitlement or learning-rule changes.

Use existing mascot identity, theme typography/radii, native ink, 48dp actions,
and a white surface. Blue vocabulary and coral pronunciation distinguish skills.
Sections are unframed; only individual destination items are cards. Real localized
text overlays decorative bundled artwork; no baked-in UI text.

## Screen Contract and States

Practice -> existing destination -> back preserves the list position. Local
assets need no network/loading UI. Image failure preserves readable text and
navigation. Large text switches skills to a column and Speaking to image above
copy; normal phone widths retain two equal skills. Dark mode uses a tinted asset
surface and theme text. No autoplay, animation, blur or data fetching on entry.
No new business unknowns; the screenshot is visual guidance, not a new contract.

## Implementation and Verification

1. Generate three distinct bitmap backgrounds; preserve mascot reference.
2. Recompose Practice and localize section/CTA/tool descriptions.
3. Update layout, assets, semantics, navigation and scroll-return tests.
4. Format, analyze, run affected tests and inspect rendered phone/tablet,
   large-text and dark-mode captures. Do not claim remote CI was run.

## Assets and Prompts

Built-in image_gen, not API/CLI. Assets under `assets/images/`:
`practice_speaking.png`, `practice_vocabulary.png`, `practice_pronunciation.png`.

Prompt set: polished soft 3D educational illustrations, no UI, borders,
watermarks or extra text; broad subtle layered curves, soft lighting, no bokeh.
Speaking: landscape 2:1, actual `assets/rive/image.png` mascot as identity
reference, white/cobalt robot with ring antenna and friendly face on the right,
audio speech bubble, pale icy-blue left reserved for UI copy. Vocabulary:
square pale-blue background, open white/blue book and A tile in upper half,
lower half empty for copy. Pronunciation: matching square pale-peach background,
coral desktop microphone with waveform in upper half, lower half empty for copy.
