# Vocabulary Overview Detail

Approved by the user's follow-up request. Vocabulary overview is a child flow
from Practice, not a bottom-bar root. Remove /learning from tabRootPaths while
preserving its URL, branch, existing Back-to-caller and deep-link fallback.
Keep the five actual tab roots unchanged. Bottom SafeArea now belongs to the page.

Remove the Learn introduction, subtitle and mascot. Promote the real vocabulary
mastery summary to a primary/onPrimary featured card with a restrained shadow.
Preserve summary-only fetching, refresh, retained-data errors/retry, unknown/zero
count presentation and all six existing destinations. No new progress rules.

Rename the overview's catalog entry and unscoped word-list title to Dictionary
(Tu dien in Vietnamese). Topic-scoped lists keep the actual topic name and their
existing fallback. This is a name change to the current searchable vocabulary
catalog, not a new dictionary service, endpoint or external lookup capability.

Plan: update root chrome rule and localized labels; remove intro and style the
summary using the existing shared card; update focused navigation/state/layout
tests and inspect fixture renders. Preserve light/dark contrast, wrapping and
large text. Format and diff-check; no build, analyzer or device run for this
continuing quick UI pass.

## Verification

- 41 overview/catalog widget tests passed, including refresh, missing counts,
  retry, dictionary title, search/filter and responsive English/Vietnamese.
- Two actual-router tests passed: Practice -> overview -> Dictionary -> Back,
  plus legacy vocabulary deep-link Back. Bottom navigation stays hidden until
  the real Practice root; existing Roadmap state is retained.
- Inspected 390px light, 320px large-text and 430px dark overview renders and the
  localized Dictionary screen under vocabulary-overview-2026-10-03/rendered.
- A broader 11-test router selection failed with the existing Home progress
  semantics assertion: homeMasteryProgress supplies localized mastery text as
  semanticsValue, while Flutter expects a numeric progress value. Home was not
  changed by this task; this broader selection is not passing verification.
- Formatter and scoped diff-check passed. No analyzer, build or device run.
