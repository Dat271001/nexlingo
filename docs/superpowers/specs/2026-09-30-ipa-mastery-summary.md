# IPA Mastery Summary Polish

User-approved visual change: remove the repeated body title/subtitle, preserving
the AppBar title. Arrange the existing backend summary fields as compact shared
cards, two columns on normal phones and three when wide; reduce column count at
large text sizes. Put total and overall percentage first, followed by statuses.
Use existing typography, color and spacing tokens, small semantic icons, neutral
cards and no added shadows. Use natural heights and wrapping instead of fixed
grid heights/ellipsis. Do not invent missing counts or change detail navigation,
data loading, error/retry or per-phoneme content.

Format and run analyzer/diff check. No tests or builds; rendered/device checks
are not performed in this quick change.

## Equal-Size Follow-up

User requested uniform summary cards, a shorter overall label and a heading
before the phoneme list. Measure the small set of actual localized labels/values
with the current text scaler and use the tallest result for all tile heights;
no arbitrary fixed height or intrinsic widget pass. Localize Overall and the
Phoneme details section heading. Format, regenerate localization and inspect
diff only; no tests or analyzer run for this follow-up.

## Phoneme Detail Cards

User requested stronger visual structure for the per-phoneme list. Reuse the
shared border-only NexLingoCard, a subtle blue symbol tile, localized status
with an icon and semantic tint, and an unframed neutral metrics band with icons.
Retain only returned average/max scores and practice counts; no inferred
percentage, placeholder metrics or new mastery rules. Missing fields stay
omitted. Text wraps at small widths and large scales without fixed heights.
Preserve detail push, reload on return and all loading/error/retry behavior.
Format and diff check only for this quick polish; no tests/analyzer/build or
rendered UI verification.
