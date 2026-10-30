# Vocabulary Overview Refinement

## Goal And Scope

User requests a complete, compact, calm redesign of the Vocabulary overview,
with clear emphasis and plain icons rather than icons inside colored boxes.
Production entry is Practice -> VocabularyHomePage under the existing blue
AppBar. Preserve its summary-only read and all existing destinations: progress,
due review, dictionary, games, topics and flashcards. Detail/learning screens and
backend learning rules are unchanged.

## Screen Contract

Keep one compact progress card with official mastered/total, determinate progress
and the four existing counters. Remove duplicate progress indicators and avoid
shrinking text to fit. Missing counts remain unknown, not zero. The review entry
gets a restrained blue emphasis when due count is positive, neutral presentation
when zero/unknown, and remains able to open the existing due queue in every case.
No claim of completion from absent data. A small existing flashcard illustration
supports this one entry, not decorative icon backgrounds throughout the screen.

Dictionary/games and topics/flashcards become compact plain-icon rows with title,
short supporting copy and chevron, separated by subtle rules. Sections themselves
are unframed; no feature-card grid or filled icon container. Retain all semantic
labels, 48dp interaction targets, blue primary actions and native Back exits.

## States And Journey

- Cold read: layout-shaped progress/review skeleton, static navigation entries
  remain available. No zero-value flash before response.
- Warm refresh: retain loaded content, no linear loading strip or content shift.
- Failure: shared error feedback and existing retry; retained summary stays.
- Zero/invalid/partial counts: no fabricated ratio; all catalog routes reachable.
- Return/resume/pull refresh: existing single-flight Cubit/repository ownership.
- Small screens, large text, English/Vietnamese and dark mode: wrap or stack
  metrics/actions naturally; all content scrolls and stays inside safe bounds.

## Implementation And Verification Plan

Reuse theme, spacing/radius/card/skeleton/artwork components. Keep presentation
helpers feature-owned and reduce the old measured grid/layout machinery. Update
affected assertions to the new layout while preserving navigation/data behavior.
Run formatter, scoped analyzer, overview/catalog tests and rendered review of
normal, small/large-text and dark layouts. No new backend, persistence or business
decision is required. No relevant specialist/Superpowers tool is available; use
repository product and design rules for this user-authorized presentation work.

## Verification

Formatter and scoped analyzer pass for the page and affected tests. All 68 tests
across learning overview, vocabulary pages and catalog suites pass. Existing
navigation, read-only entry behavior, single-flight refresh, failure recovery and
unknown counts remain covered. The progress summary now has one determinate bar
instead of the redundant ring/bar pair; four counters remain backend-owned.

Inspected rendered normal Vietnamese mobile layout, 320px/1.6x text, dark mode,
zero-due and cold-loading states. Labels fit without forced text scaling; content
and actions remain scrollable. Captures are under
`artifacts/ui-review/vocabulary-overview-2026-10-28/`. No release build, physical
device review or remote CI run was performed.
