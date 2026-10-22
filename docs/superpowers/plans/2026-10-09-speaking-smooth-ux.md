# Speaking implementation plan

1. Done: optional terminal metadata and minimal/full SSE coverage.
2. Done: bounded failed-report recovery, pending identity, independent TTS reads.
3. Done: optional resource preparation, current-media replay, translation cleanup.
4. Done: transient MaterialBanner and isolated system notice; no chat retry UI.
5. Done: manual-scroll protection, stable message/action dimensions, small layouts.
6. Done: format/analyzer/diff checks pass; 1,886 whole-suite tests and 230 focused
   tests with refreshed captures pass. Render review and device/backend limits
   recorded in `docs/verification/2026-10-09-speaking-smooth-ux.md`.

## Follow-up (2026-10-10)

1. Done: compact controls, leave sheet, STT presentation ordering,
   translation reveal and on-demand outlined hints.
2. Done: regressions for ordering, caching, scrolling, exit behavior and
   small/large-text geometry; 100 focused tests passed in capture and default
   modes. Focused analysis, formatter and diff checks passed; rendered review
   caught and resolved the exit button's foreground/background clash.

## Playback/viewport follow-up

1. Done: translation clearance, plain speaker control, compact active
   session and two-action conflict sheet; stable terminal End presentation.
2. Done: overlap audio I/O, detach accepted-input cleanup, handle early audio
   snapshots; deterministic cancellation, replay and SSE ordering regressions.
3. Done: 87 targeted tests, 32 page tests in capture mode, focused analysis,
   format/diff checks and 390px/320px large-text rendered review. No full suite
   or build for this follow-up.
