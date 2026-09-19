# Home UI/UX Implementation Plan

## Reference Correction

- [x] Inspect the supplied target image and approve visual-only adaptation.
- [x] Produce a transparent learner illustration; preserve page background.
- [x] Recompose header/hero/stats/filled actions/recommendation/path.
- [x] Render and inspect EN/VI, narrow/large-text/tablet/dark; fix mismatches.
- [x] Run fresh analyzer/tests and update report with revision evidence.

September 18 final reference revision: analyzer clean (93.8s), full 763/763
(1m52s), focused 578/578 (1m30s), 74 regenerated PNGs and inspected samples.
Word-breaking and hero contrast issues found in review were fixed and retested.
Report: `artifacts/ui-review/home-ui-ux-reference-revision-2026-09-18.md`.

The earlier PASS below is automated scope only; it was not user visual sign-off.

Approved direction: user's implementation brief and companion spec.

1. [x] Inspect routes/state/theme/assets; record truthful fallbacks.
2. [x] Compose existing owners and register supplied bitmap.
3. [x] Implement localized responsive accessible Home hierarchy.
4. [x] Add/update Home/router tests; render/inspect and fix.
5. [x] Run final gates and write verification report.

Analyzer clean; full 759/759, focused 574/574; 74 Home PNGs with representative
small/large-text/EN/VI/tablet/dark captures inspected. Report:
`artifacts/ui-review/home-ui-ux-polish-2026-09-17.md`.

Preserve staged asset, Subscription stash, business logic and shared shell.
