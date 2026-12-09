# Learning Type Mapping

1. Complete: central open identifiers/capabilities; map roadmap access data.
2. Complete: reuse mapping in Roadmap, Today Plan/Home, assignments and
   notification assignment destinations.
3. Complete: regression tests, generation, formatter/analyzer, rendered review.

## Verification

- DTO generation completed successfully.
- Formatting checked for 62 changed/new Dart files; no changes required.
- `flutter analyze lib test`: no issues.
- Learning, Roadmap, onboarding API, adaptive learning, notifications and
  word-round pages: 274 tests passed.
- Skill practice and Home page: 220 tests passed.
- `git diff --check`: passed.
- Reviewed the rendered 390x844 roadmap fixture at
  `artifacts/ui-review/learning-types-2026-11-01/roadmap-dynamic-types.png`:
  Reading/Listening enabled, explicitly inaccessible Grammar locked, unknown
  engine marked unavailable rather than locked.

## Limits

No native build or live backend/device verification performed. Unknown wire
types no longer break parsing; an entirely new exercise engine still requires
client support. Roadmap RLG modules open their supported catalogs because the
available schema does not define per-type `contentItemIds` navigation semantics.
