# Contextual Dialogue Transcript Design

## Goal

Make dialogue transcripts read like plausible English without replacing what
the learner actually said with the full target sentence.

## Scope

- Apply only to transcript text shown in dialogue chat and its feedback sheet.
- Keep assessment scores, classifications, API responses, and Backend data
  unchanged.
- Do not add a dictionary, network request, or model dependency.

## Design

Use the learner turn's target sentence as a small contextual vocabulary. For
each recognized English token, keep exact matches. Otherwise replace it only
when exactly one target token:

- starts with the same letter;
- differs by one character using edit distance; and
- has at least two characters.

This corrects conservative ASR spelling slips such as `dos` to `do` and `lie`
to `like`. Ambiguous or more distant words remain unchanged, so missing words
and real pronunciation mistakes are still visible.

## Data Flow

`contentMatch.recognizedText` remains the source. The presentation helper
receives that text and `turn.targetText`, then returns display-only text for the
chat bubble and sentence-level feedback sheet.

## Verification

Parse the changed Dart file and inspect the scoped diff. Tests and Flutter
analyze are intentionally omitted to match the user's requested fast path.
