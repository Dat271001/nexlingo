# Compact IPA practice and assessment

## Recorder and feedback placement follow-up

User requests right-aligned no-error feedback and a polished compact recorder.
Align error-type feedback to the trailing edge beneath the assessment row,
retaining full localized text and correction hints. Ready/recording share one
soft rounded control area: ready instruction and full-width microphone action;
active duration/waveform on one line, followed by Stop and separate discard.
Keep 48dp targets, wrapping text, reduced motion, existing callbacks/keys,
permission/discard confirmation, duplicate-submit protection and audio lifecycle.
Verify ready/active transitions and feedback in both themes and at 320px/1.6x.

Follow-up verified: 30 focused result/practice tests passed; all six lifecycle
render cases passed again with explicit errorType NONE fixture. Scoped analyzer,
formatter and diff checks pass. Inspected ready/recording at 390px, recording at
320px/1.6x dark, and right-aligned no-error feedback in result screenshots under
`artifacts/ui-review/ipa-recorder-2026-11-04`. No recording/backend behavior change.

## Reference refinement requested November 4

The user's supplied image supersedes the first compact visual treatment: a large
IPA symbol beside the localized name/example, subtle blue wave separators,
overall score ring beside three labeled metric bars, icon section headings,
soft rounded syllable/phoneme strips, and pill-shaped Again/Done actions.
Use the existing theme and native Flutter drawing/widgets; no bitmap text,
new dependencies, decorative animation or changes to the recording journey.

Adapt the reference to the actual response: keep scoreLevel, nullable stress,
numeric syllable/phoneme accuracy, expected/recognized sound, errorType and
correctionHint. An assessment indicator is read-only, never a switch. Do not
infer correct/incorrect from equal phoneme strings or score thresholds. Score
bars use the reference's /100 scale and clamp only visual fractions, preserving
the returned number. Fluency/completeness have no backend levels/colors, so use
brand blue, not invented performance classifications. Missing scores remain
`--` without indeterminate animations. A scoreLevel of NONE means no level,
not the errorType NONE (which means no pronunciation error).

On 320px/large text, stack ring and bars and allow feedback rows to grow. Limit
wide content to the existing readable width. Retain all prior state handling
and verify render/layout, code fallback, null/zero and existing actions.

Reference refinement verification: formatter and diff checks pass; scoped
pronunciation analyzer reports no issues; all 248 pronunciation tests pass.
Inspected renders under `artifacts/ui-review/ipa-reference-2026-11-04` for normal
phone, 320px/1.6x text and dark mode, including final action reachability.
Expanded the target symbol width with text scale after the first render exposed
unwanted line wrapping. Meter tests verify missing data, true zero and visually
clamped out-of-range values. NONE is localized independently from errorType NONE.
The existing test-font IPA glyph limitation below still applies; no device build
or real backend recording was run for this visual refinement.

User-approved scope: reduce whitespace/cards, separate sections clearly, expose
returned assessment detail, localize codes and tolerate future backend values.
No suitable installed Superpowers or UI specialist skill is available; use the
repository product/design rules. No material business decision is unresolved.

Journey: IPA detail/example (or assignment) -> practice -> record -> submit ->
result -> practice again or Done back to detail. Keep route IDs, assignment result
submission, microphone permissions, audio cleanup and retained upload retry.

| State | Presentation / action |
| --- | --- |
| Loading / unavailable | Existing loading and error feedback |
| Permission | Compact unframed explanation and existing grant/settings action |
| Ready / recording | Compact target band, unframed recorder, existing start/stop/cancel |
| Recorded / uploading | Unframed duration/actions, existing disabled/submitting state |
| Result | One tonal summary; unframed syllable and phoneme rows with separators |
| Missing metrics | `--` for overall; omit absent optional sections, never assume zero or failed stress |
| Unknown codes/colors | Normalize separators/case, localize known codes; readable unknown code with localized prefix and neutral fallback |
| Narrow / large text | Wrap labels, flexible columns, natural heights and scrollable actions |

Show backend overall/fluency/completeness, optional stress, syllables, phonemes,
expected/recognized sound, error type and correction hint. Backend color has
priority; known semantic level is fallback. Never derive levels from numbers.
Unknown codes retain their identity; educational correction prose stays exactly
as returned. No API changes, translation requests or additional dependencies.

Plan: implement a feature-local code/color presenter and localized strings;
compact the current widgets; exercise unknown/null fields, actions and responsive
states; format, analyze, run pronunciation regressions and inspect captures.

Verification completed:
- Formatter and `git diff --check` pass; analyzer over `lib test` reports no issues.
- All 247 pronunciation tests pass, including permission, recording, retained
  upload recovery, assignment submission, navigation, unknown/null code mapping
  and a check that microphone ticks preserve the target widget instance.
- Twelve focused render/interaction tests pass. Inspected ready, recording and
  result captures at 390px, 320px/1.6x text and 1024px, including dark mode and
  EN/VI result labels. Captures: `artifacts/ui-review/ipa-compact-2026-11-04`.
- Test Roboto does not contain every IPA glyph (for example the length mark and
  small-cap I); these appear as missing glyphs in captures. Unicode strings are
  preserved and asserted. Physical-device font/audio rendering was not verified.
- No new dependency or API request; microphone ticks rebuild only the controls.
  Existing Home/offline working-tree changes were preserved.
