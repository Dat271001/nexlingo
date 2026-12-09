# Compact IPA Example Actions

User requests word/transcription on the left and a single column of Listen and
Practice actions on the right. Supersedes the two-button row from September 30
for example cards only. Keep existing labels, callbacks, route IDs, audio
availability and playback state. No API or practice behavior changes.

Use bounded equal-width actions, natural heights, 48dp minimum targets and
wrapping word/IPA text. Preserve icon omission on narrow/large-text layouts.
Missing IPA/audio keep existing presentation and disabled state. Native Back,
assignment context, loading and errors remain owned by the detail screen.

Implement locally in IpaExampleWordCard; remove obsolete row-height calculation.
Run formatter, scoped analyzer and existing IPA detail tests. Inspect rendered
normal and narrow/large-text cards with the existing capture helper. No material
business unknown or applicable specialist skill blocks this layout refinement.

Verified: scoped analyzer and formatter pass; all 11 existing IPA detail tests
pass, including audio requests and practice/Back routing. Reviewed captures at
320dp, 390dp normal/1.6x text and tablet width under
`artifacts/ui-review/ipa-example-2026-10-28`. No device or release build run.

Follow-up: reduce the action column to at most 128dp, visual button height to
36dp with 48dp padded targets, 20dp icons and 12dp corners. Reduce vertical card
insets to 12dp; center both columns and give word/IPA more horizontal space.
Large text continues to grow naturally. Reuse existing detail verification and
capture cases for this user-requested balance adjustment.

Latest user adjustment: keep word/IPA on the left and place Listen/Practice
side by side in one compact row on the right. Share the available action width,
retain compact visuals/padded targets, and let longer labels wrap with text scale.
