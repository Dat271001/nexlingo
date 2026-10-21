# Vocabulary Progress Card

User approved the reference layout and Vietnamese title "Tien do tu vung".
Keep the existing progress-card destination and backend overall mastery ratio.
Use a larger ring beside the mastery description and bar, then a divider and
four equal status columns: new, learning, mastered, due today. On narrow layouts
or larger text, use two columns per row. Missing/invalid counts use a dash;
missing/invalid mastery does not fabricate progress. Do not merge reviewingCount
into learningCount. Detailed status filtering remains available on the page.

Keep the existing review action when due count is positive/unknown; it remains
absent for confirmed zero, matching the reference. Rename vocabProgress in
Vietnamese to match the card. No navigation, API, persistence or learning changes.

Generate localizations, update focused layout assertions and counter coverage,
format and diff-check. No test/analyzer/build runs or rendered-app claim.
