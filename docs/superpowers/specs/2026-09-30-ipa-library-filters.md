# IPA Library Filters

Approved quick presentation change: remove the repeated body title/subtitle,
retain the AppBar title and put filters on one horizontally scrollable row like
the vocabulary level filter. Reuse the existing chip theme, 8px spacing and
selected check/primary text. Keep independent common-errors filtering, all
backend values, loading/error/empty states and navigation unchanged.

No fixed text height; horizontal scrolling supports long localized labels and
large text. Preserve scroll offset with PageStorageKey across loading states.
Format and run analyzer/diff check. No new tests, test runs or builds; rendered
UI/device verification is not performed in this quick change.

## Follow-up: Content-Only Loading

Keep the library scroll view and filter subtree mounted across all states.
Loading, failure/retry and empty results replace only the slivers below the
filters. The user can still switch filters while requests are pending; the
existing Cubit generation guard already discards stale responses. No changes
to requests, repository or filtering semantics. Format/diff check only for this
follow-up, with no test or analyzer run as requested.

## Pronunciation Rules Parity

The user requested the same experience for pronunciation rules. Remove the
repeated body introduction, use one horizontal chip row and keep its subtree
mounted while only the results region shows loading, failure/retry or empty
content. Preserve existing categories, routes, request-generation protection and
localized text. Format/diff check only; no tests or analyzer run for this follow-up.

## Compact Phoneme Cards

User requested smaller library cards. Opt into a compact mode on the existing
phoneme card, retaining the bookmark screen's original sizing. Use lazy rows
with two columns on normal phones, more when wide and fewer at large text scale.
Cards grow naturally instead of using a fixed 176px height and Spacer. Keep
phoneme/name/CEFR data; compact common-error metadata uses a labeled tooltip
icon. Existing routes and filter/loading behavior remain unchanged. Format and
diff check only, no tests/analyzer or rendered checks.

Equal-size follow-up: use one measured compact-card height for all phonemes in
the current result, across groups. Measure localized names/symbols and wrapped
badge metadata at the actual column width/text scale, then use a lazy SliverGrid
with uniform cell dimensions. Align metadata at the bottom. No arbitrary height
cap, clipped names or intrinsic layout pass. No tests/analyzer requested.

## Compact Saved Sounds

Apply the same compact equal-size grid to saved sounds. Reuse IpaPhonemeCard
and its measured height, accounting for the 48px bookmark action instead of
the compact chevron. Adapt column count to actual width and text scale; retain
full localized names. Preserve detail navigation, refresh on return, pending
bookmark state, error notifications and empty/retry behavior. Format/diff check
only; no tests, analyzer, builds or rendered verification for this quick change.

## Compact Minimal Pairs

Keep each sound pair in two equal-width columns, with the existing audio action
as a labeled icon in the top-right corner of each sound card (48px target).
Use the taller column to size both card surfaces, without fixed text heights or
intrinsic layout. Pair titles/descriptions remain above the cards, without a
nested outer card. Lazy pair rows grow for larger text and long backend content.
Preserve playback requests, missing-audio disabled state, errors/retry and exits.
Update the existing test finder for the icon-only control; format/diff check
only, no test/analyzer/build or rendered verification in this quick follow-up.
