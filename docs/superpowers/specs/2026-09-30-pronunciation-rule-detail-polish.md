# Pronunciation Rule Detail Polish

The rules list still opens the existing detail route. The detail AppBar uses a
distinct localized title (rather than the rules-list title). Keep the
standard back behavior and all existing repository and audio actions.

The backend `contentMarkdown` is rendered as Markdown within the current
scroll view. Body text, headings, emphasis, code and spacing use the active
theme; raw Markdown markers must not appear in the displayed copy. The header
summary remains separate from the Markdown body.
The backend's dollar-delimited LaTeX right-arrow token is displayed as a
readable text arrow in prose and examples; other Markdown content is unchanged.

Examples retain the backend order, word, IPA, meaning and optional audio URL.
Cards in the same rule use the height needed by the longest example at the
available width and text scale, without truncating shorter or longer content.
The optional audio action is one accessible icon button at the top-right of its
card. Do not show a chevron or a second text action.

## Screen States

| State | Presentation and exit |
| --- | --- |
| Loading | Existing loading component below the AppBar; back remains available. |
| Invalid route | Existing empty state; back remains available. |
| Fetch error | Existing retry state; back remains available. |
| Ready, no examples | Header and Markdown body only. |
| Ready, examples | Equal-height example cards and optional audio action. |
| Audio failure | Existing playback feedback and retry behavior remain unchanged. |

Verify at narrow phone width and larger text, with focused detail widget tests,
Flutter analyzer and `git diff --check`. Device-rendered review remains open.
