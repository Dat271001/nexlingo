# IPA Mastery Refinement

User requests one prominent overview card and a compact, professional detail
list. Practice/Progress -> existing Mastery route -> phoneme detail -> Back and
reload stays intact. Supersedes September 30's six separate summary cards.

## Screen Contract

- Single pale-blue featured summary: overall percentage, total phonemes and four
  status counts, all backend-owned. A determinate bar displays only valid 0..100
  overall values. Do not derive mastery from counts or infer missing metrics.
- Existing bundled pronunciation artwork supports the overview header.
- Compact phoneme cards retain symbol, localized name/status, average/max and
  practice count; remove nested gray metrics band. Semantic green/blue/amber
  statuses, restrained borders and unframed blue metric icons.
- Cold skeleton matches summary/list; errors retain current retry. No API,
  cache, business rule or refresh semantics change. Unknown/missing fields stay
  unknown/omitted. No new filters or actions.
- Natural text wrapping, SafeArea and scroll; large text may stack summary
  statistics. No per-card entrance animations. Theme/reduced-motion support
  follows existing components.

## Plan

Inspect models/Cubit/routes and tests, implement local summary/list/skeleton,
localize overview heading, then format/analyze and run targeted Mastery tests.
Capture and inspect normal, narrow, large-text, dark and missing-data states.
No applicable specialist skill is installed; use repository product/design
guidance. No material product unknown blocks the user-authorized redesign.

## Verification

- Formatter, generated localization, scoped analyzer and diff check pass.
- 13 Mastery widget/Cubit tests pass, including authoritative percentage,
  nullable metrics, retry, unknown status, detail navigation and reload.
- Reviewed normal Vietnamese, 320dp long content, 1.6x text, dark and cold-load
  captures under `artifacts/ui-review/ipa-mastery-2026-10-28`.
- No physical-device performance measurement, release build or remote CI run.
