# Practice Card Grid

Approved by the user's reference and explicit request. No applicable installed
Superpowers/UI specialist skill; follow the repository UX and component rules.

## Contract

Practice remains a static bottom-tab navigation hub, with the white, left-aligned
header. Four main cards: Vocabulary, Pronunciation, AI Speaking and Mini Games.
Each has a tonal icon, short type badge, title and description, with no
invented counters, phoneme recommendation, HOT status or multiplayer claim.
Other activities contains the existing vocabulary lookup, flashcards, topics and SRS
review destinations. Preserve all eight route callbacks and Back behavior.
The compact header uses the shared 18px title with its subtitle 4px below;
header height grows with localized/scaled text. Skill cards have no footer,
divider or arrow. There is no separate dictionary feature: the existing word
catalog searches GET /api/v1/vocabulary with wordSearch, so label it accurately.
Do not add a global History action: only feature-specific histories exist.

No fetching, loading/error/empty/retry/submission state belongs to this static
hub; destination pages retain these states. English/Vietnamese copy wraps, cards
in each row share height, and narrow/large-text layouts use one column. Keep
SafeArea, scroll position, theme contrast and existing Material interactions.
Reuse NexLingoCard and NexLingoNavigationRow, with a feature-local skill tile.

## Implementation And Verification

1. Add concise localized copy and a grid minimum-width token.
2. Replace grouped lists with a two-column skill grid and secondary cards.
3. Update focused navigation/layout tests and inspect widget-rendered images.
4. Format and diff-check. No analyzer, build or physical-device test per request.

## Verification Result

13 focused widget tests passed, including all eight existing destinations.
Inspected widget renders: 390px Vietnamese/English, 320px Vietnamese at 2x text,
and 768px English dark mode. Two-column rows align; large text uses one column.
Formatter and scoped diff-check passed. Analyzer/build/device were not run.
Captures: `artifacts/ui-review/practice-grid-2026-10-03/rendered/`.
