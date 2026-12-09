# Compact Practice And Exercise UI

## Approved Scope

The user's October 25 request approves the visual and interaction changes below.
No API, grading, draft, assignment eligibility or route contract changes.
CodeGraph and existing design/product/component documentation were consulted.
No applicable installed Superpowers or UI specialist skill is available.

## Journey And Screen Contract

Practice -> existing skill catalog -> existing attempt -> question picker ->
selected question on the same attempt -> existing confirmation/result flow.

| Surface | Contract / states |
| --- | --- |
| Practice | Pinned header; five illustrated skill cards in 2-2-1 rows. Large text can stack. Only Assignments, Dictionary and Flashcards remain as utilities, with plain blue icons. |
| Attempt | Title and CEFR share a row; listening control immediately follows; passage/rule then current question. One semantic progress bar replaces visible answered/unanswered counts. |
| Picker | One button opens a dismissible, scrollable bottom sheet. Blue answered cells, selected outline, accessible status; selecting returns an index, not a new app route. Duplicate opens prevented. |
| Input | Done and outside taps dismiss keyboard; existing answers remain editable/persisted. Drag dismisses keyboard. |
| Loading/error/result | Preserve skeleton, retry, frozen submission, assignment warning, audio lifecycle and server-only grading. |

Use existing theme, spacing/radius tokens and Material controls. Generated bundled
backgrounds reserve text space; artwork failure retains readable, tappable cards.
Long titles, large text, 320px screens and dark theme retain full content.

## Approved Compact Follow-Up

The follow-up requests a shorter full-width Grammar tile; a smaller single-line
Speaking title with title/description/CTA in one left column and mascot to the
right; denser question selection; and refined Grammar filters. Reuse current
artwork. Normal phone text uses 5-6 question cells per row, at least 48dp targets;
large text reflows. Grammar uses two compact menu selectors on one row (stacked
for large text). Selecting a level still resets the topic as in the existing
catalog contract; selecting a topic retains the level. Preserve empty/loading,
retry, pagination, filter reset and native menu dismissal. No domain/API changes.

## Verification

Format and analyze changed application/test code. Run feature, route and audio
regression tests. Render actual widgets at phone/tablet widths and large text;
inspect artwork, picker, passage and player. No live backend mutation required.
