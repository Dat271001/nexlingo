# Vocabulary Games Presentation

Approved direction: the user's September 30 UI brief. Presentation only; no
available specialist/Superpowers skill. Current product, design and components
were reviewed. No unresolved business decisions are introduced.

## Journey And Contract

Home/Learn/topic -> game picker -> existing typed game with original topic query
-> existing completion/Back. History moves from body to an accessible AppBar
icon, retaining its existing push route and caller. Empty history's new Play now
CTA pushes the existing picker; Back returns to history, without replacing its
caller or guessing a topic. No route definitions, game behavior or state changes.

Picker: four content-sized interactive cards; existing localized labels and
descriptions, distinct Material icons and restrained blue tints, 16dp radius,
thin borders and 160ms press feedback. No looping decoration or expensive layers.

History: existing paged Cubit/repository and response order. Summary uses
totalElements as recorded results (not completed games: records are per answer).
If totalElements is absent, explicitly label the loaded-item count. Do not infer
global best score, percentages, achievements, correctness or a most-played game.
Rows show available type, raw score, XP, topic, local date/time and duration;
missing values stay absent. History rows have no chevron or action.

| State | Presentation / action |
| --- | --- |
| Initial read | Summary and three card skeletons using shared pulse |
| Data | Compact summary and lazy list of result cards |
| Empty | Shared empty state, supportive localized text, Play now |
| Initial failure | Shared error state and existing refresh retry |
| Refresh | Retain data, existing progress indicator and pull-to-refresh |
| Refresh failure | Retain data, existing inline notice and refresh retry |
| More loading/failure | Existing footer loading/retry and loadMore callback |
| Small/large text | Wrapping, content-sized cards; stack narrow card content |
| Dark/reduced motion | Theme roles; press motion disabled; shared pulse policy |

AppBar remains outside the state builder. Reuse VocabularyBody, state widgets,
summary band and skeleton shapes. Add optional skeleton child content to reuse
one existing lifecycle-aware pulse with feature-specific silhouettes.

## Plan

- [x] Inspect screens, routes, state/models, shared components and tests.
- [x] Add game cards, history presentation and localized state copy.
- [x] Verify navigation, real/absent data, paging, refresh/retry and responsive UI.
- [x] Format, analyze, focused tests, rendered review and diff check.

No full suite, builds, profiling, commits or pushes. Device FPS is not claimed.

## Changed Files

- `lib/features/vocabulary/presentation/pages/mini_game_page.dart`: picker only.
- `lib/features/vocabulary/presentation/pages/vocabulary_progress_page.dart`:
  game history only; vocabulary progress UI is unchanged.
- `lib/features/vocabulary/presentation/widgets/vocabulary_game_card.dart`:
  reusable interactive card and game icon.
- `lib/features/vocabulary/presentation/widgets/vocabulary_games_app_bar.dart`:
  content-sized AppBar supporting full system text scaling and wrapping.
- `lib/features/vocabulary/presentation/widgets/game_history_body.dart`:
  presentation of existing paged states and callbacks.
- `lib/features/vocabulary/presentation/widgets/game_history_widgets.dart`:
  summary, item card and skeleton layout.
- `lib/shared/widgets/nexlingo_skeleton.dart`: optional custom child layout.
- `lib/design_system/foundations/app_metrics.dart`: press-scale token.
- `lib/l10n/arb/app_en.arb`, `lib/l10n/arb/app_vi.arb`: localized history copy;
  regenerated `lib/l10n/generated/app_localizations{,_en,_vi}.dart`.
- `test/features/vocabulary/presentation/vocabulary_games_ui_test.dart`:
  navigation, state, data, motion, text scaling and render regression checks.
- `test/shared/widgets/shared_state_widgets_test.dart`: custom skeleton coverage.
- `test/app/router/app_router_test.dart`: find the moved history action by tooltip.
- `docs/product/COMPONENTS.md` and this specification.

## Rendered Review

Forty widget captures cover picker/data/empty/error/loading across eight cases:
320/1.0/en/light, 320/1.6/vi/light, 360/1.0/vi/light, 390/1.0/vi/light,
430/1.6/en/light, 600/1.0/vi/light, 390/1.0/vi/dark, 320/1.6/en/dark.
Capture directory: `artifacts/ui-review/vocabulary-games-2026-09-30/` (local).

Inspected representative captures for every state, including the narrow large-text
picker/data/error and dark data/loading. Review caught AppBar text overlapping
the history icon because Material inherits non-wrapping title text. The title now
explicitly wraps, respects system scaling and uses measured toolbar height.
Tests check actual word bounds as well as truncation and Flutter exceptions.
No overlap was observed in the inspected final captures; scrolling reveals later
cards on narrow/large-text layouts. Real-device smoothness remains a manual check.

## Verification Results

- Changed manual Dart files formatted; localization generated with Flutter tooling.
- `fvm flutter analyze`: no issues found.
- `fvm flutter test test/features/vocabulary test/shared/widgets/shared_state_widgets_test.dart --reporter expanded --no-pub`:
  185 passed on the final code.
- `fvm flutter test test/app/router/app_router_test.dart --plain-name 'game completion returns to picker' --reporter expanded --no-pub`:
  3 passed (Home, Learn and direct entry).
- Render run of `vocabulary_games_ui_test.dart` and `shared_state_widgets_test.dart`
  with `NAVIGATION_CAPTURE=true`: 18 passed; 40 captures generated.
- `git diff --check`: passed. Git reports existing LF/CRLF normalization notices
  for the edited component documentation and ARBs, not whitespace errors.
- No changes in vocabulary Cubits, data/domain layers or route configuration.
- Current branch retained; no commit or push performed.
